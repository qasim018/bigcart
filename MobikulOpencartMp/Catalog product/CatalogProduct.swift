//
//  CatalogProduct.swift
//  Magento2MobikulNew
//
//  Created by Kunal Parsad on 10/08/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit
import MobileCoreServices
import Alamofire
import QuickLook
import FirebaseAnalytics
import SDWebImage
import SwiftUI
import TamaraSDK



class CatalogProduct: UIViewController ,RelatedProductHandlerDelegate {
    //MARK: - Outlets
    @IBOutlet weak var tamaraSecView: UIView!
    
    @IBOutlet weak var offersButtonOutlet: UIButton!
    //    @IBOutlet weak var showOffersButtonHeight: NSLayoutConstraint!
    @IBOutlet weak var tabbySecLabel: UILabel!
    @IBOutlet weak var tamaraLabel: UILabel!
    //@IBOutlet weak var tabbyHeight: NSLayoutConstraint!
   // @IBOutlet weak var tabbyView: UIView!
    
    
    @IBOutlet weak var tabbySecView: UIView!
    @IBOutlet weak var colorCollectionHeight: NSLayoutConstraint!
    
    @IBOutlet weak var addedOffersView: UIView!
    
    @IBOutlet weak var offersViewHeight: NSLayoutConstraint!
    @IBOutlet weak var offersViewLabel: UILabel!
    
    @IBOutlet weak var labelshippingEstimate: UILabel!
    @IBOutlet weak var viewShippingEstimate: UIView!
    @IBOutlet weak var tableviewShippingMethod: UITableView!
    @IBOutlet weak var tableviewHeightShippingMethod: NSLayoutConstraint!
    
    @IBOutlet weak var sellerInfoViewHeight: NSLayoutConstraint!
    
    @IBOutlet weak var availabilityStockLbl: UILabel!
    @IBOutlet weak var specialrice: UILabel!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var imageViewTamara: UIImageView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var collectionViewHeightConstarints: NSLayoutConstraint!
    @IBOutlet var parentView: UIView!
   // @IBOutlet weak var addToCartView: UIView!
    @IBOutlet weak var productNameLabel: UILabel!
    @IBOutlet weak var productpriceLabel: UILabel!
    @IBOutlet weak var pageControl: UIPageControl!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var addToCartButton: UIButton!
    @IBOutlet weak var gotobagbutton: UIButton!
    @IBOutlet weak var optionView: UIView!
    @IBOutlet weak var optionViewHeightConstarints: NSLayoutConstraint!
    @IBOutlet weak var modelLabel: UILabel!
    @IBOutlet weak var rewardPointLabel: UILabel!
    @IBOutlet weak var ratingView: UIView!
    @IBOutlet weak var ratingValue: UILabel!
    @IBOutlet weak var totalReview: UILabel!
    @IBOutlet weak var labelDiscountPercentage: UILabel!
    @IBOutlet weak var addYourReviewButton: UIButton!
   // @IBOutlet weak var quantityLabel: UILabel!
    @IBOutlet weak var quantityValue: UILabel!
  //  @IBOutlet weak var stepper: UIStepper!
    @IBOutlet weak var wishListAndSahreView: UIView!
    @IBOutlet weak var shareLabel: UILabel!
    @IBOutlet weak var addToWishListLabel: UILabel!
    //@IBOutlet weak var internalAddToCartButton: UIButton!
    @IBOutlet weak var descriptionView: UIView!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var viewAllReviewsView: UIView!
    @IBOutlet weak var viewAllReviewLabel: UILabel!
    @IBOutlet weak var additionInfoLabel: UILabel!
    @IBOutlet weak var additionalInfoView: UIView!
    @IBOutlet var wishListIcon: UIImageView!
    @IBOutlet var infoImage: UIImageView!
    @IBOutlet var quantityWarningMessage: UILabel!
    @IBOutlet var arButton: UIButton!
    @IBOutlet var manufactureLabel: UILabel!
    @IBOutlet var sellerNameButton: UIButton!
    @IBOutlet weak var taxAmount: UILabel!
    @IBOutlet weak var timeSlotView: UIView!
    @IBOutlet weak var timeSlotHeight: NSLayoutConstraint!
    @IBOutlet weak var cartIcon: BadgeBarButtonItem!
    @IBOutlet weak var searchIcon: UIBarButtonItem!
    @IBOutlet weak var productCatalogCollection: UICollectionView!
    @IBOutlet weak var warningViewAdded: UIStackView!
    @IBOutlet weak var sellerInfoAddedRate: JStarRatingView!
    @IBOutlet weak var sellerInfoView: UIView!
    @IBOutlet weak var modelView: UIView!
    
    
    
    //MARK:- Properties
    var catalogProductViewModel:CatalogProductViewModel!
    var cellHeight:CGFloat = SCREEN_HEIGHT/3.5
    var cellWidth:CGFloat = SCREEN_WIDTH
    var productId:String = ""
    var productName:String = ""
    var productPrice:String = ""
    var productImageUrl:String = ""
    let defaults = UserDefaults.standard
    var imageArrayUrl:NSMutableArray = []
    var dominantColor:NSMutableArray = []
    var selectArr  = [Int:JSON]()
    var selectID  = [Int:String]()
    var keyBoardFlag:Int = 1
    var whichApiToProcess:String = ""
    var radioId = [Int: String]()
    var fileCodeValue = ""
    var optionDictionary = [String:AnyObject]()
    var goToBagFlag:Bool = false
    var currentOptionTag:Int = 0
    var childZoomingScrollView, parentZoomingScrollView :UIScrollView!
    var imageview,imageZoom : UIImageView!
    var currentTag:NSInteger = 0
    var pager:UIPageControl!
    var weatherData:Data?
    var sellerId : String?
    var fileName:String!
    var isCart:Bool = false
    var previewItem:URL!
    var productOptionArray : JSON!
    var isDeepLinking = false
    var passOffers : JSON  = []
    var superViewTag : Int = 0
    var MainproductOptionArray : JSON?
    var selectedButtonIndexPath: String?
    var SelectSellerTag : Int = 0
    var selectetedOPTIONID : String = ""
    //MARK: Hyperlocal Dependencies
    var profile_page = true {
        didSet {
            navigationItem.title = productName
            if mainView != nil {
                mainView.isHidden = profile_page
            }
        }
    }
    var sellerProfilePageRedirectCallBack: ((String, String) -> Void)?
    var deliveryID = -1
    
    //MARK: - View Life Cycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.colorCollectionHeight.constant = 0
        self.tamaraSecView.layer.addBasicShadow(cornerRadius: 12)
        self.tabbySecView.layer.addBasicShadow(cornerRadius: 12)
        productCatalogCollection.delegate = self
        productCatalogCollection.dataSource = self
        sellerInfoView.isHidden = true
        sellerInfoViewHeight.constant = 0
        //self.tabbyHeight.constant = 0
       
        
        tableviewShippingMethod.delegate = self
        tableviewShippingMethod.dataSource = self
        
        tableviewShippingMethod.estimatedRowHeight = 50
        tableviewHeightShippingMethod.constant = 0
        tableviewShippingMethod.register(UINib(nibName: "ProductShippingMethodTVCell", bundle: nil), forCellReuseIdentifier: "ProductShippingMethodTVCell")
        
        if let languageCode = sharedPrefrence.object(forKey: "language") as? String{
            if languageCode == "ar" {
                imageViewTamara.image = UIImage.init(named: "tamara-arabic")
            }else {
                imageViewTamara.image = UIImage.init(named: "tamara")
            }
        }        
        
        self.modelView.layer.addBasicShadow(cornerRadius: 8)
        sellerInfoView.layer.addBasicShadow(cornerRadius: 8)
        self.addYourReviewButton.layer.addBasicShadow(cornerRadius: 12)
        self.warningViewAdded.layer.addBasicShadow(cornerRadius: 1)
        self.addToCartButton.layer.addBasicShadow(cornerRadius: 12)
        self.gotobagbutton.layer.addBasicShadow(cornerRadius: 12 )
        self.optionView.layer.addBasicShadow(cornerRadius: 12)
        self.addedOffersView.layer.addBasicShadow(cornerRadius: 12)
        
//        self.labelshippingEstimate.text = catalogProductViewModel.catalogProductModel.shippmentEstimate
        
        ratingView.isHidden = true
        timeSlotView.isHidden = true
#if HYPERLOCAL
        if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
           status {
            mainView.isHidden = profile_page
            if !profile_page {
                self.navigationItem.title = productName
            }
        }
#endif
        ratingView.applyGradientToTopView(colours: Colors.STARGRADIENT, locations: nil)
        
        self.navigationController?.isNavigationBarHidden = false
        let nib = UINib(nibName: "CatalogProductImage", bundle:nil)
        self.collectionView.register(nib, forCellWithReuseIdentifier: "catalogimage" )
        
        scrollView.delegate = self
        collectionViewHeightConstarints.constant = SCREEN_HEIGHT/3.5
        collectionView.delegate = self;
        collectionView.dataSource = self
        collectionView.reloadData()
        if productImageUrl != ""{
            imageArrayUrl.add(productImageUrl);
        }
        productNameLabel.text = productName
        productpriceLabel.text = productPrice
        self.tabBarController?.tabBar.isHidden = true
        callingHttppApi()
        
        
        self.addToCartButton.setTitle("addtocart".localized, for: .normal)
        self.gotobagbutton.setTitle("gotobag".localized, for: .normal)
        self.gotobagbutton.imagePadding(spacing: 8)
        self.addToCartButton.imagePadding(spacing: 8)
        

        
#if DEMO
        internalAddToCartButton.setTitleColor(Colors.PRIMARY_COLOR, for: .normal)
        internalGoToBagButton.setTitleColor(Colors.ACCENT_COLOR, for: .normal)
        addToCartButton.setTitleColor(Colors.PRIMARY_COLOR, for: .normal)
        gotobagbutton.setTitleColor(Colors.ACCENT_COLOR, for: .normal)
#endif
        
        descriptionView.layer.addBasicShadow(cornerRadius: 5)
        viewAllReviewsView.layer.addBasicShadow(cornerRadius: 5)
        additionalInfoView.layer.addBasicShadow(cornerRadius: 5)

        
        descriptionLabel.text = "description".localized
        viewAllReviewLabel.text = "viewallreview".localized
        additionInfoLabel.text = "additionalinfo".localized
        
        
        descriptionLabel.textColor = Colors.ACCENT_COLOR
        viewAllReviewLabel.textColor = Colors.ACCENT_COLOR
        additionInfoLabel.textColor = Colors.ACCENT_COLOR
        self.quantityWarningMessage.isHidden = true
        self.infoImage.isHidden = true
        self.addYourReviewButton.isHidden = true
        self.viewAllReviewsView.isHidden = true
        self.ratingView.isHidden = true
        self.totalReview.text = ""
        self.arButton.isHidden = true
        self.arButton.layer.cornerRadius = 4;
        self.arButton.layer.masksToBounds = true
        manufactureLabel.text = ""
        sellerNameButton.isHidden = true
        //  internalCartView.isHidden = true
        
        self.handleMainTabs()
   
        
    }


    override func viewWillAppear(_ animated: Bool) {
        if isDeepLinking {
         // nothing
        }else{
        self.tabBarController?.tabBar.isHidden = true
        if let value = Int(tabBarController!.tabBar.items?[3].badgeValue ?? "0") {
            self.cartIcon.badgeNumber = value
        }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.tabBarController?.tabBar.isHidden = false
    }
    
    //MARK:- IBActions
    @IBAction func ClickOnSeller(_ sender: UIButton) {
        #if MARKETPLACE || HYPERLOCAL
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "SellerProfileController") as? SellerProfileController
        vc?.sellerId = self.catalogProductViewModel.catalogProductModel.sellerID
        vc?.sellerName = self.catalogProductViewModel.catalogProductModel.sellerName
        self.navigationController?.pushViewController(vc!, animated: true)
        #endif
    }
    
    @IBAction func plusMiuns(_ sender: UIButton) {
        switch sender.tag {
          
        case 0 :
            let value = Int ( self.quantityValue.text ?? "1")
           quantityValue.text = String(format:"%d",Int( value! + 1 ))
            
        case 1 :
            let value = Int ( self.quantityValue.text ?? "1")
            if value! > 1 {
                quantityValue.text = String(format:"%d",Int( value! - 1 ))
            }
            
        default:
            break
        }
    }
    @IBAction func goToCartPageViaCartIcon(_ sender: BadgeBarButtonItem) {
        if !self.isCart {
            self.tabBarController!.selectedIndex = 3
        } else {
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
    
    @IBAction func searchIconClicked(_ sender: UIBarButtonItem) {
        self.tabBarController?.selectedIndex = 1
    }
    
    @IBAction func dismissKeyboard(_ sender: Any) {
        view.endEditing(true)
    }
    
    
    @IBAction func stepperClick(_ sender: UIStepper) {
        quantityValue.text = String(format:"%d",Int(sender.value))
    }
    
    @IBAction func additionalInfoClick(_ sender: UITapGestureRecognizer) {
        self.performSegue(withIdentifier: "specifiaction", sender: self)
    }
    
    @IBAction func addReviewClick(_ sender: UIButton) {
        sender.animateSmallWhenPressed()
        if self.catalogProductViewModel.catalogProductModel.review_status == 1 && self.catalogProductViewModel.catalogProductModel.review_guest == 0{
            NetworkManager.sharedInstance.showWarningSnackBar(msg: "loginrequired".localized)
        }else{
            self.performSegue(withIdentifier: "writeReview", sender: self)
        }
    }
    
    @IBAction func arButtonClick(_ sender: UIButton) {
        let filename = "product"+self.productId+".usdz"
        let fileURL = self.catalogProductViewModel.catalogProductModel.ar_url
        activityIndicator.startAnimating()
        NetworkManager.sharedInstance.downloadARFile(filename: filename, arUrl: fileURL, taskCallback: { (value, fileData) in
            if value{
                if let data = fileData{
                    self.activityIndicator.stopAnimating()
                    self.previewItem = data
                    let previewController = QLPreviewController()
                    previewController.dataSource = self
                    self.present(previewController, animated: true)
                }
            }
            self.activityIndicator.stopAnimating()
        })
    }
    
    
    @IBAction func showOffersPopUp(_ sender: UIButton) {
        

        let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "AddedSellerOffersVC") as! AddedSellerOffersVC
        vc.modalTransitionStyle = .coverVertical
        vc.modalPresentationStyle = .overCurrentContext
        vc.offers =  self.passOffers
        vc.mainPrice =  self.catalogProductViewModel.getPrice
        vc.action = { index in
            self.addAsellerAction(index: index )
            
        }
        self.present(vc , animated: true )
    }
    
    
    
    @IBAction func goToBag(_ sender: Any) {
      
        goToBagFlag = true;
        self.addToCartAction(UIButton())
    }
    
    @IBAction func reviewsClick(_ sender: UITapGestureRecognizer) {
        self.performSegue(withIdentifier: "reviewsData", sender: self)
    }
    
    @IBAction func description(_ sender: UITapGestureRecognizer) {
        self.performSegue(withIdentifier: "gotodescription", sender: self)
    }
    
    @IBAction func shareToOther(_ sender: UITapGestureRecognizer) {
        view.endEditing(true)
        //MARK: Analytic Event
        Analytics.logEvent(AnalyticsEventScreenView,
                           parameters: [AnalyticsParameterScreenName: "CatalogProduct",
                                        AnalyticsParameterScreenClass: "CatalogProduct.class"])
        Analytics.logEvent(AnalyticsEventShare,
                           parameters:[AnalyticsParameterItemName: productName,
                                       AnalyticsParameterItemID: productId])
        Analytics.logEvent("SHARE",
                           parameters:[AnalyticsParameterItemName: productName,
                                       AnalyticsParameterItemID: productId])
        let productUrl = catalogProductViewModel.getHref
        let activityItems = [productUrl]
        let activityController = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
        activityController.popoverPresentationController?.sourceView = self.view
        if UI_USER_INTERFACE_IDIOM() != .phone {
            activityController.popoverPresentationController?.sourceRect = CGRect(x: CGFloat(self.view.frame.size.width / 2), y: CGFloat(self.view.frame.size.height / 4), width: CGFloat(0), height: CGFloat(0))
        }
        self.present(activityController, animated: true, completion: nil)
    }
    
    @IBAction func addToWishListClick(_ sender: UITapGestureRecognizer) {
        let customerId = defaults.object(forKey: "customer_id")
        if(customerId == nil) {
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: NetworkManager.sharedInstance.language(key: "loginrequired"), preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "CustomerLogin") as? CustomerLogin
                self.navigationController?.pushViewController(vc!, animated: true)
            })
            let cancelBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .default, handler: nil)
            AC.addAction(okBtn)
            AC.addAction(cancelBtn)
            
            self.present(AC, animated: true, completion: nil)
        } else {
            if self.catalogProductViewModel.catalogProductModel.wishlist_status == 0{
                whichApiToProcess = "adtowishlist"
            }else{
                whichApiToProcess = "removewishlist"
            }
            callingHttppApi();
        }
    }
    
    @IBAction func showRelatedProducts(_ sender: Any) {
        
        if catalogProductViewModel.relatedProduct.count > 0{
            self.tabBarController?.tabBar.isHidden = true
            let popOverVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "relatedproduct") as! RelatedProductController
            popOverVC.catalogProductViewModel = catalogProductViewModel;
            popOverVC.delegate = self
            popOverVC.controller = self
            popOverVC.modalPresentationStyle = .overCurrentContext
            popOverVC.modalTransitionStyle = .coverVertical
            self.present(popOverVC, animated: true, completion: nil)
        }else{
            NetworkManager.sharedInstance.showWarningSnackBar(msg:  "norelatedproduct".localized )
        }
    }
    
    
    
    @IBAction func addToCartAction(_ sender: UIButton) {
       
        self.addToCartActionContent(sellerId: sellerId)
       
    }
    
    @objc
    func openImage(_sender : UITapGestureRecognizer){
        self.zoomAction()
    }
    
    
    @objc
    func selectColor(_sender : UITapGestureRecognizer) {
      
        
        
    }
    
    func extractPrice(from text: String) -> Double? {
        // Regular expression to match numbers with decimal
        let pattern = "\\d+\\.\\d+"
        
        // Search for the first occurrence of the price in the text
        if let range = text.range(of: pattern, options: .regularExpression) {
            let priceString = String(text[range])
            return Double(priceString) // Convert the extracted string to Double
        }
        
        // Return nil if no valid price is found
        return nil
    }
    
    func extractKeyValue(from jsonString: String) -> [String: String]? {
        // Convert the JSON string into Data
        guard let jsonData = jsonString.data(using: .utf8) else {
            print("Invalid JSON string")
            return nil
        }
        do {
            // Deserialize the JSON data into a dictionary
            if let jsonDictionary = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: String] {
                // Return the dictionary
                return jsonDictionary
            }
        } catch {
            print("Error deserializing JSON: \(error.localizedDescription)")
        }
        return nil
    }

    
    
    
    func callingHttppApi(){
        
       // NetworkManager.sharedInstance.showLoader()

        DispatchQueue.main.async{
         
            let sessionId = self.defaults.object(forKey:"wk_token");
            let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
            self.view.isUserInteractionEnabled = false
            
            if self.whichApiToProcess == "addtocart"{
                
                var productPrice = 0.0
                if let price = self.extractPrice(from: self.catalogProductViewModel.catalogProductModel.price ?? "") {
                    productPrice = price
                }

                let specialprice = Double(self.catalogProductViewModel.catalogProductModel.specialPrice)
                let catalogPrice = Double(self.catalogProductViewModel.catalogProductModel.catalog_price)
                                
                NetworkManager.sharedInstance.showLoader(lotti:  false)
                var requstParams = [String:String]();
                requstParams["width"] = width
                requstParams["product_id"] = self.productId
                requstParams["wk_token"] = sessionId as? String
                requstParams["quantity"] = self.quantityValue.text
                #if HYPERLOCAL
                if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
                   status,
                   let time_slot = self.catalogProductViewModel.time_slots,
                   time_slot.wk_hyperlocal_addon_status {
                    requstParams["selectedday"] = TimeSlotModel.Days_Array[self.deliveryID]
                }
                #endif
                do {
                    let jsonSortData =  try JSONSerialization.data(withJSONObject: self.optionDictionary, options: .prettyPrinted)
                    let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
                                        
                    if specialprice > 0 || productPrice > catalogPrice {
                        //"option[7524]”: "10019”,
                        var keyvalue = ""
                        var valueValue = ""
                        if let result = self.extractKeyValue(from: jsonSortString) {
                            for (key, value) in result {
                                //print("Key: \(key), Value: \(value)")
                                keyvalue = key
                                valueValue = value
                            }
                        }
                        
                        //requstParams["option[\(optionKey)]"] = optionValue
                        requstParams["option[\(keyvalue)]"] = valueValue
                        
                    } 
                    else {
                        // current flow
                        requstParams["option"] = jsonSortString
                    }
                
                }
                catch {
                    print(error.localizedDescription)
                }
                
                
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/addToCart", cuurentView: self){success,responseObject in
                    if success == 1{
                        let dict = responseObject as! NSDictionary;
                        NetworkManager.sharedInstance.dismissLoader()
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
                            let dict = responseObject as! NSDictionary
                            if dict.object(forKey: "error") as! Int == 0{
                                NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                                Analytics.logEvent(AnalyticsEventAddToCart,
                                                   parameters:[AnalyticsParameterItemName: self.productName,
                                                               AnalyticsParameterItemID: self.productId])
                                Analytics.logEvent("ADD_TO_CART",
                                                   parameters:[AnalyticsParameterItemName: self.productName,
                                                               AnalyticsParameterItemID: self.productId])
                                let data = dict.object(forKey: "total") as! String
                                self.tabBarController!.tabBar.items?[3].badgeValue = data.components(separatedBy: " ")[0]
                                if let value = Int(data.components(separatedBy: " ")[0]) {
                                    self.cartIcon.badgeNumber = value
                                }
                                if self.goToBagFlag && !self.isCart{
                                    self.tabBarController!.selectedIndex = 3
                                }else{
                                    if self.goToBagFlag  && self.isCart{
                                        self.navigationController?.popToRootViewController(animated: true)
                                    }
                                }
                                
                            }else{
                                NetworkManager.sharedInstance.showWarningSnackBar(msg: dict.object(forKey: "message") as! String)
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
            }
            else if self.whichApiToProcess == "adtowishlist"{
                NetworkManager.sharedInstance.showLoader(lotti:  false  )
                var requstParams = [String:Any]();
                requstParams["product_id"] = self.productId
                requstParams["wk_token"] = sessionId
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/addToWishlist", cuurentView: self){success,responseObject in
                    if success == 1{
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
                                self.catalogProductViewModel.catalogProductModel.wishlist_status = 1
                                self.wishListIcon.image = UIImage(systemName: "heart.fill")
                                self.wishListIcon.tintColor = .systemRed
                                
                                Analytics.logEvent(AnalyticsEventAddToWishlist,
                                                   parameters:[AnalyticsParameterItemName: self.productName,
                                                               AnalyticsParameterItemID: self.productId])
                                Analytics.logEvent("ADD_TO_WISHLIST",
                                                   parameters:[AnalyticsParameterItemName: self.productName,
                                                               AnalyticsParameterItemID: self.productId])
                                
                            }else{
                                NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
            }else if self.whichApiToProcess == "removewishlist"{
                NetworkManager.sharedInstance.showLoader(lotti:  false )
                self.view.isUserInteractionEnabled = false
                NetworkManager.sharedInstance.showLoader()
                let sessionId = self.defaults.object(forKey:"wk_token");
                var requstParams = [String:Any]();
                requstParams["wk_token"] = sessionId;
                requstParams["product_id"] = self.productId;
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/removeFromWishlist", cuurentView: self){success,responseObject in
                    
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
                                self.catalogProductViewModel.catalogProductModel.wishlist_status = 0
                        
                                self.wishListIcon.image = UIImage(systemName: "heart")
                                self.wishListIcon.tintColor = .black
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
            }
            else{
                
                NetworkManager.sharedInstance.showLoader(lotti: self.whichApiToProcess == "changeColor" ? false : true   )
                self.parentView.isUserInteractionEnabled = false
                var requstParams = [String:Any]();
                requstParams["width"] = width
                requstParams["product_id"] = self.productId
                requstParams["wk_token"] = sessionId
                let customer_id = sharedPrefrence.value(forKey: "customer_id") as? String ?? ""
                if customer_id != "" {
                    requstParams["customer_id"] = customer_id
                }
                if let sellerId = self.sellerId {
                    requstParams["seller_id"] = sellerId
                }
                #if HYPERLOCAL
                if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
                   status,
                   !self.profile_page {
                    requstParams["profile_page"] = "1"
                } else if !self.profile_page {
                    requstParams["profile_page"] = "1"
                }
                #endif
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/getProduct", cuurentView: self){success,responseObject in
                    if success == 1{
                       
                        let dict = responseObject as! NSDictionary
                     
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
                            self.parentView.isUserInteractionEnabled = true
                            let dict = JSON(responseObject as! NSDictionary)
                            if dict["error"].intValue == 1{
                                
                                
                                
                                NetworkManager.sharedInstance.showErrorSnackBar(msg: NetworkManager.sharedInstance.language(key: "productnotexist"))
                                self.navigationController?.popViewController(animated: true)
                            }else{
                                
                                
                                
                                #if HYPERLOCAL
                                if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
                                   status,
                                   self.profile_page {
                                    if dict["error"].intValue == 0 && dict["seller_id"].intValue != 0 {
                                        self.sellerProfilePageRedirectCallBack?(dict["seller_id"].stringValue, self.productId)
                                    } else {
                                        self.profile_page = false
                                        self.callingHttppApi()
                                    }
                                } else {
                                    if dict["error"].intValue == 0 && dict["seller_id"].intValue != 0 && dict.indices.count <= 2 {
                                        self.sellerProfilePageRedirectCallBack?(dict["seller_id"].stringValue, self.productId)
                                    } else {
                                        self.catalogAPIResponse(responseObject: responseObject as! NSDictionary)
                                    }
                                }
                                #else
                                     self.catalogAPIResponse(responseObject: responseObject as! NSDictionary)
                                #endif
                            }
                            NetworkManager.sharedInstance.dismissLoader()
                            
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
            }
        }
    }
    
    
    func getOfferLabel () {
//        for i in 0..<self.catalogProductViewModel.getOption.count {
//            let dict = JSON(self.catalogProductViewModel.getOption[i])
//            if dict["type"].stringValue == "select" {
//                let options  = JSON(dict["product_option_value"].arrayObject ?? [])
//                self.offersViewLabel.text =  "\(options.count)"  + "more offers available from other sellers".localized
//                self.passOffers = options
//                
//                if options == [] ||  self.offersViewLabel.text == "no offers" {
//                
//                    self.addedOffersView.isHidden = true
//                    self.offersViewHeight.constant = 0
//                    self.view.layoutIfNeeded()
//                } else {
//                    print(" 🧰 no 🧰")
//                }
//            }}
        
        self.addedOffersView.isHidden = true
        self.offersViewHeight.constant = 0
        self.view.layoutIfNeeded()
        
        
    }
    
    
    
    
    fileprivate func catalogAPIResponse(responseObject: NSDictionary) {
        let data = JSON(responseObject )
        var ProductDict = [String: Any]()
        ProductDict["name"] = data["name"].stringValue
        ProductDict["ProductID"] = data["product_id"].stringValue
        ProductDict["image"] = data["images"].arrayValue.count>0 ? data["images"].arrayValue[0]["popup"].stringValue:"a.jpeg"
        let price = data["price"].stringValue
        ProductDict["price"] = (price == "" || price == "false") ? "" : price
        ProductDict["DateTime"] = String(describing: Date())
        ProductDict["specialPrice"] = data["special"].floatValue
        ProductDict["formatted_special"] = data["formatted_special"].stringValue
        ProductDict["hasOption"] = data["options"].arrayValue.count > 0 ? "1" : "0"
        
        _ = ProductViewModel(data: JSON(ProductDict))
        
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "refreshRecentView"), object: nil)
        //MARK:- Analytic Event
        Analytics.logEvent(AnalyticsEventScreenView,
                           parameters: [AnalyticsParameterScreenName: "CatalogProduct",
                                        AnalyticsParameterScreenClass: "CatalogProduct.class"])
        Analytics.logEvent(AnalyticsEventViewItem,
                           parameters:[AnalyticsParameterItemName: data["name"].stringValue,
                                       AnalyticsParameterItemID: data["product_id"].stringValue])
        Analytics.logEvent("VIEW_ITEM", parameters:[AnalyticsParameterItemName: data["name"].stringValue,
                                                    AnalyticsParameterItemID: data["product_id"].stringValue])
        
        self.catalogProductViewModel = CatalogProductViewModel(productData:JSON(responseObject))
        
        // add swiftui tabby view
        if self.catalogProductViewModel.getSpecialprice != 0 && self.catalogProductViewModel.getSpecialprice  > 0 {
            let ammount : Double =  ( Double(self.catalogProductViewModel.getSpecialprice) / 4)
            
            let tamaraText = "Split in up to 4 payments and pay as low as".localized + ammount.withFormattedAmount +  " " + "SAR".localized + " " + ", or pay in full!".localized + " " + "tamaraLearn more".localized
            self.tamaraLabel.underlinerange(wholeText: tamaraText, underline: "tamaraLearn more".localized)
            
//            let tamaraNewText = "Split your payment in 4, interest-free payments.".localized + " " + "tamaraLearn more".localized
//            self.tamaraLabel.underlinerange(wholeText: tamaraNewText, underline: "tamaraLearn more".localized)
            
            
            
            
            let tabbyText = "or 4 interest-free payments of".localized + " " + ammount.withFormattedAmount  + " " + "SAR" + " " + "TabbyLearnMore".localized
            self.tabbySecLabel.underlinerange(wholeText: tabbyText , underline: "Learn more".localized)
        } else {
//            let ammount : Double  =   (self.catalogProductViewModel.getPrice.replacingOccurrences(of: ",", with: "").onlyNumbers().first as? Double ?? 0.0 ) / 4
            
            
            let ammount: Double = (self.AmountConvertToDouble(from: self.catalogProductViewModel.getPrice) ?? 0.0) / 4
            
            let tamaraText = "Split in up to 4 payments and pay as low as".localized + ammount.withFormattedAmount +  " " + "SAR".localized + " " + ", or pay in full!".localized + " " + "tamaraLearn more".localized
            self.tamaraLabel.underlinerange(wholeText: tamaraText, underline: "tamaraLearn more".localized)
            
//            let tamaraNewText = "Split your payment in 4, interest-free payments.".localized + " " + "tamaraLearn more".localized
//            self.tamaraLabel.underlinerange(wholeText: tamaraNewText, underline: "tamaraLearn more".localized)
            
  
            
            
            let tabbyText = "or 4 interest-free payments of".localized + " " + ammount.withFormattedAmount + " " + "SAR" + " " + "TabbyLearnMore".localized
            self.tabbySecLabel.underlinerange(wholeText: tabbyText , underline: "Learn more".localized)
        }
        
        
//        if self.catalogProductViewModel.getSpecialprice != 0 && self.catalogProductViewModel.getSpecialprice  > 0{
//            self.presentTabbySwiftuiView(productCost: "", spacial: Double(self.catalogProductViewModel.getSpecialprice))
//           

        self.doFurtherProcessingWithResult()
        
        
    }
  
    func AmountConvertToDouble(from value: String) -> Double? {
        // Remove non-numeric characters except the decimal separator
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "en_US") // Adjust to your locale if needed
        formatter.numberStyle = .decimal

        // Replace Arabic numerals with standard English numerals
        var cleanedValue = value.replacingOccurrences(of: "[^0-9.,]", with: "", options: .regularExpression)
        if cleanedValue.last == "." {
            cleanedValue.removeLast()
        }
        // Convert to number
        if let number = formatter.number(from: cleanedValue) {
            return number.doubleValue
        }
        return nil // Return nil if conversion fails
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
                self.loginRequest()
            }
        }
    }
    
    
    
    
    func doFurtherProcessingWithResult(){
        DispatchQueue.main.async{ [self] in
            self.getOfferLabel()
            self.activityIndicator.stopAnimating()
            self.productNameLabel.text = self.catalogProductViewModel.getProductName
            self.availabilityStockLbl.text = self.catalogProductViewModel.getStock
            if self.catalogProductViewModel.getStock == "متوفر" ||  self.catalogProductViewModel.getStock == "In Stock" {
                self.availabilityStockLbl.textColor = UIColor.systemGreen
            } else {
                self.availabilityStockLbl.textColor = UIColor.systemRed
            }
            
            self.productpriceLabel.text = self.catalogProductViewModel.getPrice
            self.ratingValue.text = self.catalogProductViewModel.getRating
            
            if self.catalogProductViewModel.catalogProductModel.ratingValue > 0{
                self.ratingView.isHidden = false
                self.sellerInfoAddedRate.rating = self.catalogProductViewModel.catalogProductModel.ratingValue
            } else {
                self.sellerInfoAddedRate.rating = 0
            }
            
            if self.catalogProductViewModel.reviewsData.count > 0{
                self.totalReview.text = self.catalogProductViewModel.catalogProductModel.reviews
            }
            
            if self.catalogProductViewModel.catalogProductModel.model != "" {
                self.modelLabel.text = "Model: ".localized +  self.catalogProductViewModel.catalogProductModel.model
            }
            
            if self.catalogProductViewModel.catalogProductModel.reward != "" {
                self.rewardPointLabel.text = "Reward: ".localized +
                self.catalogProductViewModel.catalogProductModel.reward
            }
            
            self.imageArrayUrl = []
            self.dominantColor = []
            
          
           
            
           for i in 0..<self.catalogProductViewModel.getProductImages.count{
            self.imageArrayUrl.add(self.catalogProductViewModel.getProductImages[i].imageURL)
            self.dominantColor.add(self.catalogProductViewModel.getProductImages[i].dominant)
        }
        

            
            
            self.collectionView.reloadData()
            self.pageControl.numberOfPages = self.imageArrayUrl.count
            if self.imageArrayUrl.count == 1{
                self.pageControl.isHidden = true
            }
            
            
            
            if self.catalogProductViewModel.catalogProductModel.minimum > 1 {
                let value =   String(format:"%d",self.catalogProductViewModel.catalogProductModel.minimum)
                self.quantityValue.text = value
                
                
                self.quantityValue.text = String ( self.catalogProductViewModel.catalogProductModel.minimum )
//                self.stepper.value = Double(self.catalogProductViewModel.catalogProductModel.minimum)
//                self.stepper.minimumValue = Double(self.catalogProductViewModel.catalogProductModel.minimum)
                
                
                
                self.quantityWarningMessage.text = "minimumqtywarning".localized+" "+value
                self.quantityWarningMessage.isHidden = false
                self.infoImage.isHidden = false
            }
            
            if self.catalogProductViewModel.attributes_Data.count > 0 {
                self.additionalInfoView.isHidden = false;
            }
            else{
                self.additionalInfoView.isHidden = true;
            }
            
            if self.catalogProductViewModel.catalogProductModel.wishlist_status == 1{
                self.wishListIcon.image = UIImage(systemName: "heart.fill")
                self.wishListIcon.tintColor = .systemRed
            }
            if self.catalogProductViewModel.catalogProductModel.manufacturer != ""{
                self.manufactureLabel.text = "manufacturer".localised+" : "+self.catalogProductViewModel.catalogProductModel.manufacturer
            }
            
            // for add review option
            let customerId = self.defaults.object(forKey: "customer_id")
            if(customerId == nil){
                if  self.catalogProductViewModel.catalogProductModel.review_status == 1 && self.catalogProductViewModel.catalogProductModel.review_guest == 1{
                    self.addYourReviewButton.isHidden = false
                }else if self.catalogProductViewModel.catalogProductModel.review_status == 1 && self.catalogProductViewModel.catalogProductModel.review_guest == 0{
                    self.addYourReviewButton.isHidden = true
                }
                
            }else{
                if self.catalogProductViewModel.catalogProductModel.review_status == 1{
                    self.addYourReviewButton.isHidden = false
                }
            }
            
            if self.catalogProductViewModel.catalogProductModel.review_status == 1{
                self.viewAllReviewsView.isHidden = false
            }
            
            // seller Info
            if self.catalogProductViewModel.catalogProductModel.sellerID != ""{
                let name =  self.catalogProductViewModel.catalogProductModel.sellerName
                
                self.sellerNameButton.setTitle(name, for: .normal)
                self.sellerNameButton.isHidden = false
                
                sellerInfoView.isHidden = false
                sellerInfoViewHeight.constant = 110
                UIView.animate(withDuration: 0.5) {
                    self.view.layoutIfNeeded()
                }
            }
            
            // for managing AR
            if self.catalogProductViewModel.catalogProductModel.is_ar == 1{
                self.arButton.isHidden = false
            }
            
            //MARK: - ------------------------------------ Options ------------------------------------------------
            self.specialrice.isHidden = true
            
            if self.catalogProductViewModel.getSpecialprice != 0 && self.catalogProductViewModel.getSpecialprice  > 0{
                self.productpriceLabel.text = self.catalogProductViewModel.catalogProductModel.formatted_special;
                
                let attributeString = NSMutableAttributedString(string: self.catalogProductViewModel.getPrice)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
                self.specialrice.attributedText = attributeString
                self.specialrice.isHidden = false
                self.specialrice.textColor = .systemRed
                                
                let actualPrice = catalogProductViewModel.getPrice.toDoubleGetAmount() ?? 0.0
                let discountPercentage = catalogProductViewModel.getSpecialprice
                let discount = ((actualPrice - Double(discountPercentage)) / actualPrice) * 100
                
                self.labelDiscountPercentage.text = "\(Int(discount))%"
            }
            
            if self.catalogProductViewModel.catalogProductModel.taxAmount != ""{
                self.taxAmount.text = "extax".localized+" "+self.catalogProductViewModel.catalogProductModel.taxAmount
            }
            
            let shippingHeight = self.catalogProductViewModel.catalogProductModel.shippmentEstimate.count
            
            tableviewHeightShippingMethod.constant = CGFloat(shippingHeight * 50)
            tableviewShippingMethod.reloadData()
            
            
            if shippingHeight == 0 {
                self.viewShippingEstimate.isHidden = false
                self.labelshippingEstimate.text = "sorryOfferCannotBeDelivered".localized
            } else {
                self.viewShippingEstimate.isHidden = true
            }
            
            
            
            // ,,,,,,, test
            
            //if self.whichApiToProcess != "changeColor" {
            setUpCustomOptions()
            //}
            
            
            #if HYPERLOCAL
            var Y:CGFloat = 0
            if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
               status,
               let time_slot = self.catalogProductViewModel.time_slots,
               time_slot.wk_hyperlocal_addon_status {
                self.timeSlotView.isHidden = false
                let titleLbl = UILabel(
                    frame: CGRect(
                        x: 5,
                        y: Y,
                        width: self.timeSlotView.frame.width - 10,
                        height: 40))
                let tempTitle = "* " + "Delivery Slots".localized
                let range = (tempTitle as NSString).range(of: "*")
                let mutableAttributedString = NSMutableAttributedString.init(string: tempTitle)
                mutableAttributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.red, range: range)
                titleLbl.attributedText = mutableAttributedString
                titleLbl.font = UIFont.init(name: BOLDFONT, size: 18.0)
                self.timeSlotView.addSubview(titleLbl)
                Y += 40
                var buttonArray:NSMutableArray = []
                for i in 1...7 {
                    let data = time_slot.fetchDataByDay(day: i)
                    print(data)
                    self.timeSlotView.addSubview(
                        self.setUpTimeSlot(
                            stime: data.0,
                            ltime: data.1,
                            dstatus: data.2,
                            Y: Y,
                            tag: 2525+i,
                            day: data.3,
                            &buttonArray))
                    Y += 40
                }
                let radioButton:RadioButton = RadioButton()
                radioButton.groupButtons = buttonArray as! [RadioButton]
            }
            self.timeSlotHeight.constant = Y
            #endif
        }
    }
   
    
//    fileprivate func setUpCustomOptions() {
//        var Y:CGFloat = 0
//        
//        if self.catalogProductViewModel.getOption.count > 0 {
//            
//            for i in 0..<self.catalogProductViewModel.getOption.count {
//                let dict = JSON(self.catalogProductViewModel.getOption[i]);
//                let optionLbl = UILabel(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 30))
//                optionLbl.textColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black)
//                optionLbl.font = UIFont(name: BOLDFONT, size: 15)
//                if dict["required"].intValue == 1{
//                    optionLbl.halfTextColorChange(fullText: dict["name"].stringValue+" *", changeText: "*", changeColor: .systemRed)
//                }else{
//                    if  ( dict["name"].stringValue == "اللون" || dict["name"].stringValue == "color" )  {
//                        optionLbl.text = ""
//                    } else {
//                        optionLbl.text = dict["name"].stringValue
//                    }
//                }
//                self.optionView.addSubview(optionLbl)
//                if  ( dict["name"].stringValue == "اللون" || dict["name"].stringValue == "color" )  {
//                } else {
//                    Y += 30;
//                }
//                if dict["type"].stringValue == "radio" {
//                    if  ( dict["name"].stringValue == "اللون" || dict["name"].stringValue == "color" )  {
//                        
//                        self.superViewTag = i
//                        self.MainproductOptionArray = JSON(dict["product_option_value"].arrayObject!)
//                        self.productCatalogCollection.reloadData()
//                    }
//                    
//                    
//                    let subOptionView = UIView(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 30))
//                    subOptionView.isUserInteractionEnabled = true
//                    self.optionView.addSubview(subOptionView)
//                    subOptionView.tag = i
//                    self.radioId[i] = ""
//                    let productOptionArray : JSON = JSON(dict["product_option_value"].arrayObject!)
//                    let buttonArray:NSMutableArray = []
//                    var internalY:CGFloat = 0
//                    for j in 0..<productOptionArray.count {
//                        let btn = RadioButton(frame: CGRect(x: 5, y: internalY, width: subOptionView.frame.size.width, height: 30))
//                        btn.setTitle(productOptionArray[j]["name"].stringValue, for: .normal)
//                        btn.setTitleColor(UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black), for: .normal)
//                        btn.titleLabel?.font = UIFont.init(name: REGULARFONT, size: 13.0)
//                        btn.setImage(UIImage(named: "ratio 3"), for: .normal)
//                        
//                        btn.setImage(UIImage(named: "ratio 1"), for: .selected)
//                        
//                        
//                        
//                        if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
//                            if languageCode == "ar"{
//                                btn.contentHorizontalAlignment = .right
//                            }else{
//                                btn.contentHorizontalAlignment = .left
//                            }
//                        }
//                        btn.titleEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 0)
//                        btn.addTarget(self, action: #selector(self.onRadioButtonValueChangedAccount), for:.touchUpInside)
//                        btn.tag = j
//                        btn.contentEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 6 )
//                        subOptionView.addSubview(btn)
//                        internalY += 40;
//                        buttonArray.add(btn)
//                        
//                        if   dict["name"].stringValue == "اللون" || dict["name"].stringValue == "color"   {
//                            subOptionView.isHidden = true
//                        }
//                       
//                    }
//                   
//                    if   dict["name"].stringValue == "اللون" || dict["name"].stringValue == "color"   {
//                        Y += 0
//                    } else {
//                        var paymentInformationContainerFrame = subOptionView.frame
//                        paymentInformationContainerFrame.size.height = internalY
//                        subOptionView.frame = paymentInformationContainerFrame
//                        let radioButton:RadioButton = RadioButton()
//                        radioButton.groupButtons = buttonArray as! [RadioButton]
//                        Y += internalY;
//                    }
//                    
//                } else if dict["type"].stringValue == "checkbox" {
//                    let subOptionView = UIView(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 30))
//                    subOptionView.isUserInteractionEnabled = true
//                    subOptionView.tag = 8000 + i;
//                    self.optionView.addSubview(subOptionView)
//                    let productOptionArray : JSON = JSON(dict["product_option_value"].arrayObject!)
//                    var internalY:CGFloat = 0
//                    
//                    for j in 0..<productOptionArray.count {
//                        let checkBox = UISwitch(frame: CGRect(x:10, y:internalY, width:40, height:40))
//                        checkBox.isOn = false
//                        checkBox.tag = j
//                        subOptionView.addSubview(checkBox)
//                        let name = UILabel(frame: CGRect(x: checkBox.frame.size.width+25, y: internalY, width: self.optionView.frame.size.width - 60, height: 30))
//                        name.textColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black)
//                        if let lang = UserDefaults.standard.object(forKey: "language") as? String {
//                            if lang == "ar" {
//                                name.textAlignment = .right
//                            }else{
//                                name.textAlignment = .left
//                            }
//                        } else {
//                            name.textAlignment = .natural
//                        }
//                        name.font = UIFont.init(name: REGULARFONT, size: 13.0)
//                        
//                        if productOptionArray[j]["price"].stringValue != "" && productOptionArray[j]["price"].stringValue != "false"{
//                            name.text = productOptionArray[j]["name"].stringValue+" ("+productOptionArray[j]["price_prefix"].stringValue+productOptionArray[j]["price"].stringValue+")"
//                        }else{
//                            name.text = productOptionArray[j]["name"].stringValue
//                        }
//                        subOptionView.addSubview(name)
//                        internalY += 50
//                    }
//                    var paymentInformationContainerFrame = subOptionView.frame
//                    paymentInformationContainerFrame.size.height = internalY
//                    subOptionView.frame = paymentInformationContainerFrame
//                    
//                        Y += internalY;
//                  
//                    
//                } else if dict["type"].stringValue == "text" {
//                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
//                    textField.placeholder = "entertext".localized
//                    textField.borderStyle = UITextField.BorderStyle.roundedRect
//                    textField.keyboardType = UIKeyboardType.default
//                    textField.tag = 9000
//                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
//                    textField.tintColor = Colors.ACCENT_COLOR
//                    textField.applyAlingment()
//                    self.optionView.addSubview(textField)
//                    Y += 60
//                    
//                } else if dict["type"].stringValue == "date" {
//                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
//                    textField.placeholder = "selectdate".localized
//                    textField.tag = 1000;
//                    textField.borderStyle = UITextField.BorderStyle.roundedRect
//                    textField.addTarget(self, action: #selector(self.selectDatePicker), for: UIControl.Event.editingDidBegin)
//                    textField.keyboardType = UIKeyboardType.default
//                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
//                    textField.tintColor = Colors.ACCENT_COLOR
//                    textField.applyAlingment()
//                    self.optionView.addSubview(textField)
//                    Y += 60
//                    
//                } else if dict["type"].stringValue == "time" {
//                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
//                    textField.placeholder = "selecttime".localized
//                    textField.tag = 2000;
//                    textField.borderStyle = UITextField.BorderStyle.roundedRect
//                    textField.addTarget(self, action: #selector(self.selectDatePicker), for: UIControl.Event.editingDidBegin)
//                    textField.keyboardType = UIKeyboardType.default
//                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
//                    textField.tintColor = Colors.ACCENT_COLOR
//                    textField.applyAlingment()
//                    self.optionView.addSubview(textField)
//                    Y += 60
//                    
//                } else if dict["type"].stringValue == "datetime" {
//                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
//                    textField.placeholder = "selectdateandtime".localized
//                    textField.tag = 3000;
//                    textField.borderStyle = UITextField.BorderStyle.roundedRect
//                    textField.addTarget(self, action: #selector(self.selectDatePicker), for: UIControl.Event.editingDidBegin)
//                    textField.keyboardType = UIKeyboardType.default
//                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
//                    textField.tintColor = Colors.ACCENT_COLOR
//                    textField.applyAlingment()
//                    self.optionView.addSubview(textField)
//                    Y += 60
//                    
//                } else if dict["type"].stringValue == "textarea" {
//                    let textView = UITextView(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 80))
//                    textView.keyboardType = UIKeyboardType.default
//                    textView.tag = 10000
//                    textView.font = UIFont.init(name: REGULARFONT, size: 13.0)
//                    textView.layer.borderColor = UIColor.darkGray.cgColor
//                    textView.layer.borderWidth = 0.5
//                    textView.applyAlingment()
//                    self.optionView.addSubview(textView)
//                    Y += 90
//                    
//                } else if dict["type"].stringValue == "select" {
//                    self.selectArr[i] = JSON(dict["product_option_value"].arrayObject ?? [])
//                    self.selectID[i] = ""
//                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
//                    textField.placeholder = "pleaseselect".localized
//                    textField.tag = 7000 + i;
//                    textField.borderStyle = UITextField.BorderStyle.roundedRect
//                    textField.addTarget(self, action: #selector(self.selectOptionPicker), for: UIControl.Event.editingDidBegin)
//                    textField.keyboardType = UIKeyboardType.default
//                    textField.tintColor = Colors.ACCENT_COLOR
//                    textField.applyAlingment()
//                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
//                    self.optionView.addSubview(textField)
//                    Y += 60
//                    
//                } else if dict["type"].stringValue == "file" {
//                    self.fileCodeValue = ""
//                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
//                    textField.placeholder = "pleaseselectfile".localized
//                    textField.tag = 15000;
//                    textField.borderStyle = UITextField.BorderStyle.roundedRect
//                    textField.addTarget(self, action: #selector(self.selectFile), for: UIControl.Event.editingDidBegin)
//                    textField.keyboardType = UIKeyboardType.default
//                    textField.tintColor = Colors.ACCENT_COLOR
//                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
//                    textField.applyAlingment()
//                    self.optionView.addSubview(textField)
//                    Y += 60
//                    
//                }
//                self.optionViewHeightConstarints.constant = Y
//            }
//        }
//    }
    
    fileprivate func setUpCustomOptions() {
        var Y:CGFloat = 0
        
        if self.catalogProductViewModel.getOption.count > 0 {
            
            for i in 0..<self.catalogProductViewModel.getOption.count {
                let dict = JSON(self.catalogProductViewModel.getOption[i]);
                let optionLbl = UILabel(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 30))
                optionLbl.textColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black)
                optionLbl.font = UIFont(name: "URWDINArabic-Regular" , size: 15)
                
                if dict["required"].intValue == 1{
                    optionLbl.halfTextColorChange(fullText: dict["name"].stringValue+" *", changeText: "*", changeColor: .systemRed)
                }else{
                    if  dict["option_id"].stringValue == "17"  || dict["option_id"].stringValue == "25"  || dict["option_id"].stringValue == "20" {
                        optionLbl.text = ""
                    } else {
                        optionLbl.text = dict["name"].stringValue
                    }
                }
                self.optionView.addSubview(optionLbl)
                if  ( dict["option_id"].stringValue == "17" ) || dict["option_id"].stringValue == "20"  ||  dict["option_id"].stringValue == "25"   {
                } else {
                    Y += 30
                }
           
                if dict["type"].stringValue == "radio"  {
                   // -------------------start------------------
                    let scrollingView = HorizontalScrollView(frame: .zero)
                    

                   let subOptionView = UIView(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 30))
                    subOptionView.isUserInteractionEnabled = true
                    //self.optionView.addSubview(subOptionView)
                    subOptionView.tag = i
                 
                    
                    // do this if the api to proccess is not chnge color
                    
                //    self.radioId[i] = ""
                    
                 print("🫡 2 handle view  --- radioId \(self.radioId)")
             
                    let productOptionArray : JSON = JSON(dict["product_option_value"].arrayObject!)
                    
                    if  ( dict["option_id"].stringValue == "17"  ||  dict["option_id"].stringValue == "25" ) {
                        self.superViewTag = i
                        self.MainproductOptionArray = JSON(dict["product_option_value"].arrayObject!)
                        self.productCatalogCollection.reloadData()
                    }
                        let buttonArray:NSMutableArray = []
                        var internalY:CGFloat = 0
                    
                        for j in 0..<productOptionArray.count {
                            let btn = RadioButton()
                            btn.setTitle(productOptionArray[j]["name"].stringValue, for: .normal)
                   
                            print(" 🫡3 response back with \(productOptionArray[j]["option_value_id"].stringValue ) ")
                            if  self.radioId[i] == productOptionArray[j]["option_value_id"].stringValue ||   self.radioId[i] == productOptionArray[j]["option_value_id"].stringValue  {
                                btn.setTitleColor( UIColor(named: "MainColor") , for: .normal)
                            } else {
                                btn.setTitleColor( UIColor.black , for: .normal)
                            }
                            
                            
                            // --
                            
                            
                            
//                            btn.setTitleColor( UIColor(named: "MainColor") , for: .selected)
//                            btn.setTitleColor( UIColor.black , for: .normal)
//                            
//                            if  productOptionArray[j]["product_option_value_id"].stringValue == self.selectetedOPTIONID {
//                                btn.setTitleColor( UIColor(named: "MainColor") , for: .normal)
//                            } else {
//                                btn.setTitleColor( UIColor.black , for: .normal)
//                            }
//                            
                         //   btn.setTitleColor( UIColor.black , for: .normal)
  
                            btn.titleLabel?.font = UIFont.init(name:  "URWDINArabic-Regular" , size: 12.0)
                         //   btn.setTitleColor( UIColor(named: "MainColor"), for: .selected)
                         
                            btn.layer.cornerRadius = 5
                            btn.layer.borderWidth = 1
                            btn.layer.borderColor = UIColor.lightGray.cgColor
                            
                            btn.contentEdgeInsets = UIEdgeInsets(top: 6, left: 6, bottom: 6, right: 6 )
                            
                           
                            
                          
                            
                            if let languageCode =  sharedPrefrence.object(forKey: "language") as? String  {
                                if languageCode == "ar"{
                                    btn.contentHorizontalAlignment = .right
                                }else{
                                    btn.contentHorizontalAlignment = .left
                                }
                            }
                            
                            
                            btn.addTarget(self, action: #selector(self.onRadioButtonValueChangedAccount), for: .touchUpInside)
                            btn.tag = j
                            subOptionView.addSubview(btn)
                            // internalY += 40
                            buttonArray.add(btn)
                        }
                        
                       
//                    if  ( dict["name"].stringValue == "اللون" || dict["name"].stringValue == "color" )  {
//                    } else {
//                        
                        scrollingView.translatesAutoresizingMaskIntoConstraints = false
                        scrollingView.addArrangedViews(buttonArray as! [UIButton])
                        scrollingView.isUserInteractionEnabled = true
                        scrollingView.interItemSpacing = 10
                        scrollingView.showsHorizontalScrollIndicator = false
                        scrollingView.tag = i
                        optionView.addSubview(scrollingView)
                        scrollingView.leadingAnchor.constraint(equalTo: optionView.leadingAnchor , constant:  10 ).isActive = true
                        scrollingView.trailingAnchor.constraint(equalTo: optionView.trailingAnchor , constant: -10 ).isActive = true
                        scrollingView.topAnchor.constraint(equalTo: optionLbl.topAnchor, constant: 45 ).isActive = true
                        scrollingView.bottomAnchor.constraint(equalTo: optionView.bottomAnchor , constant: 10 ).isActive = true
                    
                    
                    if  ( dict["option_id"].stringValue == "17" ||  dict["option_id"].stringValue == "25" )  {
                        scrollingView.isHidden = true
                    } else {
                        internalY += 80
                    }
                        
               //     }
                        
                        var paymentInformationContainerFrame = subOptionView.frame
                        paymentInformationContainerFrame.size.height = internalY
                        subOptionView.frame = paymentInformationContainerFrame
                        let radioButton:RadioButton = RadioButton()
                        radioButton.groupButtons = buttonArray as! [RadioButton]
                        
                        Y += internalY
                        // ------------------end of selected radio -------------------
                   
                    
                    
                } else if dict["type"].stringValue == "checkbox" {
                    let subOptionView = UIView(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 30))
                    subOptionView.isUserInteractionEnabled = true
                    subOptionView.tag = 8000 + i;
                    self.optionView.addSubview(subOptionView)
                    let productOptionArray : JSON = JSON(dict["product_option_value"].arrayObject!)
                    var internalY:CGFloat = 0
                    for j in 0..<productOptionArray.count {
                        let checkBox = UISwitch(frame: CGRect(x:10, y:internalY, width:40, height:40))
                        checkBox.isOn = false
                        checkBox.tag = j
                        subOptionView.addSubview(checkBox)
                        let name = UILabel(frame: CGRect(x: checkBox.frame.size.width+25, y: internalY, width: self.optionView.frame.size.width - 60, height: 30))
                        name.textColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black)
                        if let lang = UserDefaults.standard.object(forKey: "language") as? String {
                            if lang == "ar" {
                                name.textAlignment = .right
                            }else{
                                name.textAlignment = .left
                            }
                        } else {
                            name.textAlignment = .natural
                        }
                        name.font = UIFont.init(name: REGULARFONT, size: 13.0)
                        
                        if productOptionArray[j]["price"].stringValue != "" && productOptionArray[j]["price"].stringValue != "false"{
                            name.text = productOptionArray[j]["name"].stringValue+" ("+productOptionArray[j]["price_prefix"].stringValue+productOptionArray[j]["price"].stringValue+")"
                        }else{
                            name.text = productOptionArray[j]["name"].stringValue
                        }
                        subOptionView.addSubview(name)
                        internalY += 50
                    }
                    var paymentInformationContainerFrame = subOptionView.frame
                    paymentInformationContainerFrame.size.height = internalY
                    subOptionView.frame = paymentInformationContainerFrame
                    Y += internalY;
                    
                } else if dict["type"].stringValue == "text" {
                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
                    textField.placeholder = "entertext".localized
                 textField.borderStyle = UITextField.BorderStyle.roundedRect
                    textField.keyboardType = UIKeyboardType.default
                    textField.tag = 9000
                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
                    textField.tintColor = Colors.ACCENT_COLOR
                    textField.applyAlingment()
                    self.optionView.addSubview(textField)
                    Y += 60
                    
                } else if dict["type"].stringValue == "date" {
                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
                    textField.placeholder = "selectdate".localized
                    textField.tag = 1000;
                    textField.borderStyle = UITextField.BorderStyle.roundedRect
                    textField.addTarget(self, action: #selector(self.selectDatePicker), for: UIControl.Event.editingDidBegin)
                    textField.keyboardType = UIKeyboardType.default
                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
                    textField.tintColor = Colors.ACCENT_COLOR
                    textField.applyAlingment()
                    self.optionView.addSubview(textField)
                    Y += 60
                    
                } else if dict["type"].stringValue == "time" {
                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
                    textField.placeholder = "selecttime".localized
                    textField.tag = 2000;
                    textField.borderStyle = UITextField.BorderStyle.roundedRect
                    textField.addTarget(self, action: #selector(self.selectDatePicker), for: UIControl.Event.editingDidBegin)
                    textField.keyboardType = UIKeyboardType.default
                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
                    textField.tintColor = Colors.ACCENT_COLOR
                    textField.applyAlingment()
                    self.optionView.addSubview(textField)
                    Y += 60
                    
                } else if dict["type"].stringValue == "datetime" {
                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
                    textField.placeholder = "selectdateandtime".localized
                    textField.tag = 3000;
                    textField.borderStyle = UITextField.BorderStyle.roundedRect
                    textField.addTarget(self, action: #selector(self.selectDatePicker), for: UIControl.Event.editingDidBegin)
                    textField.keyboardType = UIKeyboardType.default
                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
                    textField.tintColor = Colors.ACCENT_COLOR
                    textField.applyAlingment()
                    self.optionView.addSubview(textField)
                    Y += 60
                    
                } else if dict["type"].stringValue == "textarea" {
                    let textView = UITextView(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 80))
                    textView.keyboardType = UIKeyboardType.default
                    textView.tag = 10000
                    textView.font = UIFont.init(name: REGULARFONT, size: 13.0)
                    textView.layer.borderColor = UIColor.darkGray.cgColor
                    textView.layer.borderWidth = 0.5
                    textView.applyAlingment()
                    self.optionView.addSubview(textView)
                    Y += 90
                    
                } else if dict["type"].stringValue == "select" {
                    self.selectArr[i] = JSON(dict["product_option_value"].arrayObject ?? [])
                    self.selectID[i] = ""
                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height:  dict["option_id"].stringValue == "20" ? 0 : 50))
                    textField.placeholder = "pleaseselect".localized
                    textField.tag = 7000 + i
                    self.SelectSellerTag =  7000 + i
                    textField.borderStyle = UITextField.BorderStyle.roundedRect
                    if dict["option_id"].stringValue != "20" {
                        textField.addTarget(self, action: #selector(self.selectOptionPicker), for: UIControl.Event.editingDidBegin)
                    }
                    textField.keyboardType = UIKeyboardType.default
                    textField.tintColor = Colors.ACCENT_COLOR
                    textField.applyAlingment()
                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
                   self.optionView.addSubview(textField)

// 🎁 additional method if i got more than one seller 🎁
                    if dict["option_id"].stringValue == "20" {
                        let offers = JSON(dict["product_option_value"].arrayObject ?? [])
                        self.defultSellerSelection(textField: textField)  // select the first one by defult
                        if offers.count > 1 {
                            print("🎁🎁🎁🎁 more than one seller ....  ")
                            self.offersViewHeight.constant = 65
                            self.offersViewLabel.text =   "\(offers.count - 1 )"  + "more offers available from other sellers".localized
                            self.offersViewLabel.isHidden = false
                            self.addedOffersView.isHidden = false
                            
                            self.passOffers = offers
                        } else {
                            self.offersButtonOutlet.isUserInteractionEnabled = false
                        }
                        
                        Y += 0
                    } else {
                        
                        Y += 60
                    }
                    
                  
                   
                    
                } else if dict["type"].stringValue == "file" {
                    self.fileCodeValue = ""
                    let textField = UITextField(frame: CGRect(x: 5, y: Y, width: self.optionView.frame.size.width - 10, height: 50))
                    textField.placeholder = "pleaseselectfile".localized
                    textField.tag = 15000;
                    textField.borderStyle = UITextField.BorderStyle.roundedRect
                    textField.addTarget(self, action: #selector(self.selectFile), for: UIControl.Event.editingDidBegin)
                    textField.keyboardType = UIKeyboardType.default
                    textField.tintColor = Colors.ACCENT_COLOR
                    textField.font = UIFont.init(name: REGULARFONT, size: 13.0)
                    textField.applyAlingment()
                    self.optionView.addSubview(textField)
                    Y += 60
                    
                }
                self.optionViewHeightConstarints.constant = Y
            }
        }
    }
    
    fileprivate func setUpTimeSlot(
        stime: String,
        ltime: String,
        dstatus: Bool,
        Y: CGFloat,
        tag: Int,
        day: String,
        _ buttonArray: inout NSMutableArray)
    -> UIView
    {
        let view = UIView(
            frame: CGRect(
                x: 10,
                y: Y,
                width: self.timeSlotView.frame.width - 10,
                height: 30))
        if dstatus {
            let btn = RadioButton(
                frame: CGRect(
                    x: 5,
                    y: 5,
                    width: timeSlotView.frame.size.width - 10,
                    height: 30))
            btn.setTitle("\(day) : \(stime) - \(ltime)", for: .normal)
            btn.setTitleColor(UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black), for: .normal)
            btn.titleLabel?.font = UIFont.init(name: REGULARFONT, size: 16.0)
            btn.setImage(UIImage(named: "unchecked.png"), for: .normal)
            btn.setImage(UIImage(named: "checked.png"), for: .selected)
            if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
                if languageCode == "ar"{
                    btn.contentHorizontalAlignment = .right
                }else{
                    btn.contentHorizontalAlignment = .left
                }
            }
            btn.titleEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 0)
            btn.addTarget(self, action: #selector(self.deliverySlotSelect),
                          for: .touchUpInside)
            btn.tag = tag;
            view.addSubview(btn)
            buttonArray.add(btn)
        } else {
            let name = UILabel(
                frame: CGRect(
                    x: dstatus ? 30+45 : 5,
                    y: 5,
                    width: timeSlotView.frame.size.width - 60,
                    height: 30))
            name.textColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black)
            if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
                if languageCode == "ar"{
                    name.textAlignment = .right
                }else{
                    name.textAlignment = .left
                }
            }
            name.font = UIFont.init(name: REGULARFONT, size: 16.0)
            name.text = "\(day) : " + "Closed For the day".localized
            view.addSubview(name)
        }
        return view
    }
    
    @objc func deliverySlotSelect(_ sender: RadioButton) {
        deliveryID = sender.tag - 2525
    }
    
    
    @objc func onRadioButtonValueChangedAccount(_ sender: RadioButton) {
    
        
     print("🙏🏻 hello there i choose some option in radio button 🙏🏻")
        
        
        if ((sender.selected) != nil){
            let dict = JSON(self.catalogProductViewModel.getOption[(sender.superview?.tag)!])
            if dict["type"].stringValue == "radio"{
                let productOptionArray : JSON = JSON(dict["product_option_value"].arrayObject!)
                radioId[(sender.superview?.tag)!] = productOptionArray[sender.tag]["option_value_id"].stringValue
                
                print("product_option_value array  == \(productOptionArray) ")
                print( "i select  \(productOptionArray[sender.tag]["option_value_id"].stringValue)")
                print( "i select link:   \(productOptionArray[sender.tag]["link"].stringValue)")
                
                print("🫡1 selection --- radioId \(self.radioId)")
                
                
                if productOptionArray[sender.tag]["link"].stringValue != "" {
                  
                   
                  
                    // remove all
                    
                    self.optionDictionary.removeAll()
                    self.whichApiToProcess = "changeColor"
                    self.productId = (productOptionArray[sender.tag]["link"].stringValue)
                    for view in self.optionView.subviews {
                        view.removeFromSuperview()
                    }
                    
                    
                    
                    // --- then call again
                    
                    
                    self.callingHttppApi()
                    
                  //  sender.setTitleColor(UIColor(named: "MainColor"), for: .normal)
                  //  self.view.setNeedsLayout()
                }
             
               
               
            }
        }
    }
    
    
    @objc func onRButtonValueChanged( _ superViewtag : Int , _ viewtag : Int) {
        print("j")
        
    }
    
    
    
    private func defultSellerSelection (textField: UITextField) {
        currentOptionTag = textField.tag - 7000
        let dict = selectArr[currentOptionTag]
        if (dict?.count)! > 0{
            selectID[currentOptionTag] = dict![0]["product_option_value_id"].stringValue
        }
    }
    
    
    @objc func selectOptionPicker(textField: UITextField){
        currentOptionTag = textField.tag - 7000
        let selectPicker = UIPickerView()
        selectPicker.tag = 8000 + currentOptionTag
        textField.inputView = selectPicker
        
        selectPicker.delegate = self
        let dict = selectArr[currentOptionTag]
        
        if (dict?.count)! > 0 {
            if dict![0]["price"].stringValue != "" && dict![0]["price"].stringValue != "false"{
                let str : String = dict![0]["name"].stringValue + "(" + dict![0]["price_prefix"].stringValue + dict![0]["price"].stringValue + ")"
                textField.text = str
            }else{
                let str : String = dict![0]["name"].stringValue
                textField.text = str
            }
            selectID[currentOptionTag] = dict![0]["product_option_value_id"].stringValue
        }
        print( "🎁🎁🎁🎁 select action 🎁🎁🎁🎁")
        print(dict?[0]["product_option_value_id"].stringValue)
    }
    
    func openProduct(productId:String,productName:String){
        let sb = UIStoryboard(name: "Main", bundle: nil)
        let initViewController: CatalogProduct? = (sb.instantiateViewController(withIdentifier: "catalogproduct") as? CatalogProduct)
        initViewController?.productId = productId;
        initViewController?.productName = productName
        initViewController?.modalTransitionStyle = .flipHorizontal
        self.navigationController?.pushViewController(initViewController!, animated: false )
        
        
    }
    
    @objc
    func selectFile(textField: UITextField) {
        view.endEditing(true)
        let importMenu = UIDocumentPickerViewController(
            documentTypes: [String(kUTTypePNG),
                            String(kUTTypeImage),
                            String(kUTTypePDF),
                            String(kUTTypeData)],
            in: .import)
        importMenu.delegate = self
        importMenu.modalPresentationStyle = .popover
        importMenu.popoverPresentationController?.sourceView = self.view
        self.present(importMenu, animated: true, completion: nil)
    }
    
    func uplaodImages(data:Data,fileName:String,mimetype:String) {
        DispatchQueue.main.async {
            let UploadUrl:String = BASE_DOMAIN+"tool/upload"
            Alamofire.upload(
                multipartFormData: { multipartFormData in
                    multipartFormData.append(data, withName: "file", fileName: fileName, mimeType: mimetype)
                },
                to: UploadUrl,
                method:HTTPMethod.post,
                encodingCompletion: { encodingResult in
                    switch encodingResult {
                    case .success(let upload, _, _):
                        upload
                            .validate()
                            .responseJSON { response in
                                switch response.result {
                                case .success(let value):
                                    
                                    let dict = JSON(value as! NSDictionary)
                                    self.fileCodeValue = dict["code"].stringValue
                                    if let field = self.optionView.viewWithTag(15000) as? UITextField{
                                        field.text = fileName
                                    }
                                case .failure(let responseError):
                                    
                                    print("responseError: \(responseError)")
                                }
                            }
                    case .failure(let encodingError):
                        print("encodingError: \(encodingError)")
                    }
                })
        }
        
        
    }
    
    
    @objc func selectDatePicker(textField: UITextField) {
        let dateFormatter = DateFormatter()
        if (textField.viewWithTag(1000) != nil) {
            let datePickerView:UIDatePicker = UIDatePicker()
            datePickerView.tag = 4000;
            datePickerView.datePickerMode = UIDatePicker.Mode.date
            if #available(iOS 13.4, *) {
                datePickerView.preferredDatePickerStyle = .wheels
            }
            textField.inputView = datePickerView
            dateFormatter.dateFormat = "dd-MM-yyyy"
            textField.text = dateFormatter.string(from: datePickerView.date)
            datePickerView.addTarget(self, action: #selector(CatalogProduct.datePickerFromValueChanged), for: UIControl.Event.valueChanged)
        } else if (textField.viewWithTag(2000) != nil) {
            let datePickerView:UIDatePicker = UIDatePicker()
            datePickerView.tag = 5000;
            datePickerView.datePickerMode = UIDatePicker.Mode.time
            if #available(iOS 13.4, *) {
                datePickerView.preferredDatePickerStyle = .wheels
            }
            textField.inputView = datePickerView
            dateFormatter.dateFormat = "HH:mm"
            textField.text = dateFormatter.string(from: datePickerView.date)
            datePickerView.addTarget(self, action: #selector(CatalogProduct.datePickerFromValueChanged), for: UIControl.Event.valueChanged)
        } else if (textField.viewWithTag(3000) != nil) {
            let datePickerView:UIDatePicker = UIDatePicker()
            datePickerView.tag = 6000;
            datePickerView.datePickerMode = UIDatePicker.Mode.dateAndTime
            if #available(iOS 13.4, *) {
                datePickerView.preferredDatePickerStyle = .wheels
            }
            dateFormatter.dateFormat = "dd-MM-yyyy HH:mm"
            textField.text = dateFormatter.string(from: datePickerView.date)
            textField.inputView = datePickerView
            datePickerView.addTarget(self, action: #selector(CatalogProduct.datePickerFromValueChanged), for: UIControl.Event.valueChanged)
        } else if (textField.viewWithTag(7000) != nil) {
            let selectPicker = UIPickerView()
            selectPicker.tag = 8000;
            textField.inputView = selectPicker
            selectPicker.delegate = self
        }
    }
    
    
    @objc func datePickerFromValueChanged(sender:UIDatePicker) {
        let dateFormatter = DateFormatter()
        
        if sender.tag == 4000{
            dateFormatter.dateFormat = "dd-MM-yyyy"
            let textField = self.optionView.viewWithTag(1000) as! UITextField
            textField.text = dateFormatter.string(from: sender.date)
        }else if sender.tag == 5000{
            dateFormatter.dateFormat = "HH:mm"
            let textField = self.optionView.viewWithTag(2000) as! UITextField
            textField.text = dateFormatter.string(from: sender.date)
        }else if sender.tag == 6000{
            dateFormatter.dateFormat = "dd-MM-yyyy HH:mm"
            let textField = self.optionView.viewWithTag(3000) as! UITextField
            textField.text = dateFormatter.string(from: sender.date)
        }
        
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "gotodescription") {
            let viewController:Description = segue.destination as UIViewController as! Description
            viewController.descriptionData = catalogProductViewModel.getdescriptionData
        } else if (segue.identifier! == "reviewsData") {
            let viewController:ProductReviews = segue.destination as UIViewController as! ProductReviews
            viewController.productId = self.productId
            viewController.productName = self.productName
        } else if (segue.identifier! == "writeReview") {
            let viewController:WriteReview = segue.destination as UIViewController as! WriteReview
            viewController.productID = self.productId
            viewController.productNameValue = self.productName
            
        } else if (segue.identifier! == "specifiaction") {
            let viewController:CatalogSpecification = segue.destination as UIViewController as! CatalogSpecification
            viewController.catalogProductViewModel = self.catalogProductViewModel
        }
    }
    

    func zoomAction() {
        
        let homeDimView = UIView(frame: CGRect(x: 0, y: 0, width: SCREEN_WIDTH, height: SCREEN_HEIGHT))
        homeDimView.backgroundColor = Colors.BACKGROUND_CELL
        
        // Access the current window
        guard let currentWindow = UIApplication.shared.keyWindow else { return }
        homeDimView.tag = 888
        homeDimView.frame = currentWindow.bounds
        
        // Add cancel (close) button
        let cancel = UIImageView()
        cancel.image = UIImage(named: "ic_close")
        cancel.backgroundColor = UIColor(userInterfaceStyleDarkColor: .clear, defaultColor: Colors.ACCENT_COLOR)
        cancel.isUserInteractionEnabled = true
        homeDimView.addSubview(cancel)
        
        // Set cancel button position respecting safe area
        cancel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            cancel.trailingAnchor.constraint(equalTo: homeDimView.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            cancel.topAnchor.constraint(equalTo: homeDimView.safeAreaLayoutGuide.topAnchor, constant: 10),
            cancel.widthAnchor.constraint(equalToConstant: 30),
            cancel.heightAnchor.constraint(equalToConstant: 30)
        ])
        
        // Add tap gesture recognizer to close the zoomed view
        let cancelTap = UITapGestureRecognizer(target: self, action: #selector(closeZoomTap))
        cancel.addGestureRecognizer(cancelTap)
        var X:CGFloat = 0
        
        parentZoomingScrollView = UIScrollView(frame: CGRect(x: CGFloat(0), y: CGFloat(70), width: CGFloat(SCREEN_WIDTH), height: CGFloat(SCREEN_HEIGHT - 120)))
        parentZoomingScrollView.isUserInteractionEnabled = true
        parentZoomingScrollView.tag = 888888
        parentZoomingScrollView.delegate = self
        homeDimView.addSubview(parentZoomingScrollView)
        
        
        for i in 0..<imageArrayUrl.count {
            childZoomingScrollView = UIScrollView(frame: CGRect(x: CGFloat(X), y: CGFloat(0), width: CGFloat(SCREEN_WIDTH), height: CGFloat(SCREEN_HEIGHT - 120)))
            childZoomingScrollView.isUserInteractionEnabled = true
            childZoomingScrollView.tag = 90000 + i
            childZoomingScrollView.delegate = self
            parentZoomingScrollView.addSubview(childZoomingScrollView)
            imageZoom = UIImageView(frame: CGRect(x: CGFloat(0), y: CGFloat(0), width: CGFloat(SCREEN_WIDTH), height: CGFloat(SCREEN_HEIGHT - 120)))
            imageZoom.image = UIImage(named: "ic_placeholder")
            imageZoom.contentMode = .scaleAspectFit
            imageZoom.loadImageFrom(url:imageArrayUrl[i] as! String , dominantColor: "ffffff")
            
            imageZoom.isUserInteractionEnabled = true
            imageZoom.tag = 10
            childZoomingScrollView.addSubview(imageZoom)
            childZoomingScrollView.maximumZoomScale = 5.0
            childZoomingScrollView.clipsToBounds = true
            childZoomingScrollView.contentSize = CGSize(width: CGFloat(SCREEN_WIDTH), height: CGFloat(SCREEN_HEIGHT - 120))
            let doubleTap = UITapGestureRecognizer(target: self, action: #selector(self.handleDoubleTap))
            doubleTap.numberOfTapsRequired = 2
            imageZoom.addGestureRecognizer(doubleTap)
            X += SCREEN_WIDTH
        }
        
        parentZoomingScrollView.contentSize = CGSize(width: CGFloat(X), height: CGFloat(SCREEN_WIDTH))
        parentZoomingScrollView.isPagingEnabled = true
        let Y: CGFloat = 70 + SCREEN_HEIGHT - 120 + 5
        pager = UIPageControl(frame: CGRect(x: CGFloat(0), y: CGFloat(Y), width: CGFloat(SCREEN_WIDTH), height: CGFloat(50)))
        //SET a property of UIPageControl
        pager.backgroundColor = UIColor.clear
        pager.numberOfPages = imageArrayUrl.count
        //as we added 3 diff views
        pager.currentPage = 0
        pager.isHighlighted = true
        pager.pageIndicatorTintColor = Colors.SELECTION_COLOR
        pager.currentPageIndicatorTintColor = Colors.ACCENT_COLOR
        homeDimView.addSubview(pager)
        homeDimView.addSubview(cancel)
        currentWindow.addSubview(homeDimView)
        
        let newPosition = SCREEN_WIDTH * CGFloat(self.pageControl.currentPage)
        let toVisible = CGRect(x: CGFloat(newPosition), y: CGFloat(70), width: CGFloat(SCREEN_WIDTH), height: CGFloat(SCREEN_HEIGHT - 120))
        self.parentZoomingScrollView.scrollRectToVisible(toVisible, animated: true)
    }
    
    @objc
    func handleDoubleTap(_ gestureRecognizer: UIGestureRecognizer) {
        let scroll = parentZoomingScrollView.viewWithTag(888888) as! UIScrollView
        let childScroll = scroll.viewWithTag(90000 + currentTag) as! UIScrollView
        let newScale: CGFloat = scroll.zoomScale * 1.5
        let zoomRect = self.zoomRect(forScale: newScale, withCenter: gestureRecognizer.location(in: gestureRecognizer.view))
        childScroll.zoom(to: zoomRect, animated: true)
    }
    
    func zoomRect(forScale scale: CGFloat, withCenter center: CGPoint) -> CGRect {
        var zoomRect = CGRect(x: 0, y: 0, width: 0, height: 0)
        let scroll = parentZoomingScrollView.viewWithTag(888888) as! UIScrollView
        let childScroll = scroll.viewWithTag(90000 + currentTag) as! UIScrollView
        zoomRect.size.height = childScroll.frame.size.height / scale
        zoomRect.size.width = childScroll.frame.size.width / scale
        zoomRect.origin.x = center.x - (zoomRect.size.width / 2.0)
        zoomRect.origin.y = center.y - (zoomRect.size.height / 2.0)
        return zoomRect
    }
    
    @objc
    func closeZoomTap(_ gestureRecognizer: UIGestureRecognizer) {
        let currentWindow = UIApplication.shared.keyWindow!
        currentWindow.viewWithTag(888)!.removeFromSuperview()
    }
    
}

//MARK: TableView
extension CatalogProduct: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if catalogProductViewModel != nil {
            return catalogProductViewModel.catalogProductModel.shippmentEstimate.count
        } else { return 0 }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if let cell = tableviewShippingMethod.dequeueReusableCell(withIdentifier: "ProductShippingMethodTVCell", for: indexPath) as? 
            ProductShippingMethodTVCell {
            
            let shipping = self.catalogProductViewModel.catalogProductModel.shippmentEstimate[indexPath.row]
            
            let content = shipping.title.replacingOccurrences(of: "</br>", with: "\n").replacingOccurrences(of: "( 0.00kg )", with: "")
            
            if content == "" {
                cell.labelshippingEstimate.text = "sorryOfferCannotBeDelivered".localized
            } else {
                cell.labelshippingEstimate.text = content
            }
            
//            cell.imageViewMethod.loadImageFrom(url: shipping.icon)
            cell.imageViewMethod.sd_setImage(with: URL(string: shipping.icon)) {
                (image, error, cacheType, url) in
                if error != nil{
                    cell.imageViewMethod.image = UIImage(named: "ic_placeholder")
                }else{
                    cell.imageViewMethod.image = image
                }
            }
            
            return cell
        }
        return UITableViewCell()
    }
    
    
}

//MARK:- QLPreview Controller Method
extension CatalogProduct: QLPreviewControllerDataSource {
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return 1
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        return self.previewItem as QLPreviewItem
    }
}

//MARK:- ScrollView Methods
extension CatalogProduct: UIScrollViewDelegate {
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        for cell: UICollectionViewCell in self.collectionView.visibleCells {
            if let indexPathValue = self.collectionView.indexPath(for: cell){
                self.pageControl.currentPage = indexPathValue.row
            }
        }
        
    }
    
    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        if scrollView.viewWithTag(90000 + currentTag) as? UIScrollView != nil{
            let scroll = scrollView.viewWithTag(90000 + currentTag) as! UIScrollView
            let image = scroll.viewWithTag(10) as! UIImageView
            return image
        }else{
            return nil
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView.tag == 888888{
            let pageWidth: CGFloat = self.parentZoomingScrollView.frame.size.width
            let page = floor((self.parentZoomingScrollView.contentOffset.x - pageWidth / 2) / pageWidth) + 1
            self.currentTag = NSInteger(page)
            self.pager.currentPage = Int(page)
        }
        let actualHeight = scrollView.contentOffset.y+scrollView.frame.size.height;
     
    }
    
}
//MARK:- CollectionView Methods
extension CatalogProduct: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "productColorsCell", for: indexPath) as? productColorsCell else { return }
        cell.action = {
            
        }
    }
    
    
    
    func collectionView(_ view: UICollectionView, numberOfItemsInSection section: Int) -> Int {

        if view == productCatalogCollection {
            if self.MainproductOptionArray?.count ?? 0 > 0 {
                self.colorCollectionHeight.constant = 110
                self.view.setNeedsLayout()
               
            }
            return self.MainproductOptionArray?.count ?? 0
        } else {
            return imageArrayUrl.count
        }
        
    }
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        if collectionView == productCatalogCollection {
            print(self.MainproductOptionArray?.count ?? 0)
            return 1
            
        } else {
            return 1
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        if collectionView == productCatalogCollection {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "productColorsCell", for: indexPath) as! productColorsCell
            cell.backView.layer.addBasicShadow(cornerRadius: 10 )
            let item = self.MainproductOptionArray?[indexPath.item]
            cell.title.text = item?["name"].stringValue
            if let imageurl = item?["image"].stringValue {
                cell.productImage.loadImageFrom(url: imageurl )
            }
            

            if self.selectedButtonIndexPath == item?["option_value_id"].stringValue {
                cell.isSelectedd = true
                print(indexPath.item)
                cell.backView.layer.borderWidth = 1.5
                cell.backView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
               
            } else {
                cell.isSelectedd = false
                cell.backView.layer.borderWidth = 0
            }
            
            cell.action = {
                self.selectedButtonIndexPath =  item?["option_value_id"].stringValue
                self.radioId[(self.superViewTag)] = item?["product_option_value_id"].stringValue
                print("======= cell radio id =====")
                print(self.radioId )
                
                guard let itemId = item?["link"].stringValue else { return}
                self.colorAction(itemId: itemId)
                self.productCatalogCollection.reloadData()
            }
           
            return cell
            
            
        } else {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "catalogimage", for: indexPath) as! CatalogProductImage
            
            if self.dominantColor.count > 0{
                cell.imageView.loadImageFrom(url:imageArrayUrl.object(at: indexPath.row) as! String , dominantColor: dominantColor.object(at: indexPath.row) as! String)
            }else{
                cell.imageView.loadImageFrom(url:imageArrayUrl.object(at: indexPath.row) as! String , dominantColor: "ffffff")
            }
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(openImage))
            cell.imageView.addGestureRecognizer(tapGesture)
            
            return cell
        }
        
        
        
        
        
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        if collectionView == productCatalogCollection {
            
            
            return CGSize(width : collectionView.frame.width / 5  ,  height: 95 )
        } else {
            return CGSize(width:cellWidth , height: collectionView.frame.height )
        }
        
    }
}

//MARK:- PickerView Methods
extension CatalogProduct: UIPickerViewDataSource, UIPickerViewDelegate {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if(pickerView.tag == 8000 + currentOptionTag){
            let dict = selectArr[currentOptionTag]
            return (dict?.count)!
        }else{
            return 0
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 8000 + currentOptionTag{
            let dict = selectArr[currentOptionTag]
            
            if dict![row]["price"].stringValue != "" && dict![row]["price"].stringValue != "false"{
                let str : String = dict![row]["name"].stringValue + "(" + dict![row]["price_prefix"].stringValue + dict![row]["price"].stringValue + ")"
                return str
            }else{
                let str : String = dict![row]["name"].stringValue
                return str
            }
        }else{
            return ""
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
        if(pickerView.tag == 8000+currentOptionTag){
            let textField4 = self.optionView.viewWithTag(7000 + currentOptionTag) as! UITextField
            let dict = selectArr[currentOptionTag]
            if dict![row]["price"].stringValue != "" && dict![row]["price"].stringValue != "false"{
                textField4.text = dict![row]["name"].stringValue + "(" + dict![row]["price"].stringValue + ")"
            }else{
                textField4.text = dict![row]["name"].stringValue
            }
            selectID[currentOptionTag] = dict![row]["product_option_value_id"].stringValue
        }
    }
}




//MARK:- UIDocumentPicker Methods
extension CatalogProduct: UIDocumentPickerDelegate {
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        
        guard let url = urls.first else { return }
        print("The Url is : ", url)
        let type:String = NetworkManager.sharedInstance.getMimeType(type:url.pathExtension.lowercased())
        
        if let d = NSData(contentsOf: url) as Data?{
            weatherData = d
            self.uplaodImages(data:weatherData!,fileName:url.absoluteString,mimetype:type)
        }
        
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        dismiss(animated: true, completion: nil)
    }
}

