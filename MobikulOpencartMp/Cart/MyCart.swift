//
//  MyCart.swift
//  Magento2MobikulNew
//
//  Created by Kunal Parsad on 29/08/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit
import FirebaseAnalytics

import SwiftUI



class MyCart: UIViewController, UpdateCartHandlerDelegate {
    
    //MARK:- Outlets
    @IBOutlet weak var cartTableView: UITableView!
    @IBOutlet weak var checkoutButton: UIButton!
    @IBOutlet weak var productsLabel: UILabel!
    @IBOutlet var trashButton: UIBarButtonItem!

    //MARK:- Properties
    let defaults = UserDefaults.standard
    var whichApiToProcess:String = ""
    var quantityDict = [String:String]()
    var productId:String!
    var voucharCode:String!
    var couponCode:String!
    var productName:String!
    var productPrice:String!
    var imageUrl:String!
    var showAlert : Bool = true
    var totalCost : Double = 0
    var tamaraText : String = ""
   
    static var tabbyData : TabbyIntegrationData = TabbyIntegrationData()
    
    
    
    
    lazy var emptyView: EmptyNewAddressView = {
        
        
        
        let view = EmptyNewAddressView(frame: self.view.frame);
        view.emptyImages.image = UIImage(named: "lying-down 1")!
        view.addressButton.setTitle("browsecategory".localized, for: .normal)
        view.labelMessage.text = "Your shopping cart is empty".localized
        view.addressButton.addTarget(self, action: #selector(browseCategory(sender:)), for: .touchUpInside)
        view.childView.layer.addBasicShadow(cornerRadius: 10 )
        view.addedLabel.text = "There is no item in the shopping cart".localized
        view.addedLabel.isHidden = false
        self.view.addSubview(view)
        return view
    }()
    
    
    
    var rewardPoint:String = ""
    var myCartViewModel:CartViewModel!
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationItem.title = NetworkManager.sharedInstance.language(key: "mycart")
        self.navigationController?.isNavigationBarHidden = false
       
        whichApiToProcess = "";
        emptyView.isHidden = true
        
        cartTableView.separatorColor = UIColor.clear
        cartTableView.separatorStyle = .none
         
        cartTableView.register(UINib(nibName: "PriceCellTableViewCell", bundle: nil), forCellReuseIdentifier: "PriceCellTableViewCell")
        cartTableView.register(UINib(nibName: "tabbyAndTamaraview", bundle: nil), forCellReuseIdentifier: "tabbyAndTamaraview")
        
        cartTableView.register(UINib(nibName: "CartTableViewCell", bundle: nil), forCellReuseIdentifier: "cell")
        cartTableView.register(UINib(nibName: "ExtraCartTableViewCell", bundle: nil), forCellReuseIdentifier: "extracell")
        
        cartTableView.rowHeight = UITableView.automaticDimension
        self.cartTableView.estimatedRowHeight = 60
        cartTableView.separatorColor = UIColor.clear
        checkoutButton.layer.cornerRadius = 10
       // checkoutButton.initializeBtn(with:"checkout".localized)
      
        checkoutButton.setTitle( "Checkout".localized, for: .normal)
        checkoutButton.titleLabel?.font =  UIFont(name: "URWDINArabic-Regular", size: 15)
        
        
        checkoutButton.isHidden = true
        
        
        trashButton.isEnabled = false
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(self.clearCartData),
            name: NSNotification.Name(rawValue: "cartclearnotification"),
            object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(updateView),
            name: NSNotification.Name(rawValue: "paymentCompleteUpdateStatus"),
            object: nil)
        
        NotificationCenter.default
        .addObserver(self,
        selector:#selector(emptyMyCart(_:)),
        name: NSNotification.Name ("emptyMyCart"),
                     object: nil)
        
        
    }
    

    override func viewWillDisappear(_ animated: Bool) {
        view.endEditing(true)
    }

    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        self.view.isUserInteractionEnabled = true
        if GlobalVariables.proceedToCheckOut == true{
            self.tabBarController!.tabBar.items?[3].badgeValue = nil
            self.tabBarController!.selectedIndex = 0
            GlobalVariables.proceedToCheckOut = false
        }else{
            whichApiToProcess = ""
            callingHttppApi()
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "myproduct") {
            let viewController:CatalogProduct = segue.destination as UIViewController as! CatalogProduct
            viewController.productImageUrl = self.imageUrl
            viewController.productId = self.productId
            viewController.productName = self.productName
            viewController.productPrice = self.productPrice
            viewController.isCart = true
            viewController.sellerProfilePageRedirectCallBack = { [weak self] in
                #if HYPERLOCAL
                
                if let vc = self?.storyboard?.instantiateViewController(withIdentifier: "SellerProfileController") as? SellerProfileController {
                    vc.sellerId = $0
                    vc.productId = $1
                    vc.alsoShowProductData = true
                    viewController.navigationController?.popViewController(animated: false)
                    self?.navigationController?.pushViewController(vc, animated: false)
                }
                #endif
            }
        }
    }
    
    //MARK:- IBActions
    @objc func emptyMyCart (_ notification: Notification){
        self.showAlert = false
        
        self.whichApiToProcess = "delete"
        self.callingHttppApi()
    }

    
    
    @IBAction func trashClick(_ sender: UIBarButtonItem) {
        let AC = UIAlertController(title: "pleaseconfirm".localized, message: "carttotalempty".localized, preferredStyle: .alert)
        let okBtn = UIAlertAction(title: "remove".localized, style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
            self.whichApiToProcess = "delete"
            self.callingHttppApi();
        })
        let noBtn = UIAlertAction(title: "cancel".localized, style: .cancel, handler: {(_ action: UIAlertAction) -> Void in
        })
        AC.addAction(okBtn)
        AC.addAction(noBtn)
        self.parent!.present(AC, animated: true, completion: nil)
    }
    
    @IBAction func dismissKeyboard(_ sender: Any) {
        view.endEditing(true)
    }
    
    @IBAction func proceedToCheckoutClick(_ sender: UIButton) {
        
        if myCartViewModel.checkout == 1{
            
            let customer_id = defaults.object(forKey: "customer_id")
            if customer_id != nil  {
                
                MyCart.tabbyData.clientPhone =  UserDefaults.standard.string(forKey: "phone")  ?? ""    //  myCartViewModel.phone
                MyCart.tabbyData.clientEmail =  UserDefaults.standard.string(forKey: "email")  ?? ""     //myCartViewModel.email
                MyCart.tabbyData.allItemsString =  myCartViewModel.cartproductDataModel.map { $0.productName }
                MyCart.tabbyData.itemsCount = myCartViewModel.cartproductDataModel.count
                let filteredData = self.myCartViewModel.getTotalAmount.last?.text
                MyCart.tabbyData.addedAt = self.myCartViewModel.addedAt
                MyCart.tabbyData.loyality = self.myCartViewModel.loyality
                let secondOption = self.myCartViewModel.newPrice
                self.totalCost = filteredData?.replacingOccurrences(of: ",", with: "").onlyNumbers().first as? Double ?? secondOption
                print("------ test ----")
                print("⏳filterdData : \(filteredData ?? "0") ")
                print("⏳secondOption : \(secondOption ) ")
                print("⏳totalCost :  \(self.totalCost)")
                print("🤧🙏🏻")
                print(myCartViewModel.phone)
                
                
                
                print(self.totalCost)
                MyCart.tabbyData.totalAmount = self.totalCost
                var itemss : [OrderItem] = []
                for i in self.myCartViewModel.getProductData {
                    let item = OrderItem(quantity: Int ( i.quantity ) ?? 1  , reference_id: i.priductId, title: i.productName , unit_price: String( i.price.replacingOccurrences(of: ",", with: "").onlyNumbers().first as? Double ?? 0.0 ) , category: i.option)
                     print(item)
                    itemss.append(item)
                }
                MyCart.tabbyData.productsArray = itemss
                
                //let story = UIStoryboard(name: "checkoutSB", bundle: nil).instantiateViewController(withIdentifier: "CheckoutMainVC")
                //story.modalPresentationStyle = .overFullScreen
                //self.navigationController?.present(story, animated: true)
                
                
                let newVC = self.storyboard?.instantiateViewController(withIdentifier: "checkouttabbar")
                newVC!.modalPresentationStyle = .overFullScreen
                self.present(newVC!, animated: true, completion: nil)
                
            }else{
                let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
                
                let Create = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "checkoutasguest"), style: .default, handler: checkOutAsGuest)
                let guest = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "registerandcheckout"), style: .default, handler: registerAndCheckOut)
                let Existing = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "checkoutasexistingcustomer"), style: .default, handler: existingUser)
                let cancel = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .cancel, handler: cancelDeletePlanet)
                if defaults.object(forKey: "guest") != nil{
                    if defaults.object(forKey: "guest") as! String == "true" && !self.myCartViewModel.download_status{
                        alert.addAction(Create)
                    }
                }
                alert.addAction(guest)
                alert.addAction(Existing)
                alert.addAction(cancel)
                
                // Support display in iPad
                alert.popoverPresentationController?.sourceView = self.view
                alert.popoverPresentationController?.sourceRect = CGRect(x:self.view.bounds.size.width / 2.0, y: self.view.bounds.size.height / 2.0, width : 1.0, height : 1.0)
                self.present(alert, animated: true, completion: nil)
            }
        }else{
            NetworkManager.sharedInstance.showWarningSnackBar(msg: self.myCartViewModel.errorMessage)
        }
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
                self.loginRequest()
                
            }
        }
    }
    
    
    func callingHttppApi() {
        DispatchQueue.main.async{
            self.view.isUserInteractionEnabled = false
            let sessionId = self.defaults.object(forKey:"wk_token");
            var requstParams =  [String:Any]()
            requstParams["wk_token"] = sessionId;
            
            if self.whichApiToProcess == "updateCart"{
                
                do {
                    let jsonSortData =  try JSONSerialization.data(withJSONObject: self.quantityDict, options: .prettyPrinted)
                    let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
                    requstParams["quantity"] = jsonSortString
                    
                }
                catch {
                    print(error.localizedDescription)
                }
                
                
               print("🫥🫥🫥🫥🫥🫥")
               print( requstParams )

                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/updateCart", cuurentView: self){success,responseObject in
                    if success == 1 {
                        let dict = responseObject as! NSDictionary;
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            NetworkManager.sharedInstance.dismissLoader()
                            let dict = (responseObject as! NSDictionary)
                            
                            if dict.object(forKey: "error") as! Int == 0{
                                NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                                self.doFurtherProcessingWithResult()
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
                
            }else if self.whichApiToProcess == "delete"{
                if self.showAlert == true  {
                    NetworkManager.sharedInstance.showLoader(lotti: false )
                } else {
                    NetworkManager.sharedInstance.dismissLoader()
                }
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/clearCart", cuurentView: self){success,responseObject in
                    if success == 1 {
                        let dict = responseObject as! NSDictionary;
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            NetworkManager.sharedInstance.dismissLoader()
                            self.view.isUserInteractionEnabled = true;
                            let dict = (responseObject as! NSDictionary)
                            
                            if dict.object(forKey: "error") as! Int == 0{
                                if self.showAlert  {
                                    NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                                }
                                
                                    self.whichApiToProcess = ""
                                    self.callingHttppApi()
                                
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
                
            }
                
            else if self.whichApiToProcess == "removeitem"{
                print("🫥🫥🫥🫥🫥🫥")
                print( requstParams )
                
                
                NetworkManager.sharedInstance.showLoader(lotti: false )
                requstParams["key"] = self.productId;
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/removeFromCart", cuurentView: self){success,responseObject in
                    if success == 1 {
                        let dict = responseObject as! NSDictionary;
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            NetworkManager.sharedInstance.dismissLoader()
                            let dict = (responseObject as! NSDictionary)
                            
                            if dict.object(forKey: "error") as! Int == 0{
                                NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                                self.doFurtherProcessingWithResult()
                            }else{
                                self.view.isUserInteractionEnabled = true;
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
                
            } else if self.whichApiToProcess == "addtowishlist"{
                NetworkManager.sharedInstance.showLoader(lotti: false )
                let sessionId = self.defaults.object(forKey:"wk_token");
                var requstParams = [String:Any]();
                requstParams["product_id"] = self.productId
                requstParams["wk_token"] = sessionId
                NetworkManager.sharedInstance.showLoader(lotti: false )
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/addToWishlist", cuurentView: self){success,responseObject in
                    if success == 1{
                        let dict = JSON(responseObject as! NSDictionary)
                        
                        if dict["fault"].intValue == 1{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }else{
                            NetworkManager.sharedInstance.dismissLoader()
                            self.view.isUserInteractionEnabled = true
                            if dict["error"].intValue == 0{
                                NetworkManager.sharedInstance.showSuccessSnackBar(msg:dict["message"].stringValue)
                                Analytics.logEvent(AnalyticsEventAddToWishlist,
                                                   parameters:[AnalyticsParameterItemName: self.productName ?? "",
                                                               AnalyticsParameterItemID: self.productId ?? ""])
                                Analytics.logEvent("ADD_TO_WISHLIST",
                                                   parameters:[AnalyticsParameterItemName: self.productName ?? "",
                                                               AnalyticsParameterItemID: self.productId ?? ""])

                            }else{
                                NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
                self.cartTableView.reloadData()
            }else if self.whichApiToProcess == "removetowishlist"{
                self.view.isUserInteractionEnabled = false
                NetworkManager.sharedInstance.showLoader(lotti: false )
                let sessionId = self.defaults.object(forKey:"wk_token");
                var requstParams = [String:Any]();
                requstParams["wk_token"] = sessionId;
                requstParams["product_id"] = self.productId;
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/removeFromWishlist", cuurentView: self){success,responseObject in
                    
                    if success == 1 {
                        let dict = responseObject as! NSDictionary;
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            self.view.isUserInteractionEnabled = true
                            NetworkManager.sharedInstance.dismissLoader()
                            if dict.object(forKey: "error") as! Int == 0{
                                NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
                self.cartTableView.reloadData()
            }
            else if self.whichApiToProcess == "voucharcode"{
                NetworkManager.sharedInstance.showLoader(lotti: false )
                requstParams["voucher"] = self.voucharCode;
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/applyVoucher", cuurentView: self){success,responseObject in
                    if success == 1 {
                        let dict = responseObject as! NSDictionary;
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            self.view.isUserInteractionEnabled = true
                            NetworkManager.sharedInstance.dismissLoader()
                            let dict = JSON(responseObject as! NSDictionary)
                            
                            if dict["error"].intValue == 1 {
                                NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                            }else{
                                NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                                self.whichApiToProcess = ""
                                self.callingHttppApi()
                                
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
                
            }
            else if self.whichApiToProcess == "couponcode"{
                NetworkManager.sharedInstance.showLoader(lotti: false )
                requstParams["coupon"] = self.couponCode;
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/applyCoupon", cuurentView: self){success,responseObject in
                    if success == 1 {
                        let dict = responseObject as! NSDictionary;
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            self.view.isUserInteractionEnabled = true
                            NetworkManager.sharedInstance.dismissLoader()
                            let dict = JSON(responseObject as! NSDictionary)
                            
                            if dict["error"].intValue == 0{
                                NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                                self.doFurtherProcessingWithResult()
                            }else{
                                NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
                
                
            }else if self.whichApiToProcess == "rewardpoint"{
                NetworkManager.sharedInstance.showLoader(lotti: false )
                requstParams["reward"] = self.rewardPoint;
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/applyPoints", cuurentView: self){success,responseObject in
                    if success == 1 {
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        let dict = JSON(responseObject as! NSDictionary)
                        if dict["fault"].intValue == 1{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }else{
                            if dict["error"].intValue == 0{
                                NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                                self.whichApiToProcess = ""
                                self.callingHttppApi()
                            }else{
                                NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
                
                
            }
            else{
                NetworkManager.sharedInstance.showLoader(lotti: false )
                let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
                requstParams["width"] = width
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/viewCart", cuurentView: self){success,responseObject in
                    if success == 1 {
                        let dict = responseObject as! NSDictionary;
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            self.view.isUserInteractionEnabled = true
                            
                            
                            self.myCartViewModel = CartViewModel(data: JSON(responseObject as! NSDictionary))
                            self.doFurtherProcessingWithResult()
                            NetworkManager.sharedInstance.dismissLoader()
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
                
            }
        }
        
        
    }
    
    func doFurtherProcessingWithResult() {
        DispatchQueue.main.async {
            self.view.isUserInteractionEnabled = true
            NetworkManager.sharedInstance.dismissLoader()
            if self.whichApiToProcess == "updateCart"{
                self.whichApiToProcess = ""
                self.callingHttppApi()
            }
            else if self.whichApiToProcess == "removeitem" || self.whichApiToProcess == "clearitem"{
                self.whichApiToProcess = ""
                self.callingHttppApi()
            }
            else if self.whichApiToProcess == "couponcode"{
                self.whichApiToProcess = ""
                self.callingHttppApi()
            }
            else{
                
                if self.myCartViewModel.getProductData.count > 0 {
                    self.tabBarController?.tabBar.items?[3].badgeValue = self.myCartViewModel.getTotalProducts
                    self.checkoutButton.isHidden = false
                    self.cartTableView.delegate = self
                    self.cartTableView.dataSource = self
                    
                    
                    let filteredData = self.myCartViewModel.getTotalAmount.last?.text
                  
                    self.totalCost = filteredData?.replacingOccurrences(of: ",", with: "").onlyNumbers().first as? Double ?? 0.0

                    self.cartTableView.reloadData()
                    self.cartTableView.updateConstraints()
                    self.cartTableView.isHidden = false
                    self.emptyView.isHidden = true
                    self.trashButton.isEnabled = true
                    NetworkManager.sharedInstance.updateCartShortCut(count:self.myCartViewModel.getTotalProducts,succ:true)

                }else{
                    self.tabBarController?.tabBar.items?[3].badgeValue = nil
                    self.checkoutButton.isHidden = true
                    self.cartTableView.isHidden = true
                    self.emptyView.isHidden = false
                    self.trashButton.isEnabled = false
                    NetworkManager.sharedInstance.updateCartShortCut(count:self.myCartViewModel.getTotalProducts,succ:false)
                    UIView.animate(withDuration: 1, animations: {() -> Void in
                        self.emptyView.emptyImages.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
                    }, completion: {(_ finished: Bool) -> Void in
                        UIView.animate(withDuration: 1, animations: {() -> Void in
                            self.emptyView.emptyImages.transform = CGAffineTransform(scaleX: 1, y: 1)
                        })
                    })
                }
            }
        }
    }
    
    //MARK:- Objective C Methods
    
    @objc
    func updateView() {
        self.viewWillAppear(true)
    }
    
    @objc
    func clearCartData(_ note: Notification) {
        whichApiToProcess = "";
        self.callingHttppApi()
    }
    
    @objc
    func browseCategory(sender: UIButton){
        print("brows categories pressees")
        self.tabBarController!.selectedIndex = 2
        
    }
    
    @objc
    func viewProduct(_ recognizer: UITapGestureRecognizer) {
        productId = myCartViewModel.getProductData[(recognizer.view?.tag)!].priductId
        productName = myCartViewModel.getProductData[(recognizer.view?.tag)!].productName
        productPrice = myCartViewModel.getProductData[(recognizer.view?.tag)!].price
        imageUrl = myCartViewModel.getProductData[(recognizer.view?.tag)!].productImgUrl
        self.performSegue(withIdentifier: "myproduct", sender: self);
    }
    
    @objc
    func updateCart(sender: UIButton){
        whichApiToProcess = "updateCart";
        quantityDict = [String:String]()
        
        for i in 0..<myCartViewModel.getProductData.count{
            quantityDict[myCartViewModel.getProductData[i].key] = myCartViewModel.getProductData[i].quantity
          
            
            
        }
        
        
        callingHttppApi()
    }
    
    @objc
    func removeFromToCart(sender: UIButton) {
        
        let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "pleaseconfirm"), message: NetworkManager.sharedInstance.language(key: "cartemtyinfo"), preferredStyle: .alert)
        let okBtn = UIAlertAction(title:NetworkManager.sharedInstance.language(key: "remove"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
            self.whichApiToProcess = "removeitem"
            self.productId = self.myCartViewModel.getProductData[sender.tag].key
            self.callingHttppApi();
            
            
        })
        let noBtn = UIAlertAction(title:NetworkManager.sharedInstance.language(key: "cancel"), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
        })
        AC.addAction(okBtn)
        AC.addAction(noBtn)
        self.parent!.present(AC, animated: true, completion: nil)
        
    }
    @objc
    func AddFromToCart(sender: UIButton) {
        self.whichApiToProcess = "addtowishlist"
        self.productId = self.myCartViewModel.getProductData[sender.tag].priductId
        self.productName = self.myCartViewModel.getProductData[sender.tag].productName
        if self.myCartViewModel.getProductData[sender.tag].wishlist_status == false{
            whichApiToProcess = "addtowishlist"
           //imageView.image = #imageLiteral(resourceName: "ic_wishlist_fill")
            self.myCartViewModel.getProductData[sender.tag].wishlist_status = true
        }else{
            whichApiToProcess = "removetowishlist"
           // imageView.image = #imageLiteral(resourceName: "ic_wishlist_empty")
            self.myCartViewModel.getProductData[sender.tag].wishlist_status = false
        }
        self.callingHttppApi();
        
    }
    @objc
    func applyVoucharCode(sender: UIButton) {
        
        
        
        //
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "addedExtraPointVC") as! addedExtraPointVC
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.textFieldTitle = "Voucher Code".localized
        vc.labelTitle = "entervouchar".localized
        
        
        
        
        
        vc.action = {
            if((vc.maintextFiels.text?.count)! == 0){
                NetworkManager.sharedInstance.showErrorSnackBar(msg: NetworkManager.sharedInstance.language(key: "entervouchar"))
                vc.dismiss(animated: true )
            }
            else{
                self.voucharCode =  vc.maintextFiels.text!
                self.whichApiToProcess = "voucharcode"
                self.callingHttppApi()
                vc.dismiss(animated: true )
            }
        }
        self.present( vc , animated: true )
        
        

    }
    
    @objc
    func applyRewardPoints(sender: UIButton) {
        
        
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "addedExtraPointVC") as! addedExtraPointVC
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.textFieldTitle = "Bonus points".localized
        vc.labelTitle = "Reward points code".localized
        vc.action = {
            if((vc.maintextFiels.text?.count)! == 0){
                NetworkManager.sharedInstance.showErrorSnackBar(msg:NetworkManager.sharedInstance.language(key: "fillrewardpoint"))
                vc.dismiss(animated: true)
                
            }
            else{
                self.rewardPoint = vc.maintextFiels.text!
                self.whichApiToProcess = "rewardpoint"
                self.callingHttppApi()
                vc.dismiss(animated: true)
            }
            
            
            
        }
        
        self.present(vc , animated: true )
     
    
    }
    
    @objc
    func applyCoupanCode(sender: UIButton) {
        
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "addedExtraPointVC") as! addedExtraPointVC
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.textFieldTitle = "Discount code".localized
        vc.labelTitle = "Enter the coupon code".localized
        
        vc.action = {
            if(vc.maintextFiels.text?.count)! == 0 {
                NetworkManager.sharedInstance.showErrorSnackBar(msg:NetworkManager.sharedInstance.language(key: "fillcouponcode"))
                vc.dismiss(animated: true )
                
            }
            else{
                self.couponCode = vc.maintextFiels.text!
                self.whichApiToProcess = "couponcode"
                self.callingHttppApi()
                vc.dismiss(animated: true )
            }
            
            
            
            
        }
        self.present(vc , animated: true )
        
        
        
        
        
        
//        let AC = UIAlertController(title:NetworkManager.sharedInstance.language(key: "entercoupan"), message: "", preferredStyle: .alert)
//        AC.addTextField { (textField) in
//            textField.placeholder = ""
//            textField.tintColor = Colors.ACCENT_COLOR
//        }
//        let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
//            let textField = AC.textFields![0]
//            if((textField.text?.count)! == 0){
//                NetworkManager.sharedInstance.showErrorSnackBar(msg:NetworkManager.sharedInstance.language(key: "fillcouponcode"))
//                
//            }
//            else{
//                self.couponCode = textField.text!;
//                self.whichApiToProcess = "couponcode"
//                self.callingHttppApi();
//            }
//        })
//        let noBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style:.destructive, handler: {(_ action: UIAlertAction) -> Void in
//        })
//        AC.addAction(okBtn)
//        AC.addAction(noBtn)
//        self.parent!.present(AC, animated: true, completion: nil)
    }
    
    @objc
    func applyShippingAndtax(sender: UIButton) {
        guard let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "CartShipmentController") as? CartShipmentController else { return }
        vc.modalPresentationStyle = .fullScreen
        self.present(vc, animated: true, completion: nil)
    }
    
    //MARK:- Methods
    func updateAPICall() {
        whichApiToProcess = "updateCart";
        quantityDict = [String:String]()
        
        for i in 0..<myCartViewModel.getProductData.count{
            quantityDict[myCartViewModel.getProductData[i].key] = myCartViewModel.getProductData[i].quantity
            
        }
        callingHttppApi()
    }
    
    func checkOutAsGuest(alertAction: UIAlertAction!) {
        self.performSegue(withIdentifier: "proceddToCheckout", sender: self)
    }
    
    func registerAndCheckOut(alertAction: UIAlertAction!) {
        self.performSegue(withIdentifier: "cartToCreateAccount", sender: self)
    }
    
    func existingUser(alertAction: UIAlertAction!) {
        self.performSegue(withIdentifier: "cartToCustomerLogin", sender: self)
    }
    
    func cancelDeletePlanet(alertAction: UIAlertAction!) {
    }
    
    func openProduct(_sender : UITapGestureRecognizer){
        productName = myCartViewModel.getProductData[(_sender.view?.tag)!].productName
        productId = myCartViewModel.getProductData[(_sender.view?.tag)!].priductId
        imageUrl = myCartViewModel.getProductData[(_sender.view?.tag)!].productImgUrl
        productPrice = myCartViewModel.getProductData[(_sender.view?.tag)!].price
        self.performSegue(withIdentifier: "myproduct", sender: self)
    }
}

//MARK:- TableView Methods
extension MyCart: TableViewMethods {
    public func numberOfSections(in tableView: UITableView) -> Int{
        return 4
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if myCartViewModel.getProductData.count != 0 {
            self.productsLabel.text = "products".localized +  "(" +  myCartViewModel.totalProducts + ")"
        }else {
            self.productsLabel.text = ""
            self.productsLabel.isHidden = true
        }
        if section == 0{
        return myCartViewModel.getProductData.count
        }else if section == 1{
            return 1
        } else if section == 2 {
           
            return 1
        } else{
            return myCartViewModel.getTotalAmount.count
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell:CartTableViewCell = tableView.dequeueReusableCell(withIdentifier: "cell") as! CartTableViewCell
            
            cell.productName.text = myCartViewModel.getProductData[indexPath.row].productName
            cell.priceValue.text = myCartViewModel.getProductData[indexPath.row].price
            cell.subTotalValue.text = myCartViewModel.getProductData[indexPath.row].subTotal
            cell.productImageView.loadImageFrom(url:myCartViewModel.getProductData[indexPath.row].productImgUrl , dominantColor: "ffffff")
            
            let optionArray = myCartViewModel.getProductData[indexPath.row].optionData
            cell.qtyTextField.text = myCartViewModel.getProductData[indexPath.row].quantity
            
            
           // cell.qtyStepper.tag = indexPath.row
            cell.stepTag = indexPath.row
            cell.myCartViewModel = myCartViewModel
            
//            cell.qtyStepper.value = Double(myCartViewModel.getProductData[indexPath.row].quantity)!
//            
//            
            
            if self.myCartViewModel.getProductData[indexPath.row].wishlist_status == false{
             
                
                cell.moveToWishlistBtn.setImage (UIImage(systemName: "heart"), for: .normal)
                cell.moveToWishlistBtn.imageView?.tintColor = UIColor.black
            }else{
                
                cell.moveToWishlistBtn.setImage(UIImage(systemName: "heart.fill")?.withTintColor(UIColor.red), for: .normal)
                cell.moveToWishlistBtn.imageView?.tintColor = UIColor.systemRed
                
             
            }
            cell.removeButton.tag = indexPath.row
            cell.removeButton.addTarget(self, action: #selector(removeFromToCart(sender:)), for: .touchUpInside)
            cell.moveToWishlistBtn.tag = indexPath.row
            cell.moveToWishlistBtn.addTarget(self, action: #selector(AddFromToCart(sender:)), for: .touchUpInside)
            cell.arTag.isHidden = true
            
            
            let Gesture1 = UITapGestureRecognizer(target: self, action: #selector(self.viewProduct))
            Gesture1.numberOfTapsRequired = 1
            cell.productImageView.isUserInteractionEnabled = true
            cell.productImageView.addGestureRecognizer(Gesture1)
            cell.productImageView.tag = indexPath.row
            cell.extraLabel.text = ""
            
            var optionData:String = ""
            
            for i in 0..<optionArray.count{
                let dict = optionArray[i] ;
                if i != 0 {
                    optionData += "\n"
                }
                optionData += dict["name"].stringValue+" : "+dict["value"].stringValue
            }
            cell.extraLabel.text = optionData
            
            if !myCartViewModel.getProductData[indexPath.row].isAnimate{
                cell.productImageView.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
                UIView.animate(withDuration: 0.5, animations: {() -> Void in
                    cell.productImageView.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
                }, completion: {(_ finished: Bool) -> Void in
                    UIView.animate(withDuration: 0.5, animations: {() -> Void in
                        cell.productImageView.transform = CGAffineTransform(scaleX: 1, y: 1)
                        self.myCartViewModel.getProductData[indexPath.row].isAnimate = true
                    })
                })
            }
            
            if myCartViewModel.cartproductDataModel[indexPath.row].stock == 0{
                cell.stockMessageLabel.text  = "outofstock".localized
            }else{
                cell.stockMessageLabel.text = ""
            }
            if myCartViewModel.cartproductDataModel[indexPath.row].is_ar{
                cell.arTag.isHidden = false
            }
            cell.delegate = self
            cell.updateIndicator.stopAnimating()
            return cell
        }else if indexPath.section == 1{
            let cell:ExtraCartTableViewCell = tableView.dequeueReusableCell(withIdentifier: "extracell") as! ExtraCartTableViewCell
            cell.applyVoucharCode.addTarget(self, action: #selector(applyVoucharCode(sender:)), for: .touchUpInside)
            cell.updateCartButton.tag = indexPath.row
            cell.updateCartButton.addTarget(self, action: #selector(updateCart(sender:)), for: .touchUpInside)
            cell.applyCoupanCodeButton.tag = indexPath.row
            cell.applyCoupanCodeButton.addTarget(self, action: #selector(applyCoupanCode(sender:)), for: .touchUpInside)
            if !self.myCartViewModel.coupon_status{
                cell.view3.isHidden = true
            }
            if !self.myCartViewModel.voucher_status{
                cell.view1.isHidden = true
            }
            cell.shippingandTaxButton.addTarget(self, action: #selector(applyShippingAndtax(sender:)), for: .touchUpInside)
            cell.applyrewardButton.addTarget(self, action: #selector(applyRewardPoints(sender:)), for: .touchUpInside)
            
            if self.myCartViewModel.rewardTitle == "" {
                cell.view4.isHidden = true
            } else {
                cell.view4.isHidden = false
            }
            cell.layoutIfNeeded()
            return cell
        }  else if indexPath.section == 2{
            
            
            let cell:tabbyAndTamaraview = tableView.dequeueReusableCell(withIdentifier: "tabbyAndTamaraview") as! tabbyAndTamaraview
            let ammount : Double = self.totalCost / 4
            let  tamaraText = "Split in up to 4 payments and pay as low as".localized + ammount.withFormattedAmount +  " " + "SAR".localized + " " + ", or pay in full!".localized + " " + "tamaraLearn more".localized
            let tabbyText = "or 4 interest-free payments of".localized + " " + ammount.withFormattedAmount  + " " + "SAR" + " " + "TabbyLearnMore".localized
            
            cell.selectionStyle = .none
            cell.tabbyView.layer.addBasicShadow(cornerRadius: 16)
            cell.tamaraView.layer.addBasicShadow(cornerRadius: 16)
            cell.tamaraLabel.text = tamaraText
            cell.tabbyLabel.text = tabbyText
            cell.tabbyLabel.underlinerange(wholeText: tabbyText , underline: "Learn more".localized)
            cell.tamaraLabel.underlinerange(wholeText: tamaraText, underline: "tamaraLearn more".localized)
            self.handleMainTabs(tabby: cell.tabbyView , tamara: cell.tamaraView)
          
            cell.layoutIfNeeded()
           
            return cell
            
        } else{
            
            
            
            let cell:PriceCellTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PriceCellTableViewCell") as! PriceCellTableViewCell
            cell.title.text = myCartViewModel.getTotalAmount[indexPath.row].title
            cell.value.text = myCartViewModel.getTotalAmount[indexPath.row].text
           
            
            
            
            return cell
        }
    }
}

extension String {
    func onlyNumbers() -> [NSNumber] {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let charset = CharacterSet.init(charactersIn: " ,")
        return matches(for: "[+-]?([0-9]+([., ][0-9]*)*|[.][0-9]+)").compactMap { string in
            return formatter.number(from: string.trimmingCharacters(in: charset))
        }
    }

    // https://stackoverflow.com/a/54900097/4488252
    func matches(for regex: String) -> [String] {
        guard let regex = try? NSRegularExpression(pattern: regex, options: [.caseInsensitive]) else { return [] }
        let matches  = regex.matches(in: self, options: [], range: NSMakeRange(0, self.count))
        return matches.compactMap { match in
            guard let range = Range(match.range, in: self) else { return nil }
            return String(self[range])
        }
    }
}





