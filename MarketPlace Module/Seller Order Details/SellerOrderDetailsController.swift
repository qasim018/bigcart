//
//  SellerOrderDetailsController.swift
//  OpenCartMpV3
//
//  Created by kunal on 09/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SellerOrderDetailsController: UIViewController {
    
    
    @IBOutlet weak var sellerOrderDetailsTableView: UITableView!
    //MARK:- Properties
    var orderId:String = ""
    let defaults = UserDefaults.standard;
    var whichApiToProcess:String = ""
    var sellerOrderDetailsViewModel:SellerOrderDetailsViewModel!
    var dynamicCellHeight:CGFloat = 0
    var dynamicSummaryHeight:CGFloat = 0
    var currentStatusSequence:Int = -1
    var selectedProducts: Set<String> = []
    var highestOrder = 0
    var order_status_id = 0
    var commentData = (notifyAdmin: false, notifyCustomer: false, comment: "")
    var refreshCallBack: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.isNavigationBarHidden = false
        self.title = NetworkManager.sharedInstance.language(key: "orderdetails")
        
        sellerOrderDetailsTableView.register(UINib(nibName: "SellerOrderInfoItemList", bundle: nil), forCellReuseIdentifier: "SellerOrderInfoItemList")
        sellerOrderDetailsTableView.register(UINib(nibName: "AddressesTableViewCell", bundle: nil), forCellReuseIdentifier: "AddressesTableViewCell")
        sellerOrderDetailsTableView.register(UINib(nibName: "OrderSummaryCell", bundle: nil), forCellReuseIdentifier: "OrderSummaryCell")
        sellerOrderDetailsTableView.register(UINib(nibName: "SellerOrderHistoryCell", bundle: nil), forCellReuseIdentifier: "SellerOrderHistoryCell")
        sellerOrderDetailsTableView.register(UINib(nibName: "SellerOrderCommentCell", bundle: nil), forCellReuseIdentifier: "SellerOrderCommentCell")
        sellerOrderDetailsTableView.register(UINib(nibName: "PriceCellTableViewCell", bundle: nil), forCellReuseIdentifier: "PriceCellTableViewCell")
        sellerOrderDetailsTableView.rowHeight = UITableView.automaticDimension
        self.sellerOrderDetailsTableView.estimatedRowHeight = 50
        sellerOrderDetailsTableView.separatorColor = UIColor.clear
        callingHttppApi()
    }
    
    //MARK:- Network Calls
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
    
    func callingHttppApi(forHistory: Bool = false){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        let sessionId = self.defaults.object(forKey:"wk_token")
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId
        if forHistory {
            requstParams["order_id"] = orderId
            requstParams["notifyadmin"] = commentData.notifyAdmin ? "1" : "0"
            requstParams["notify"] = commentData.notifyCustomer ? "1" : "0"
            requstParams["comment"] = commentData.comment
            requstParams["order_status_id"] = order_status_id
            requstParams["product_ids"] = selectedProducts.joined(separator: ",")
        } else {
            requstParams["id"] = orderId
        }

        NetworkManager.sharedInstance.callingHttpRequest(
            params:requstParams,
            apiname: forHistory ? "marketplace/addHistory" : "marketplace/getSellerOrders",
            cuurentView: self
        ) { success, responseObject in
            if success == 1 {
                let dict = responseObject as! NSDictionary
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool;
                    if fault == true{
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi(forHistory: forHistory)
                        }
                    }
                }else{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    if forHistory {
                        let dict = JSON(responseObject as! NSDictionary)
                        if dict["error"].intValue == 0 {
                            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "success"),
                                                       message:dict["message"].stringValue ,
                                                       preferredStyle: .alert)
                            let okBtn = UIAlertAction(title: "ok".localized,
                                                      style: .default,
                                                      handler: {(_ action: UIAlertAction) -> Void in
                                                        if self.sellerOrderDetailsViewModel.order_statusID != self.order_status_id {
                                                            self.refreshCallBack?()
                                                        }
                                self.navigationController?.popViewController(animated: true)
                            })
                            AC.addAction(okBtn)
                            self.present(AC, animated: true, completion: nil)
                        }else{
                            NetworkManager.sharedInstance.showInfoSnackBar(msg: dict["message"].stringValue)
                        }
                    } else {
                        self.sellerOrderDetailsViewModel = SellerOrderDetailsViewModel(data:JSON(responseObject as! NSDictionary))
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
        for i in 0..<self.sellerOrderDetailsViewModel.sellerOrderStatusSequence.count{
            if self.sellerOrderDetailsViewModel.order_statusID == self.sellerOrderDetailsViewModel.sellerOrderStatusSequence[i].order_status_id{
                currentStatusSequence = i
                break;
            }
        }
        order_status_id = sellerOrderDetailsViewModel.order_statusID
        sellerOrderDetailsTableView.dataSource = self
        sellerOrderDetailsTableView.delegate = self
        sellerOrderDetailsTableView.reloadData()
    }
    
    //MARK:- Value Changer
    @objc func checkValue(_ sender: UISwitch) {
        print("before",highestOrder)
        if sender.tag != -1 {
            if sender.isOn {
                highestOrder = max(highestOrder, self.sellerOrderDetailsViewModel.sellerOrderproduct[sender.tag].order_product_status )
                print("now",highestOrder)
                selectedProducts.insert(self.sellerOrderDetailsViewModel.sellerOrderproduct[sender.tag].product_id)
            }else {
                selectedProducts.remove(self.sellerOrderDetailsViewModel.sellerOrderproduct[sender.tag].product_id)
                highestOrder = 0
                self.sellerOrderDetailsViewModel.sellerOrderproduct.forEach {
                    if selectedProducts.contains($0.product_id) {
                        highestOrder = max(highestOrder, $0.order_product_status)
                    }
                }
            }
        }
    }
    
}

//MARK:- TableView Methods
extension SellerOrderDetailsController: UITableViewDelegate, UITableViewDataSource {
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return sellerOrderDetailsViewModel.order_modify_status ? 7 : 6
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if section == 0{
            return self.sellerOrderDetailsViewModel.sellerOrderproduct.count
        }else if section == 1{
            return self.sellerOrderDetailsViewModel.totalsDataModel.count
        } else{
            return 1;
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.section == 0 {
            let cell:SellerOrderInfoItemList = tableView.dequeueReusableCell(withIdentifier: "SellerOrderInfoItemList") as! SellerOrderInfoItemList
            cell.data = self.sellerOrderDetailsViewModel.sellerOrderproduct[indexPath.row]
            if self.sellerOrderDetailsViewModel.cancel_order_status == self.sellerOrderDetailsViewModel.sellerOrderproduct[indexPath.row].order_product_status || self.sellerOrderDetailsViewModel.complete_order_status == self.sellerOrderDetailsViewModel.sellerOrderproduct[indexPath.row].order_product_status {
                cell.productSelection.isEnabled = false
                cell.productSelection.tag = -1
            }else {
                cell.productSelection.isEnabled = true
                cell.productSelection.tag = indexPath.row
            }
            cell.printBtn.isHidden = self.sellerOrderDetailsViewModel.invoice_link == ""
            cell.invoiceLink = self.sellerOrderDetailsViewModel.invoice_link
            cell.productSelection.addTarget(self, action: #selector(checkValue(_:)), for: .touchUpInside)
            return cell
        }else if indexPath.section == 1{
            let cell:PriceCellTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PriceCellTableViewCell") as! PriceCellTableViewCell
            cell.title.text = self.sellerOrderDetailsViewModel.totalsDataModel[indexPath.row].title
            cell.value.text = self.sellerOrderDetailsViewModel.totalsDataModel[indexPath.row].text
            return cell
        }
        else if indexPath.section == 2{
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = self.sellerOrderDetailsViewModel.sellerOrderDetailsModel.paymentAddress
            return cell
        }else if indexPath.section == 3{
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = self.sellerOrderDetailsViewModel.sellerOrderDetailsModel.shippingAddress
            return cell
        }else if indexPath.section == 4{
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = self.sellerOrderDetailsViewModel.sellerOrderDetailsModel.paymentMethod
            return cell
        }else if indexPath.section == 5{
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = self.sellerOrderDetailsViewModel.sellerOrderDetailsModel.shippingMethod
            return cell
        } else{
            let cell:SellerOrderCommentCell = tableView.dequeueReusableCell(withIdentifier: "SellerOrderCommentCell") as! SellerOrderCommentCell
            cell.currentStatusSequence = currentStatusSequence
            if currentStatusSequence != -1{
                cell.orderStatusTextField.text = sellerOrderDetailsViewModel.sellerOrderStatusSequence[currentStatusSequence].name
                cell.orderStatusId = "\(sellerOrderDetailsViewModel.sellerOrderStatusSequence[currentStatusSequence].order_status_id)"
            }
            cell.sellerOrderDetailsViewModel = sellerOrderDetailsViewModel
            cell.canChangeOrderStatus = sellerOrderDetailsViewModel.order_modify_status
            cell.callBack = { self.order_status_id = $0 }
            cell.highestOrder = self.highestOrder
            cell.commentCallBack = { [unowned self] in
                if self.selectedProducts.isEmpty {
                    NetworkManager.sharedInstance.showWarningSnackBar(msg: "Please select atleast one product".localized)
                    return
                }
                self.commentData.notifyAdmin = $0
                self.commentData.notifyCustomer = $1
                self.commentData.comment = $2
                self.callingHttppApi(forHistory: true)
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == 0{
            return NetworkManager.sharedInstance.language(key: "itemlist")+" "+"#"+orderId
        }else if section == 1{
            return NetworkManager.sharedInstance.language(key: "ordersummary")
        }
        else if section == 2{
            return NetworkManager.sharedInstance.language(key: "billingaddress")
        }else if section == 3 {
            return NetworkManager.sharedInstance.language(key: "shippingaddress")
        }else if section == 4 {
            return NetworkManager.sharedInstance.language(key: "payment")
        }else if section == 5 {
            return NetworkManager.sharedInstance.language(key: "shipment")
        }else{
            return ""
        }
    }
    
    
    
    
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {

        var header : UITableViewHeaderFooterView = view as! UITableViewHeaderFooterView
        
        header.textLabel?.font = UIFont(name: "URWDINArabic-Regular"  , size: 15)
        header.textLabel?.textColor = UIColor.black
   }
    
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return CGFloat.leastNormalMagnitude
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat{
        return 40
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1{
            return 40
        }
        else{
            return UITableView.automaticDimension
        }
    }
}
