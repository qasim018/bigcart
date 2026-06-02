//
//  OrderHistory.swift
//  OpenCartApplication
//
//  Created by shobhit on 24/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//
import UIKit
import Alamofire

class OrderHistory: UIViewController {
    
    @IBOutlet weak var ordersTableView: UITableView!
    
    var orderHistoryViewModel:OrderHistoryViewModel!
    let defaults = UserDefaults.standard;
    var orderId : String = ""
    var orderDateAdded : String = ""
    var pageNumber:Int = 1
    var loadPageRequestFlag:Bool = true;
    var totalCount:Int = 0
    var indexPathValue:IndexPath!
    lazy var refreshControl: UIRefreshControl = {
        let refreshControl = UIRefreshControl()
        refreshControl.tintColor = Colors.ACCENT_COLOR
        let attributes = [NSAttributedString.Key.foregroundColor: Colors.ACCENT_COLOR]
        let attributedTitle = NSAttributedString(string: "pulltorefresh".localized, attributes: attributes)
        refreshControl.attributedTitle = attributedTitle
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: .valueChanged)
        return refreshControl
    }()
    lazy var emptyView: EmptyNewAddressView = {
        let view = EmptyNewAddressView(frame: self.view.frame)
        view.emptyImages.image = UIImage(named: "lying-down 1")!
        view.addressButton.setTitle("browsecategory".localized, for: .normal)
        view.labelMessage.text = "orderempty".localized
        view.addressButton.addTarget(self, action: #selector(browseCategory(sender:)), for: .touchUpInside)
        view.childView.layer.addBasicShadow(cornerRadius: 10)
     //   view.addressButton.backgroundColor = UIColor(named: "MainColor")
        self.view.addSubview(view)
        return view
    }()
    var whichApiToProcess:String = ""
    var order_productId:String = ""
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.isNavigationBarHidden = false
        self.title = NetworkManager.sharedInstance.language(key: "myorder")
        
        ordersTableView.register(UINib(nibName: "MyOrderTableViewCell", bundle: nil), forCellReuseIdentifier: "MyOrderTableViewCell")
        ordersTableView.register(UINib(nibName: "FooterCell", bundle: nil), forCellReuseIdentifier: "FooterCell")
        
        emptyView.isHidden = true
        
        ordersTableView.rowHeight = UITableView.automaticDimension
        ordersTableView.estimatedRowHeight = 50
        ordersTableView.separatorColor = UIColor.clear
        
        callingHttppApi()
        
        ordersTableView.refreshControl = refreshControl
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    //MARK:- @objc Methods
    @objc
    func refresh(_ refreshControl: UIRefreshControl) {
        self.refreshControl.endRefreshing()
        callingHttppApi()
    }
    
    @objc
    func viewOrdersButtonTapped(sender: UIButton){
        orderId = self.orderHistoryViewModel.getOrdersData[sender.tag].orderId
        orderDateAdded = self.orderHistoryViewModel.getOrdersData[sender.tag].date
        self.performSegue(withIdentifier: "myOrdersToOrderInfo", sender: self);
    }
    
    @objc
    func browseCategory(sender: UIButton){
        self.tabBarController!.selectedIndex = 2
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "myOrdersToOrderInfo") {
            let viewController:OrderInfo = segue.destination as UIViewController as! OrderInfo
            viewController.orderId = orderId
            viewController.orderDateAdded = orderDateAdded
        }
    }
    
    //MARK:- API Call
    func callingHttppApi(){
        if self.pageNumber == 1{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader( )
        }
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["page"] = "\(self.pageNumber)"
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/getOrders", cuurentView: self){success,responseObject in
            if success == 1 {
                
                let dict = responseObject as! NSDictionary;
                if let errorKey = dict.object(forKey: "fault") as? Bool,
                   errorKey {
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                } else {
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    
                    let resultDict : JSON = JSON(responseObject!)
                    if resultDict["error"].number == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        if self.pageNumber == 1{
                            self.orderHistoryViewModel = OrderHistoryViewModel(data: JSON(responseObject as! NSDictionary))
                        }else{
                            self.orderHistoryViewModel.setOrderCollectionData(data: JSON(responseObject as! NSDictionary))
                        }
                        self.loadPageRequestFlag = true
                        self.doFurtherProcessingWithResult()
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
            }
        }
    }
    
    func doFurtherProcessingWithResult(){
        DispatchQueue.main.async {
            if self.orderHistoryViewModel.getOrdersData.count > 0{
                self.ordersTableView.delegate = self
                self.ordersTableView.dataSource = self
                self.ordersTableView.reloadData()
                self.emptyView.isHidden = true
            }else{
                self.ordersTableView.isHidden = true
                self.emptyView.isHidden = false
            }
        }
    }
    
    func dismissKeyboard() {
        view.endEditing(true)
    }
}

//MARK:- UITableViewDelegate and UITableViewDataSource
extension OrderHistory: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return self.orderHistoryViewModel.getOrdersData.count;
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MyOrderTableViewCell", for: indexPath) as! MyOrderTableViewCell
        cell.orderId.text =  self.orderHistoryViewModel.getOrdersData[indexPath.row].orderId
        cell.statusMessage.text = self.orderHistoryViewModel.getOrdersData[indexPath.row].status
        cell.placedOnDate.text = self.orderHistoryViewModel.getOrdersData[indexPath.row].date
        cell.orderDetails.text = self.orderHistoryViewModel.getOrdersData[indexPath.row].total
        cell.shipToValue.text = self.orderHistoryViewModel.getOrdersData[indexPath.row].customer
        cell.statusMessage.text = self.orderHistoryViewModel.getOrdersData[indexPath.row].status
        cell.viewOrderButton.tag = indexPath.row
        cell.viewOrderButton.addTarget(self, action: #selector(viewOrdersButtonTapped(sender:)), for: .touchUpInside)
        
        
        if self.orderHistoryViewModel.getOrdersData[indexPath.row].status.lowercased() == "pending"{
            cell.imageData.image = UIImage(named: "order_pending")!
        }else if self.orderHistoryViewModel.getOrdersData[indexPath.row].status.lowercased() == "complete"{
            cell.imageData.image = UIImage(named: "order_complete")!
        }else if self.orderHistoryViewModel.getOrdersData[indexPath.row].status.lowercased() == "cancelled"{
            cell.imageData.image = UIImage(named: "order_cancel")!
        }else if self.orderHistoryViewModel.getOrdersData[indexPath.row].status.lowercased() == "processing"{
            cell.imageData.image = UIImage(named: "order_processing")!
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        let lastSectionIndex = tableView.numberOfSections - 1
        let lastRowIndex = tableView.numberOfRows(inSection: lastSectionIndex) - 1
        if indexPath.section ==  lastSectionIndex && indexPath.row == lastRowIndex && orderHistoryViewModel.totalCount > lastRowIndex + 1{
            let cell = tableView.dequeueReusableCell(withIdentifier: "FooterCell") as! FooterCell
            self.ordersTableView.tableFooterView = cell
            self.ordersTableView.tableFooterView?.isHidden = false
        }else{
            self.ordersTableView.tableFooterView = nil
            self.ordersTableView.tableFooterView?.isHidden = true
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentCellCount = self.ordersTableView.numberOfRows(inSection: 0)
        for cell: UITableViewCell in self.ordersTableView.visibleCells {
            indexPathValue = self.ordersTableView.indexPath(for: cell)!
            if indexPathValue.row == self.ordersTableView.numberOfRows(inSection: 0) - 1 {
                if (orderHistoryViewModel.totalCount > currentCellCount) && loadPageRequestFlag{
                    pageNumber += 1
                    whichApiToProcess = ""
                    loadPageRequestFlag = false
                    callingHttppApi()
                }
            }
        }
    }
}
