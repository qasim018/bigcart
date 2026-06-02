//
//  SellerOrderViewController.swift
//  OpenCartMpV3
//
//  Created by kunal on 09/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//



@objc protocol SellerOrderFilterHandlerDelegate: class {
    func filterData(filterOrder:String,filterDate:String,filterName:String,filterStatus:String)
}

import UIKit

class SellerOrderViewController: UIViewController, SellerOrderFilterHandlerDelegate {
    
    @IBOutlet weak var refreshbuttonbar: UIBarButtonItem!
    @IBOutlet weak var sellerOrderTableView: UITableView!
    
    let defaults = UserDefaults.standard;
    var totalCount:Int = 0
    var pageNumber:Int = 1
    var sellerOrdersViewModel:SellerOrdersViewModel!
    var indexPathValue:IndexPath!
    var loadPageRequestFlag:Bool = true;
    var whichApiToProcess:String = ""
    var filterOrder_id:String = ""
    var filterOrder_date:String = ""
    var filter_Status:String = ""
    var filter_customer:String = ""
    var orderId:String = ""
    var fromFilter = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.isNavigationBarHidden = false
        self.title = "sellerorder".localized
        self.refreshbuttonbar.image = UIImage(named: "Chip 1")
        sellerOrderTableView.register(UINib(nibName: "MyOrderTableViewCell", bundle: nil), forCellReuseIdentifier: "MyOrderTableViewCell")
        sellerOrderTableView.rowHeight = UITableView.automaticDimension
        self.sellerOrderTableView.estimatedRowHeight = 50
        sellerOrderTableView.separatorColor = UIColor.clear
        callingHttppApi();
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    @IBAction func filterClick(_ sender: UIBarButtonItem) {
        self.performSegue(withIdentifier: "filter", sender: self)
    }
    
    
    @IBAction func resetClick(_ sender: UIBarButtonItem) {
        whichApiToProcess = ""
        pageNumber = 1
        callingHttppApi()
    }
    
    func doFurtherWithData(){
        loadPageRequestFlag =  true;
        self.totalCount = self.sellerOrdersViewModel.sellerOrderExtraData.totalCount
        self.sellerOrderTableView.delegate = self
        self.sellerOrderTableView.dataSource = self
        self.sellerOrderTableView.reloadData()
        
        if fromFilter {
            fromFilter = self.sellerOrdersViewModel.sellerOrdersModel.count < totalCount
        }
        if self.sellerOrdersViewModel.sellerOrdersModel.count == 0 && whichApiToProcess == "filter"{
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "filter"), message: NetworkManager.sharedInstance.language(key: "noorderfound"), preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "reset"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                self.whichApiToProcess = ""
                self.callingHttppApi()
            })
            AC.addAction(okBtn)
            self.present(AC, animated: true, completion: nil)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentCellCount = self.sellerOrderTableView.numberOfRows(inSection: 0)
        for cell: UITableViewCell in self.sellerOrderTableView.visibleCells {
            indexPathValue = self.sellerOrderTableView.indexPath(for: cell)!
            if indexPathValue.row == self.sellerOrderTableView.numberOfRows(inSection: 0) - 1 {
                if (totalCount > currentCellCount) && loadPageRequestFlag{
                    loadPageRequestFlag = false
                    pageNumber += 1;
                    whichApiToProcess = ""
                    callingHttppApi()
                }
            }
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "filter") {
            let viewController:SellerOrderFilterController = segue.destination as UIViewController as! SellerOrderFilterController
            viewController.sellerOrdersViewModel = sellerOrdersViewModel
            viewController.filterOrder_id = filterOrder_id
            viewController.filterOrder_date = filterOrder_date
            viewController.filter_customer = filter_customer
            viewController.filter_Status = filter_Status
            viewController.delegate = self
        }else  if (segue.identifier! == "orderdetails") {
            let viewController:SellerOrderDetailsController = segue.destination as UIViewController as! SellerOrderDetailsController
            viewController.orderId = self.orderId
            viewController.refreshCallBack = { [weak self] in
                self?.whichApiToProcess = ""
                self?.callingHttppApi()
            }
        }
    }
    
    func filterData(filterOrder: String,
                    filterDate: String,
                    filterName: String,
                    filterStatus: String) {
        filterOrder_id = filterOrder
        self.filterOrder_date = filterDate
        self.filter_customer = filterName
        self.filter_Status = filterStatus
        pageNumber = 1
        whichApiToProcess = "filter"
        fromFilter = true
        callingHttppApi()
    }
    
    @objc func viewOrdersButtonTapped(sender: UIButton){
        orderId = self.sellerOrdersViewModel.sellerOrdersModel[sender.tag].orderId
        self.performSegue(withIdentifier: "orderdetails", sender: self);
    }
    
}

//MARK:- API Calls
extension SellerOrderViewController {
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
        if self.pageNumber == 1{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader()
        }
        
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["page"] = "\(self.pageNumber)"
        
        if whichApiToProcess == "filter" || fromFilter {
            requstParams["filter_order"] = filterOrder_id;
            requstParams["filter_date"] = filterOrder_date;
            requstParams["filter_name"] = filter_customer;
            requstParams["filter_status"] = filter_Status;
        }
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/getSellerOrders", cuurentView: self){success,responseObject in
            if success == 1 {
                let dict = responseObject as! NSDictionary;
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool;
                    
                    if fault == true{
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    }
                }else{
                    self.view.isUserInteractionEnabled = true
                    
                    if self.pageNumber == 1{
                        self.sellerOrdersViewModel = SellerOrdersViewModel(data:JSON(responseObject as! NSDictionary))
                    }else{
                        self.sellerOrdersViewModel.setOrdersCollectionData(data:JSON(responseObject as! NSDictionary))
                    }
                    self.doFurtherWithData()
                    NetworkManager.sharedInstance.dismissLoader()
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
            }
        }
    }
}
//MARK:- UITableViewMethods
extension SellerOrderViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if self.sellerOrdersViewModel.sellerOrdersModel.count > 0{
            self.sellerOrderTableView.backgroundView = nil
            return self.sellerOrdersViewModel.sellerOrdersModel.count;
        }else{
            let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: sellerOrderTableView.bounds.size.width, height: sellerOrderTableView.bounds.size.height))
            messageLabel.text = NetworkManager.sharedInstance.language(key: "orderempty")
            messageLabel.textColor = UIColor.black
            messageLabel.numberOfLines = 0;
            messageLabel.textAlignment = .center;
            messageLabel.font = UIFont(name: REGULARFONT, size: 15)
            messageLabel.sizeToFit()
            self.sellerOrderTableView.backgroundView = messageLabel;
            return 0
        }
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MyOrderTableViewCell", for: indexPath) as! MyOrderTableViewCell
        cell.orderId.text =  self.sellerOrdersViewModel.sellerOrdersModel[indexPath.row].orderId
        cell.statusMessage.text = self.sellerOrdersViewModel.sellerOrdersModel[indexPath.row].status
        cell.placedOnDate.text = self.sellerOrdersViewModel.sellerOrdersModel[indexPath.row].date
        cell.orderDetails.text = self.sellerOrdersViewModel.sellerOrdersModel[indexPath.row].total
        cell.shipToValue.text = self.sellerOrdersViewModel.sellerOrdersModel[indexPath.row].customer
        cell.statusMessage.text = self.sellerOrdersViewModel.sellerOrdersModel[indexPath.row].status
        cell.viewOrderButton.tag = indexPath.row
        cell.viewOrderButton.addTarget(self, action: #selector(viewOrdersButtonTapped(sender:)), for: .touchUpInside)
        if self.sellerOrdersViewModel.sellerOrdersModel[indexPath.row].order_status_id == 1{
            cell.imageData.image = UIImage(named: "order_pending")!
        }else if self.sellerOrdersViewModel.sellerOrdersModel[indexPath.row].order_status_id == 5 {
            cell.imageData.image = UIImage(named: "order_complete")!
        }else if self.sellerOrdersViewModel.sellerOrdersModel[indexPath.row].order_status_id == 7 {
            cell.imageData.image = UIImage(named: "order_cancel")!
        }else if self.sellerOrdersViewModel.sellerOrdersModel[indexPath.row].order_status_id == 2 {
            cell.imageData.image = UIImage(named: "order_processing")!
        }
        return cell
    }
}
