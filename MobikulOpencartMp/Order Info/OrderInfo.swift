//
//  OrderInfo.swift
//  OpenCartApplication
//
//  Created by shobhit on 24/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit
import Alamofire

class OrderInfo: UIViewController {
    
    @IBOutlet weak var backToHomeOutlet: UIButton!
    var orderInfoViewModel : OrderInfoViewModel!
    let defaults = UserDefaults.standard;
    var orderId : String = ""
    var orderDateAdded : String = ""
    var checkTypeUser : Bool!
    var dynamicCellHeight:CGFloat = 0
    var dynamicSummaryHeight:CGFloat = 0
    var productId:String = ""
    var order_productId:String = ""
    var whichApiToProcess:String = ""
    var comeFromCompleteOrder : Bool = false
    
    @IBOutlet weak var orderInfoTableView: UITableView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.backToHomeOutlet.layer.cornerRadius = 12
        if comeFromCompleteOrder == true {
            self.backToHomeOutlet.isEnabled = true
            self.backToHomeOutlet.isHidden = false
        } else {
            self.backToHomeOutlet.isEnabled = false
            self.backToHomeOutlet.isHidden = true
        }
        self.navigationController?.isNavigationBarHidden = false
        self.title = NetworkManager.sharedInstance.language(key: "myorderinformation");
        orderInfoTableView.separatorColor = UIColor.clear
        settingUpTableView()
        callingHttppApi()
       
    }
    
    private func settingUpTableView() {
        orderInfoTableView.register(UINib(nibName: "OrderInfoItemList", bundle: nil), forCellReuseIdentifier: "OrderInfoItemList")
        orderInfoTableView.register(UINib(nibName: "OrderSummaryCell", bundle: nil), forCellReuseIdentifier: "OrderSummaryCell")
        orderInfoTableView.register(UINib(nibName: "AddressesTableViewCell", bundle: nil), forCellReuseIdentifier: "AddressesTableViewCell")
        orderInfoTableView.register(UINib(nibName: "PriceCellTableViewCell", bundle: nil), forCellReuseIdentifier: "PriceCellTableViewCell")
        orderInfoTableView.register(UINib(nibName: "DeliveryBoyDetailsCell", bundle: nil), forCellReuseIdentifier: "DeliveryBoyDetailsCell")
        orderInfoTableView.register(UINib(nibName: "RiderDetailTVCell", bundle: nil), forCellReuseIdentifier: "RiderDetailTVCell")
        orderInfoTableView.register(ViewHistoryStatusTableViewCell.nib, forCellReuseIdentifier: ViewHistoryStatusTableViewCell.reuseIdentifier)
        orderInfoTableView.rowHeight = UITableView.automaticDimension
        self.orderInfoTableView.estimatedRowHeight = 50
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
        requstParams["order_id"] = orderId
        
        if whichApiToProcess == "reorder"{
            requstParams["order_product_id"] = self.order_productId
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/reorder", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = JSON(responseObject as! NSDictionary)
                    if dict["fault"].intValue == 1{
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    } else {
                        
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        
                        if dict["error"].number == 1 {
                            
                            NetworkManager.sharedInstance.showWarningSnackBar(msg:dict["message"].stringValue)
                        } else {
                            
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg:dict["message"].stringValue)
                            self.tabBarController?.selectedIndex = 3
                        }
                    }
                } else if success == 2 {
                    
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
        } else {
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/getOrderInfo", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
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
                            self.orderInfoViewModel = OrderInfoViewModel(data: JSON(responseObject as! NSDictionary))
                            self.doFurtherWork()
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
        }
    }
    
    func doFurtherWork(){
        orderInfoTableView.dataSource = self
        orderInfoTableView.delegate = self
        orderInfoTableView.reloadData()
    }
    
    @objc func returnOrdersButtonTapped(sender: UIButton){
        productId = orderInfoViewModel.getProductsInfoData[sender.tag].productId
        let secondViewController = self.storyboard?.instantiateViewController(withIdentifier: "ProductReturnController") as! ProductReturnController
        secondViewController.productId = self.productId
        secondViewController.orderId = self.orderId
        self.navigationController?.pushViewController(secondViewController, animated: true)
    }
    
    @objc func addToCartTapped(sender: UIButton){
        order_productId = orderInfoViewModel.getProductsInfoData[sender.tag].order_productID
        whichApiToProcess = "reorder";
        callingHttppApi()
    }
    
    func dismissKeyboard() {
        view.endEditing(true)
    }
    
    
    @IBAction func backHome(_ sender: UIButton) {
        self.dismiss(animated: true )
//        let  window : UIWindow = ((UIApplication.shared.delegate?.window)!)!
//        let storyboard = UIStoryboard(name: "Main", bundle: nil)
//        let viewController = storyboard.instantiateViewController(withIdentifier: "rootnav")
//        window.rootViewController = viewController
        
    }

}




// MARK:- TableView Methods
extension OrderInfo: UITableViewDelegate, UITableViewDataSource {
    
    public func numberOfSections(in tableView: UITableView) -> Int{

        return 8;
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
//        if section == 0{
//            return orderInfoViewModel.getProductsInfoData.count
//        }else if section == 1{
//            return orderInfoViewModel.totalsDataModel.count;
//        }else if section == 7{
//            if orderInfoViewModel.getOrderHistoryInfoData.count > 0 {
//                return orderInfoViewModel.getOrderHistoryInfoData.count + 1
//            } else {
//                return 0
//            }
//        }
//        else if section == 6{
//            if orderInfoViewModel.dBoy != nil {
//                return 1
//            }else{
//                return 0
//            }
//        }
//        else{
//            return 1
//        }
        
        if section == 1{
            return orderInfoViewModel.getProductsInfoData.count
        }else if section == 2{
            return orderInfoViewModel.totalsDataModel.count;
        }else if section == 7{
            if orderInfoViewModel.getOrderHistoryInfoData.count > 0 {
                return orderInfoViewModel.getOrderHistoryInfoData.count + 1
            } else {
                return 0
            }
        }
        else if section == 0{
            if orderInfoViewModel.dBoy != nil {
                return 1
            }else{
                return 0
            }
        }
        else{
            return 1
        }
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 1{
            let cell:OrderInfoItemList = tableView.dequeueReusableCell(withIdentifier: "OrderInfoItemList") as! OrderInfoItemList
            cell.productName.text = orderInfoViewModel.getProductsInfoData[indexPath.row].name
            cell.qtyValue.text = orderInfoViewModel.getProductsInfoData[indexPath.row].quantity
            cell.priceValue.text = orderInfoViewModel.getProductsInfoData[indexPath.row].price
            cell.subtotalValue.text = orderInfoViewModel.getProductsInfoData[indexPath.row].subTotal
            cell.returnButton.tag = indexPath.row
            cell.returnButton.addTarget(self, action: #selector(returnOrdersButtonTapped(sender:)), for: .touchUpInside)
            cell.cartButton.addTarget(self, action: #selector(addToCartTapped(sender:)), for: .touchUpInside)
            cell.returnButton.tag = indexPath.row
            cell.cartButton.tag = indexPath.row
            cell.cartButton.isHidden = false
            var optionData:String = ""
            var i = 0
            for data in orderInfoViewModel.getProductsInfoData[indexPath.row].option{
                if i != 0 {
                    optionData += "\n"
                }
                optionData += data.name+" : "+data.value
                i = 1
            }
            cell.optionLabel.text = optionData
            
            return cell
        }else if indexPath.section == 2{
            let cell:PriceCellTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PriceCellTableViewCell") as! PriceCellTableViewCell
            cell.title.text = orderInfoViewModel.totalsDataModel[indexPath.row].title
            cell.value.text = orderInfoViewModel.totalsDataModel[indexPath.row].text
            return cell
            
        }
        else if indexPath.section == 3{
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderInfoViewModel.orderInfoDataModel.paymentAddress
            return cell
            
            
        }else if indexPath.section == 4 {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderInfoViewModel.orderInfoDataModel.shippingAddress
            return cell
            
        }else if indexPath.section == 5 {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderInfoViewModel.orderInfoDataModel.paymentMethod
            return cell
            
        }else if indexPath.section == 6 {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderInfoViewModel.orderInfoDataModel.shippingMethod
            return cell
            
        }else if indexPath.section == 7 {
            let cell:ViewHistoryStatusTableViewCell = tableView.dequeueReusableCell(withIdentifier: ViewHistoryStatusTableViewCell.reuseIdentifier) as! ViewHistoryStatusTableViewCell
            cell.selectionStyle = .none
            if indexPath.row == 0 {
                cell.dateAdded.font = UIFont.boldSystemFont(ofSize: 14.0)
                cell.status.font = UIFont.boldSystemFont(ofSize: 14.0)
                cell.comment.font = UIFont.boldSystemFont(ofSize: 14.0)
                cell.dateAdded.text = "dateadded".localized
                cell.status.text = "orderstatus".localized
                cell.comment.text = "comment".localized
            }else {
                cell.data = orderInfoViewModel.getOrderHistoryInfoData[indexPath.row - 1]
            }
            return cell
        }
        else if indexPath.section == 0 {
            let cell:RiderDetailTVCell = tableView.dequeueReusableCell(withIdentifier: "RiderDetailTVCell") as! RiderDetailTVCell
            
            cell.setupCell(data: orderInfoViewModel.dBoy)
            return cell
        }
        else {
            let cell:DeliveryBoyDetailsCell = tableView.dequeueReusableCell(withIdentifier: "DeliveryBoyDetailsCell") as! DeliveryBoyDetailsCell
            cell.model = self.orderInfoViewModel
            cell.trackOrderCallBack = {
                guard let vc = self.storyboard?.instantiateViewController(withIdentifier: "TrackOrderController") as? TrackOrderController else {
                    return
                }
                vc.boy_id = self.orderInfoViewModel.boy_id
                self.navigationController?.pushViewController(vc, animated: true)
            }
            return cell
        }
        
    }
    
    
  
     func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {

        //view.tintColor = UIColor(red: 0.967, green: 0.985, blue: 0.998, alpha: 1) // this example is a light blue, but of course it also works with UIColor.lightGray

         var header : UITableViewHeaderFooterView = view as! UITableViewHeaderFooterView
         
         header.textLabel?.font = UIFont(name: "URWDINArabic-Regular"  , size: 17)
         header.textLabel?.textColor = UIColor.black
    }
    
    
    
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        
        
        
        if section == 1{
            return "itemlist".localized+" #"+orderId
        }else if section == 2{
            return "ordersummary".localized
        }else if section == 3{
            return "billingaddress".localized
        }else if section == 4 {
            return "shippingaddress".localized
        }else if section == 5 {
            return "payment".localized
        }else if section == 6{
            return "shipment".localized
        }else if section == 7 {
            return "orderhistory".localized
        }else if section == 0 {
            return "deliveryboydetails".localized
        }else {
            if self.orderInfoViewModel.delivery_code != ""{
                return "deliveryboydetails".localized
            }else{
                return ""
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat{
        return 40
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 2{
            return 40
        }
        else{
            return UITableView.automaticDimension
        }
        
    }
}
