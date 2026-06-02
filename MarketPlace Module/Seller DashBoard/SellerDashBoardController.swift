//
//  SellerDashBoardController.swift
//  OpenCartMpV3
//
//  Created by kunal on 10/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SellerDashBoardController: UIViewController {

    @IBOutlet weak var sellerDashBoardTableView: UITableView!

    let defaults = UserDefaults.standard
    var sellerDashboardViewModel:SellerDashboardViewModel!
    var orderId:String = ""
    var chartCustomerData: [Float] = []
    var chartOrdersData: [Float] = []
    var chartTitle:NSMutableArray = []
    var defaultOption = 0
    var data = ["Month".localized, "Today".localized, "Week".localized, "Year".localized]
    var dateID: String {
        if defaultOption == 0{
            return "month"
        }else if  defaultOption == 1{
            return "today"
        }else if defaultOption == 2{
            return "week"
        }else if defaultOption == 3{
            return "year"
        }
        return ""
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.isNavigationBarHidden = false
        self.navigationItem.title = "sellerdetails".localized
        sellerDashBoardTableView.register(UINib(nibName: "SellerDashBoardTopCell", bundle: nil), forCellReuseIdentifier: "SellerDashBoardTopCell")
        sellerDashBoardTableView.register(UINib(nibName: "MyOrderTableViewCell", bundle: nil), forCellReuseIdentifier: "MyOrderTableViewCell")
        sellerDashBoardTableView.register(UINib(nibName: "SellerDashBoardMapCell", bundle: nil), forCellReuseIdentifier: "SellerDashBoardMapCell")
        sellerDashBoardTableView.rowHeight = UITableView.automaticDimension
        self.sellerDashBoardTableView.estimatedRowHeight = 50
        sellerDashBoardTableView.separatorColor = UIColor.clear
        callingHttppApi()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    func loginRequest(){
        var loginRequest = [String:String]();
        loginRequest["apiKey"] = API_USER_NAME;
        loginRequest["apiPassword"] = API_KEY.md5;
        if self.defaults.object(forKey: "language") != nil{
            loginRequest["language"] = self.defaults.object(forKey: "language") as? String;
        }
        if self.defaults.object(forKey: "currency") != nil{
            loginRequest["currency"] = self.defaults.object(forKey: "currency") as? String;
        }
        if self.defaults.object(forKey: "customer_id") != nil{
            loginRequest["customer_id"] = self.defaults.object(forKey: "customer_id") as? String;
        }
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self){val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary

                self.defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                self.defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                self.defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                self.defaults.synchronize();
                self.callingHttppApi()
            }else if val == 2{
                
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest();
                
            }
        }
    }
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["range"] = defaultOption
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/getDashbordData", cuurentView: self){success,responseObject in
            if success == 1 {
                let dict = responseObject as! NSDictionary;
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool
                    if fault {
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    }
                }else{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    
                    let resultDict : JSON = JSON(responseObject!)
                    if resultDict["error"].number == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        self.sellerDashboardViewModel = SellerDashboardViewModel(data: JSON(responseObject as! NSDictionary))
                        self.doFurtherWithData()
                    }
                    
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
            }
        }
        
    }
    
    
    func doFurtherWithData(){
        chartTitle = []
        for i in 0..<sellerDashboardViewModel.chartMapTitle.count{
            chartTitle.add(sellerDashboardViewModel.chartMapTitle[i].name)
        }
        
        chartOrdersData = []
        for i in 0..<sellerDashboardViewModel.ordersChartData.count{
            chartOrdersData.append(sellerDashboardViewModel.ordersChartData[i].value)
        }
        
        chartCustomerData = []
        for i in 0..<sellerDashboardViewModel.customerChartData.count{
            chartCustomerData.append(sellerDashboardViewModel.customerChartData[i].value)
        }
        sellerDashBoardTableView.dataSource = self
        sellerDashBoardTableView.delegate = self
        sellerDashBoardTableView.reloadData()
    }
    
    @objc func viewOrdersButtonTapped(sender: UIButton){
        orderId = self.sellerDashboardViewModel.sellerLatestOrder[sender.tag].orderid
        self.performSegue(withIdentifier: "orderdetails", sender: self);
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "orderdetails") {
            let viewController:SellerOrderDetailsController = segue.destination as UIViewController as! SellerOrderDetailsController
            viewController.orderId = self.orderId
        }
    }
}

extension SellerDashBoardController: UITableViewDelegate, UITableViewDataSource {
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return 3
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 2 ? self.sellerDashboardViewModel.sellerLatestOrder.count : 1
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.section == 0{
            let cell:SellerDashBoardTopCell = tableView.dequeueReusableCell(withIdentifier: "SellerDashBoardTopCell") as! SellerDashBoardTopCell
            cell.totalOrderLabel.text = self.sellerDashboardViewModel.sellerTotalOrderTitle
            cell.totalOrderValue.text = self.sellerDashboardViewModel.sellerTotalOrderValue
            
            cell.totalSales.text = self.sellerDashboardViewModel.sellerTotalBuyersTitle
            cell.totalSalesValue.text = self.sellerDashboardViewModel.sellerTotalBuyersValue
            
            cell.totalBuyersLabel.text = self.sellerDashboardViewModel.sellerTotalSalesTitle
            cell.totalBuyersValue.text = self.sellerDashboardViewModel.sellerTotalSalesValue
            
            return cell
        }else if indexPath.section == 1 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SellerDashBoardMapCell", for: indexPath) as! SellerDashBoardMapCell
            cell.ordersChartView.verticalGridStep = 5
            cell.ordersChartView.horizontalGridStep = 7
            cell.customerChartView.verticalGridStep = 5
            cell.customerChartView.horizontalGridStep = 7
            cell.customerChartView.tintColor = Colors.ACCENT_COLOR
            cell.customerChartView.backgroundColor = Colors.PRIMARY_COLOR
            cell.ordersChartView.labelForIndex = { index in "\(self.chartTitle.object(at:Int(index)))" }
            cell.ordersChartView.labelForValue = { "\($0)" }
            cell.ordersChartView.setChartData(chartOrdersData)
            cell.ordersChartView.tintColor = Colors.ACCENT_COLOR
            cell.ordersChartView.backgroundColor = Colors.PRIMARY_COLOR
            
            cell.customerChartView.labelForIndex = { index in "\(self.chartTitle.object(at:Int(index)))" }
            cell.customerChartView.labelForValue = { "\($0)" }
            cell.customerChartView.setChartData(chartCustomerData)
            cell.topHeaderButton.setTitle(data[defaultOption], for: .normal)
            cell.dateList = data
        
            cell.dateCallBack = { [unowned self] in
                self.defaultOption = $0
                self.callingHttppApi()
            }
            return cell
            
        } else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "MyOrderTableViewCell", for: indexPath) as! MyOrderTableViewCell
            cell.orderId.text =  self.sellerDashboardViewModel.sellerLatestOrder[indexPath.row].orderid
            cell.statusMessage.text = self.sellerDashboardViewModel.sellerLatestOrder[indexPath.row].status
            cell.placedOnDate.text = self.sellerDashboardViewModel.sellerLatestOrder[indexPath.row].date
            cell.orderDetails.text = self.sellerDashboardViewModel.sellerLatestOrder[indexPath.row].total
            cell.shipToValue.text = self.sellerDashboardViewModel.sellerLatestOrder[indexPath.row].customerName
            cell.statusMessage.text = self.sellerDashboardViewModel.sellerLatestOrder[indexPath.row].status
            cell.viewOrderButton.tag = indexPath.row
            cell.viewOrderButton.addTarget(self, action: #selector(viewOrdersButtonTapped(sender:)), for: .touchUpInside)
            if self.sellerDashboardViewModel.sellerLatestOrder[indexPath.row].status.lowercased() == "pending"{
                cell.imageData.image = UIImage(named: "order_pending")!
            }else if self.sellerDashboardViewModel.sellerLatestOrder[indexPath.row].status.lowercased() == "complete"{
                cell.imageData.image = UIImage(named: "order_complete")!
            }else if self.sellerDashboardViewModel.sellerLatestOrder[indexPath.row].status.lowercased() == "cancelled"{
                cell.imageData.image = UIImage(named: "order_cancel")!
            }else if self.sellerDashboardViewModel.sellerLatestOrder[indexPath.row].status.lowercased() == "processing"{
                cell.imageData.image = UIImage(named: "order_processing")!
            }
            return cell
        }
    }
    
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {

        var header : UITableViewHeaderFooterView = view as! UITableViewHeaderFooterView
        
        header.textLabel?.font = UIFont(name: "URWDINArabic-Regular"  , size: 17)
        header.textLabel?.textColor = UIColor.black
   }
   
    
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == 1{
            return  "saleanalytics".localized
        }else if section == 2{
            return  "latestorder".localized
        }else{
            return ""
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat{
        if section == 0{
            return CGFloat.leastNormalMagnitude
        }else{
            return 40
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}
