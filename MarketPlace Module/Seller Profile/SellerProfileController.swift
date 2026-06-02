//
//  SellerProfileController.swift
//  OpenCartMpV3
//
//  Created by kunal on 06/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit
import FirebaseAnalytics

class SellerProfileController: UIViewController,SellerContactControllerHandlerDelegate,ProductViewControllerHandlerDelegate {
    func addtoCartClick(productId: String) {
        print(productId)
    }
    
    
    var sellerProfileViewModel:SellerProfileViewModel!
    var catalogProductViewModel:CatalogProductViewModel!
    var message:String = ""
    var heading:String = ""
    var reviewSignal:Bool = false
    var productId:String = ""
    var productName:String = ""
    var imageUrl:String = ""
    var whichApiToProcess:String = ""
    var sellerId : String!
    var sellerName:String!
    var alsoShowProductData = false
    
    @IBOutlet var contactusButton: UIButton!
    @IBOutlet weak var sellerProfileTableView: UITableView!
    
    @IBOutlet weak var tapView: UIView!
    @IBOutlet weak var productSnippetView: UIView!
    @IBOutlet weak var productImage: UIImageView!
    @IBOutlet weak var productNameLbl: UILabel!
    @IBOutlet weak var productPriceLbl: UILabel!
    @IBOutlet weak var productSpecialPriceLbl: UILabel!
    @IBOutlet weak var productStockLbl: UILabel!
    @IBOutlet weak var productManufactureLbl: UILabel!
    @IBOutlet weak var visitProductBtn: UIButton!
    
    var gc: UIGestureRecognizer?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = sellerName
        setUpTableView()
        tapView.isHidden = true
        productSnippetView.isHidden = true
        contactusButton.applyCorner()
        contactusButton.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.PRIMARY_COLOR, defaultColor: Colors.ACCENT_COLOR)
        
        productSnippetView.shadowBorder()
        productSnippetView.layer.cornerRadius = 10
        gc = UITapGestureRecognizer(target: self, action: #selector(hideProductSnippet))
        tapView.addGestureRecognizer(gc!)
        visitProductBtn.setTitle("visitproduct".localized, for: .normal)
        visitProductBtn.backgroundColor = Colors.PRIMARY_COLOR
        visitProductBtn.setTitleColor(UIColor.white, for: .normal)
        visitProductBtn.contentEdgeInsets = UIEdgeInsets(top: 0, left: 15, bottom: 0, right: 15)
        visitProductBtn.applyCorner()

    }
    
    override func viewWillAppear(_ animated: Bool) {
        tabBarController?.tabBar.isHidden = false
        callingHttppApi()
    }
    
    @objc
    func hideProductSnippet() {
        productSnippetView.isHidden = true
        alsoShowProductData = false
        tapView.removeGestureRecognizer(gc!)
        tapView.removeFromSuperview()
    }
    
    private func setUpTableView() {
        sellerProfileTableView.register(UINib(nibName: "SellerProfileTopViewCell", bundle: nil), forCellReuseIdentifier: "SellerProfileTopViewCell")
        sellerProfileTableView.register(UINib(nibName: "SellerProductTableViewCell", bundle: nil), forCellReuseIdentifier: "SellerProductTableViewCell")
        sellerProfileTableView.register(UINib(nibName: "SellerContactTableViewCell", bundle: nil), forCellReuseIdentifier: "SellerContactTableViewCell")
       
      
        self.sellerProfileTableView.separatorColor = UIColor.clear
    }
    
    func addToCart(productId:String,hasOption:Int,image:String,name:String){
        if hasOption == 1{
            self.productId = productId
            productName = name
            imageUrl = image
            self.performSegue(withIdentifier: "catalogproduct", sender: self)
        }else{
            self.productId = productId
            self.productName = name
            self.whichApiToProcess = "addtocart"
            self.callingExtraHttpi()
        }
    }
    
    @IBAction func contactUsClick(_ sender: UIButton) {
        if defaults.object(forKey: "customer_id") != nil{
            let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "ContactUsSellerController") as? ContactUsSellerController
            vc?.seller_id = self.sellerId
            self.navigationController?.pushViewController(vc!, animated: true)
        }else{
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: NetworkManager.sharedInstance.language(key: "loginrequired"), preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "CustomerLogin") as? CustomerLogin
                self.navigationController?.pushViewController(vc!, animated: true)
            })
            let cancelBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .default, handler: nil)
            AC.addAction(okBtn)
            AC.addAction(cancelBtn)
            self.present(AC, animated: true, completion: nil)
        }
        
    }
    
    @IBAction func visitProductAction(_ sender: Any) {
        hideProductSnippet()
        self.performSegue(withIdentifier: "catalogproduct", sender: self)
    }
    
    func viewAllClick(type:String,name:String){
        
    }
    
    
    func loginRequest(){
        var loginRequest = [String:String]()
        loginRequest["apiKey"] = API_USER_NAME
        loginRequest["apiPassword"] = API_KEY.md5
        if defaults.object(forKey: "language") != nil{
            loginRequest["language"] = defaults.object(forKey: "language") as? String
        }
        if defaults.object(forKey: "currency") != nil{
            loginRequest["currency"] = defaults.object(forKey: "currency") as? String
        }
        if defaults.object(forKey: "customer_id") != nil{
            loginRequest["customer_id"] = defaults.object(forKey: "customer_id") as? String
        }
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self){val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
              
                defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                defaults.synchronize()
                self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest()
            }
        }
    }
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader(lotti: false)
        let sessionId = defaults.object(forKey:"wk_token")
        let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId
        requstParams["width"] = width
        requstParams["id"] = sellerId
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/getSellerProfile", cuurentView: self){success,responseObject in
            if success == 1 {
                let dict = responseObject as! NSDictionary
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool
                    if fault == true{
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
                        self.sellerProfileViewModel = SellerProfileViewModel(data: JSON(responseObject as! NSDictionary))
                        if self.alsoShowProductData {
                            self.fetchProductData()
                        } else {
                            self.doFurtherWithData()
                        }
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
    }
    
    fileprivate func fetchProductData() {
        var requstParams = [String:Any]();
        requstParams["width"] = SCREEN_WIDTH
        requstParams["product_id"] = self.productId
        let sessionId = defaults.object(forKey:"wk_token");
        requstParams["wk_token"] = sessionId
        requstParams["profile_page"] = "1"
        
        let customer_id = sharedPrefrence.value(forKey: "customer_id") as? String ?? ""
        if customer_id != "" {
            requstParams["customer_id"] = customer_id
        }
        
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader(lotti: false )
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/getProduct", cuurentView: self) {
            success,responseObject in
            if success == 1 {
                let dict = responseObject as! NSDictionary
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool
                    if fault == true{
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.fetchProductData()
                        }
                    }
                }else{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    let dict = JSON(responseObject as! NSDictionary)
                    if dict["error"].intValue == 1{
                        self.alsoShowProductData = false
                        self.doFurtherWithData()
                    }else{
                        self.catalogProductViewModel = CatalogProductViewModel(productData:dict)
                        self.doFurtherWithData()
                    }
                    
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
    }
    
    func doFurtherWithData() {
        sellerProfileTableView.dataSource = sellerProfileViewModel
        sellerProfileTableView.delegate = sellerProfileViewModel
        sellerProfileViewModel.profileViewController = self
        sellerProfileViewModel.sellerId = sellerId
        sellerProfileTableView.reloadDataWithAutoSizingCellWorkAround()
        if self.alsoShowProductData {
            tapView.isHidden = false
            productSnippetView.isHidden = false
            productNameLbl.text = self.catalogProductViewModel.getProductName
            productStockLbl.text = self.catalogProductViewModel.getStock
            productStockLbl.textColor = .systemGreen
            productPriceLbl.text = self.catalogProductViewModel.getPrice
            
            if !self.catalogProductViewModel.productImages.isEmpty {
                productImage.loadImageFrom(url: self.catalogProductViewModel.productImages[0].imageURL ,
                                           dominantColor: self.catalogProductViewModel.productImages[0].dominant)
            }
            productSpecialPriceLbl.isHidden = true
            if self.catalogProductViewModel.getSpecialprice != 0 && self.catalogProductViewModel.getSpecialprice  > 0{
                productPriceLbl.text = self.catalogProductViewModel.catalogProductModel.formatted_special;
                let attributeString = NSMutableAttributedString(string: self.catalogProductViewModel.getPrice)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
                productSpecialPriceLbl.attributedText = attributeString
                productSpecialPriceLbl.isHidden = false
            }
            if self.catalogProductViewModel.catalogProductModel.manufacturer != ""{
                productManufactureLbl.text = "manufacturer".localised+" : "+self.catalogProductViewModel.catalogProductModel.manufacturer
            }
        }
    }
    
    func contactViewClick(value:Int){
        if value == 1{
            heading = sellerProfileViewModel.sellerProfileDataModel.aboutStoreTxt
            message = sellerProfileViewModel.sellerProfileDataModel.companyDescription
            self.performSegue(withIdentifier: "sellerdescription", sender: self)
        }else if value == 2{
            heading = sellerProfileViewModel.sellerProfileDataModel.profileTxt
            message = sellerProfileViewModel.sellerProfileDataModel.shortProfileDescription
            self.performSegue(withIdentifier: "sellerdescription", sender: self)
        }else if value == 6{
            heading = "contactseller".localized
            message = (sellerProfileViewModel.sellerProfileDataModel.sellerProfileData?.telephone  ?? "")+"\n"+(sellerProfileViewModel.sellerProfileDataModel.sellerProfileData?.email ?? "")
            self.performSegue(withIdentifier: "sellerdescription", sender: self)
        }else if value == 3{
            reviewSignal = true
            self.performSegue(withIdentifier: "sellerreviews", sender: self)
        }else if value == 4{
            reviewSignal = false
            self.performSegue(withIdentifier: "sellerreviews", sender: self)
        }else if value == 5{
            self.performSegue(withIdentifier: "googlemaps", sender: self)
        }
    }
    
    func productClick(name:String,image:String,id:String){
        productId = id
        productName = name
        imageUrl = image
        self.performSegue(withIdentifier: "catalogproduct", sender: self)
//        let storyboard = UIStoryboard(name: "Main", bundle: nil)
//        guard let nextController = storyboard.instantiateViewController(withIdentifier: "CatalogProduct") as? CatalogProduct else { return }
//        nextController.sellerId = sellerId
//        navigationController?.pushViewController(nextController, animated: true)

    }
    
    func addToWishList(productID:String,type:String,name:String){
        let customerId = sharedPrefrence.object(forKey: "customer_id")
        if(customerId == nil){
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: NetworkManager.sharedInstance.language(key: "loginrequired"), preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
            })
            AC.addAction(okBtn)
            self.present(AC, animated: true, completion: nil)
        }else{
            self.productId = productID
            self.productName = name
            self.sellerProfileViewModel.sellerproducts.forEach {
                if $0.productId == self.productId {
                    if $0.wishlist_status {
                        self.whichApiToProcess = "removetowishlist"
                    } else {
                        self.whichApiToProcess = "addtowishlist"
                    }
                    return
                }
            }
            self.callingExtraHttpi()
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "sellerdescription") {
            let viewController:SellerDescriptionViewController = segue.destination as UIViewController as! SellerDescriptionViewController
            viewController.descriptionMessage = message
            viewController.heading = heading
        }else if (segue.identifier! == "sellerreviews") {
            let viewController:SellerReviewViewController = segue.destination as UIViewController as! SellerReviewViewController
            viewController.sellerProfileViewModel = sellerProfileViewModel
            viewController.reviewSignal = self.reviewSignal
            viewController.sellerId = self.sellerId
        }else if (segue.identifier! == "catalogproduct") {
            let viewController:CatalogProduct = segue.destination as UIViewController as! CatalogProduct
            viewController.productImageUrl = self.imageUrl
            viewController.productId = self.productId
            viewController.sellerId = self.sellerId
            viewController.productName = self.productName
            viewController.productPrice = ""
            viewController.profile_page = false
        }else if (segue.identifier! == "googlemaps") {
            let viewController:GoogleMap = segue.destination as UIViewController as! GoogleMap
            viewController.countryName = sellerProfileViewModel.sellerProfileDataModel.country
        }
    }
    
    
    
    
    
    func callingExtraHttpi(){
        if self.whichApiToProcess == "addtowishlist"{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader(lotti: false )
            let sessionId = defaults.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["product_id"] = self.productId
            requstParams["wk_token"] = sessionId
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/addToWishlist", cuurentView: self){success,responseObject in
                if success == 1{
                    let dict = responseObject as! NSDictionary;
                    
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingExtraHttpi()
                            }
                        }
                    }else{
                    
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        let dict = JSON(responseObject as! NSDictionary)
                        if dict["error"].intValue == 0{
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                            Analytics.logEvent(AnalyticsEventAddToWishlist,
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                            Analytics.logEvent("ADD_TO_WISHLIST",
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                            self.sellerProfileViewModel.sellerproducts.forEach {
                                if $0.productId == self.productId {
                                    $0.wishlist_status = true
                                    return
                                }
                            }
                            self.sellerProfileTableView.reloadData()
                        }else{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingExtraHttpi()
                }
            }
            
        }else if self.whichApiToProcess == "addtocart"{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader(lotti: false)
            let sessionId = defaults.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["wk_token"] = sessionId;
            let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
            requstParams["width"] = width
            requstParams["product_id"] = self.productId
            requstParams["quantity"] = "1"
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/addToCart", cuurentView: self){val,responseObject in
                if val == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingExtraHttpi()
                            }
                        }
                    }else{
                      
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        let dict = responseObject as! NSDictionary
                        if dict.object(forKey: "error") as! Int == 0{
                            Analytics.logEvent(AnalyticsEventAddToCart,
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                            Analytics.logEvent("ADD_TO_CART",
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                            let data = dict.object(forKey: "total") as! String
                            self.tabBarController!.tabBar.items?[3].badgeValue = data.components(separatedBy: " ")[0]
                            
                        }else{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: dict.object(forKey: "message") as! String)
                        }
                        
                    }
                    
                }else if val == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingExtraHttpi()
                    
                    
                }
            }
        }else if whichApiToProcess == "removetowishlist"{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader(lotti: false)
            let sessionId = defaults.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["wk_token"] = sessionId;
            requstParams["product_id"] = productId;
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/removeFromWishlist", cuurentView: self){success,responseObject in
                
                if success == 1 {
                    
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingExtraHttpi()
                            }
                        }
                    }else{
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        if dict.object(forKey: "error") as! Int == 0{
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                            self.sellerProfileViewModel.sellerproducts.forEach {
                                if $0.productId == self.productId {
                                    $0.wishlist_status = false
                                    return
                                }
                            }
                            self.sellerProfileTableView.reloadData()
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingExtraHttpi();
                }
            }
        }
    }
}
