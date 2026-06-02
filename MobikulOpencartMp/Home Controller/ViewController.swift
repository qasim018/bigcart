//
//  ViewController.swift
//  OpenCartMpV3
//
//  Created by kunal on 11/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//

import UIKit
import FirebaseAnalytics
import Lottie
#if HYPERLOCAL
import CoreLocation

#endif

class ViewController: UIViewController  {
    
    //MARK:- Properties
    var homeViewModel:HomeViewModel!
    var categoryId:String = ""
    var categoryName:String = ""
    var categoryType:String = ""
    var productName:String = ""
    var imageUrl:String = ""
    var productId:String = ""
    var launchView:UIViewController!
    var addressBookViewModel:AddressBookViewModel!
   
    
    
    
    lazy var refreshControl: UIRefreshControl = {
        
        var lottieView: LottieAnimationView = LottieAnimationView()
        lottieView = .init(name: "uaRUu5r4gI")
        lottieView.loopMode = .loop
        lottieView.play()
        
        
        let refreshControl = UIRefreshControl()
        refreshControl.tintColor = Colors.ACCENT_COLOR
      
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: .valueChanged)
        refreshControl.tintColor = .clear
        
        //lottieView.autoCenterInSuperview()

        lottieView.frame.origin.x = refreshControl.center.x
        lottieView.frame.origin.y = 0
        lottieView.frame.size = CGSizeMake(70, 70)
        refreshControl.addSubview(lottieView)

    
        
        
        return refreshControl
    }()
    var responseObject : AnyObject!
    var subCategory:NSArray = []
    var homeData : JSON!
    var dataBaseObject:AllDataCollection!
    var isHomeRefreshed:Bool = false
    var subImage:String = ""
    var whichApiToProcess: String = ""
    


    //MARK:- Outlets
    @IBOutlet var RefreshView: UIVisualEffectView!
    @IBOutlet var refreshingLabel: UILabel!
    @IBOutlet weak var searchContainerView: UIView!
    @IBOutlet weak var homeTableView: UITableView!
    @IBOutlet weak var hyperlocalView: UIView!
    @IBOutlet weak var address: UILabel!
    @IBOutlet weak var textfieldSearchByproduct: UITextField!
    @IBOutlet weak var changeBtn: UIButton!
    @IBOutlet weak var gpsImg: UIImageView!
    @IBOutlet weak var hyperlocalHeight: NSLayoutConstraint!

    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
      
       
        self.navigationController?.isNavigationBarHidden = true
        self.searchContainerView.layer.cornerRadius = 8
        self.searchContainerView.layer.borderWidth = 0.9 
        self.searchContainerView.layer.borderColor = UIColor.lightGray.cgColor
      
        #if HYPERLOCAL
        setUpLocationView()
        homeTableView.register(WarningCell.nib, forCellReuseIdentifier: WarningCell.identifier)
        #endif
        homeViewModel  = HomeViewModel()
        dataBaseObject = AllDataCollection()
        self.homeViewModel.homeViewController = self
        setUpTableView()
        RefreshView.layer.cornerRadius = 10;
        RefreshView.layer.masksToBounds = true
        RefreshView.isHidden = true
        self.tabBarController?.tabBar.isHidden = true
        self.tabBarController?.delegate = self
        let launchScreen = UIStoryboard( name: "LaunchScreen", bundle: nil )
        textfieldSearchByproduct.placeholder = "searchByProductName".localized
        launchView = launchScreen.instantiateInitialViewController()
        if let imageView =  launchView.view.viewWithTag(999) as? UIImageView{
            if let data =  self.getCurrentLaunchImage(){
                imageView.image = data
            }
        }
        
        
        
        
        registerNotifications()
        homeTableView.refreshControl = refreshControl
        addRemainingData()
        print("view did load 😁😁😁😁😁😁😁😁")
        ThemeManager.setUpIndicator()
        ThemeManager.addTabbarItemsText(self.tabBarController)
    }
    
    
    
    
    
    func load () {
        
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        print("view will appeare 😁😁😁😁😁😁😁😁")
        
        if let value = UserDefaults.standard.string(forKey: "topAddressKey")  {
            
            if value == "" {
                self.getAddress()
            } else {
                
                self.hyperlocalHeight.constant = 40
                self.hyperlocalView.isHidden = false
                self.address.text = value
                self.view.setNeedsLayout()
            }
            
        }  else {
            self.hyperlocalHeight.constant = 0
            self.hyperlocalView.isHidden = true
            self.address.text = ""
            self.view.setNeedsLayout()
        }
        
        self.navigationController?.isNavigationBarHidden = true
    }
    
    override func viewDidAppear(_ animated: Bool) {
        
        self.navigationController?.isNavigationBarHidden = true
        self.view.isUserInteractionEnabled = true
    }
    
    fileprivate func setupTableFooterView() {
        
        guard let historyToolBarView = Bundle.main.loadNibNamed("BottomMoveToTopTableView", owner: nil, options: nil)![0] as? BottomMoveToTopTableView else { return }
        historyToolBarView.tableView = self.homeTableView
        
        // Create a container of your footer view called footerView and set it as a tableFooterView
        let footerView = UIView(frame: CGRect.init(x: 0, y: 0, width: self.homeTableView.frame.width, height: historyToolBarView.frame.height))
        homeTableView.tableFooterView = footerView
        
        // Add your footer view to the container
        footerView.addSubview(historyToolBarView)
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        #if HYPERLOCAL
        hyperlocalView.shadowBorder()
        hyperlocalView.layer.borderColor = UIColor.lightGray.cgColor
        #endif
    }
    
    @IBAction func searchAction(_ sender: UIButton) {
        self.performSegue(withIdentifier: "search", sender: self)
    }
    @IBAction func notificationPressed(_ sender: UIButton) {
        self.performSegue(withIdentifier: "notification", sender: self)
    }
    @IBAction func changeClick(_ sender: UIButton) {
        #if HYPERLOCAL
        let vc = LocationPickerViewController(nibName: "LocationPickerViewController", bundle: nil)
        vc.modalPresentationStyle = .fullScreen
        vc.currentLocation = CLLocation(latitude: homeViewModel.hyperlocalData.latitude,
                                        longitude: homeViewModel.hyperlocalData.longitude)
        self.present(vc, animated: true)
        #endif
    }
    
  
    
    
    #if HYPERLOCAL
    fileprivate func initializeHyperlocal() {
        if !homeViewModel.hyperlocalData.session_location {
            let alert = UIAlertController(
                title: "warning".localized + "!",
                message: "Please Select Location to use App".localized,
                preferredStyle: .alert)
            alert.addAction(
                UIAlertAction(
                    title: "ok".localized,
                    style: .default,
                    handler: { _ in
                        let vc = LocationPickerViewController(nibName: "LocationPickerViewController", bundle: nil)
                        vc.modalPresentationStyle = .fullScreen
                        self.present(vc, animated: true)
                    }))
            present(alert,
                    animated: true,
                    completion: nil)
        }
        self.address.text = homeViewModel.hyperlocalData.location.isEmpty ? "enterlocation".localized : homeViewModel.hyperlocalData.location
    }
    #endif
    
    fileprivate func addRemainingData() {
        self.setupTableFooterView()
        
        self.view.addSubview(launchView!.view)
        refreshingLabel.text = "refreshing".localized
        let sessionId = sharedPrefrence.object(forKey:"wk_token")
        if(sessionId == nil){
            loginRequest()
        }else{
            self.callingHttppApi()
        }
        //MARK:- Analytic Event
        Analytics.logEvent("APP_OPEN", parameters: [
            AnalyticsParameterItemID: "id-Home Page",
            AnalyticsParameterItemName: "Home Page" ,
            AnalyticsParameterContentType: "cont"
        ])
        Analytics.logEvent(AnalyticsEventScreenView,
                           parameters: [AnalyticsParameterScreenName: "ViewController",
                                        AnalyticsParameterScreenClass: "ViewController.class"])
        Analytics.logEvent(AnalyticsEventAppOpen, parameters: [:])
        Analytics.logEvent("APP_OPEN", parameters:[:])
    }
    
    fileprivate func setUpTableView() {
        homeTableView.register(BannerTableViewCell.nib, forCellReuseIdentifier: BannerTableViewCell.identifier)
        homeTableView.register(TopCategoryTableViewCell.nib, forCellReuseIdentifier: TopCategoryTableViewCell.identifier)
        homeTableView.register(ProductTableViewCell.nib, forCellReuseIdentifier: ProductTableViewCell.identifier)
        homeTableView.register(BrandTableViewCell.nib, forCellReuseIdentifier: BrandTableViewCell.identifier)
        homeTableView.register(RecentViewTableViewCell.nib, forCellReuseIdentifier: RecentViewTableViewCell.identifier)
        
        homeTableView.dataSource = homeViewModel
        homeTableView.delegate = homeViewModel
        
        
//        homeTableView.rowHeight = UITableView.automaticDimension
//        homeTableView.estimatedRowHeight = 100
        if #available(iOS 11.0, *) {
            homeTableView.beginUpdates()
            homeTableView.setContentOffset(CGPoint(x: 0, y: -homeTableView.adjustedContentInset.top), animated: true)
            homeTableView.endUpdates()

            } else {
                homeTableView.beginUpdates()
                homeTableView.setContentOffset(CGPoint(x: 0, y: -homeTableView.contentInset.top), animated: true)
                homeTableView.endUpdates()
            }
        homeTableView.separatorColor = UIColor.clear
        homeViewModel.tableView = homeTableView
    }
    
    

//
//    
//    private func setUpLocationView() {
//        self.hyperlocalHeight.constant = 50
//        self.hyperlocalView.isHidden = false
//        changeBtn.setTitle("change".localized, for: .normal)
//        changeBtn.setTitleColor(Colors.ACCENT_COLOR, for: .normal)
//        hyperlocalView.layer.borderWidth = 0.5
//        hyperlocalView.shadowBorder()
//        hyperlocalView.layer.borderColor = UIColor.lightGray.cgColor
//        hyperlocalView.layer.cornerRadius = 5
//        address.text = "enterlocation".localized
//    }
//    
    //MARK:- Register Notifications
    private func registerNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(self.pushNotificationReceivedNotificationTap), name: NSNotification.Name(rawValue: "pushNotificationforNotificationPage"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.pushNotificationReceivedProductTap), name: NSNotification.Name(rawValue: "pushNotificationforProductOnTap"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.pushNotificationReceivedCategoryTap), name: NSNotification.Name(rawValue: "pushNotificationforCategoryOnTap"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.pushNotificationReceivedCustomCategoryTap), name: NSNotification.Name(rawValue: "pushNotificationforCustomCategoryOnTap"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.refreshPageRecentView), name: NSNotification.Name(rawValue: "refreshRecentView"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.pushNotificationOtherTap), name: NSNotification.Name(rawValue: "pushNotificationforOtherOnTap"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.goToCart), name: NSNotification.Name(rawValue: "shortcutcarttap"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.goToSearch), name: NSNotification.Name(rawValue: "shortcutsearchtap"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.goToWishList), name: NSNotification.Name(rawValue: "shortcutwishlisttap"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.refreshWishListData), name: NSNotification.Name(rawValue: "removewishlistdata"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.siriShortcutForCart), name: NSNotification.Name(rawValue: "sirishortcutforcart"), object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.ProductPage), name: NSNotification.Name(rawValue: "productPage"), object: nil)
    }
    
    //MARK:- OBJC Methods
    @objc
    func pushNotificationReceivedNotificationTap(_ note: Notification) {
        let root = note.userInfo
        if let vc = storyboard?.instantiateViewController(withIdentifier: "NotificationController") as? NotificationController {
            vc.forNotification = true
            vc.notificationData.title = root?["title"] as? String ?? ""
            vc.notificationData.message = root?["body"] as? String ?? ""
            vc.notificationData.comment = root?["comment"] as? String ?? ""
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @objc
    func pushNotificationReceivedProductTap(_ note: Notification) {
        let root  = note.userInfo
        productName = root?["name"] as? String ?? ""
        productId = root?["product_id"] as? String ?? ""
        self.performSegue(withIdentifier: "catalogproduct", sender: self)
    }
    @objc
    func ProductPage(_ note: Notification) {
        let root  = note.userInfo
        productName = root?["name"] as? String ?? ""
        productId = root?["id"] as? String ?? ""
        self.performSegue(withIdentifier: "catalogproduct", sender: self)
    }
    @objc
    func pushNotificationReceivedCategoryTap(_ note: Notification) {
        let root  = note.userInfo
        categoryId = root?["id"] as! String
        categoryName = root?["title"] as! String
        categoryType = "";
        self.performSegue(withIdentifier: "productcategory", sender: self)
    }
    
    @objc
    func pushNotificationReceivedCustomCategoryTap(_ note: Notification) {
        let root  = note.userInfo
        categoryId = root?["id"] as! String
        categoryName = root?["title"] as! String
        categoryType = "custom";
        self.performSegue(withIdentifier: "productcategory", sender: self)
    }
    
    @objc
    func pushNotificationOtherTap(_ note: Notification) {
        let root  = note.userInfo
        let title:String = root?["title"] as! String
        let content =  root?["content"] as! String
        let AC = UIAlertController(title: title, message: content, preferredStyle: .alert) // content.htmltostring
        let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "retry"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
        })
        AC.addAction(okBtn)
        self.present(AC, animated: true, completion: nil)
    }
    
    @objc
    func goToSearch(_ note: Notification) {
        self.tabBarController?.selectedIndex = 1
    }
    
    @objc
    func siriShortcutForCart(_ note: Notification) {
        self.tabBarController?.selectedIndex = 3
    }
    
    @objc
    func goToCart(_ note: Notification) {
        self.tabBarController?.selectedIndex = 3
    }
    
    @objc
    func refreshWishListData(_ note: Notification) {
       // self.callingHttppApi()
    }
    
    @objc
    func refresh(_ refreshControl: UIRefreshControl) {
        callingHttppApi()
    }
    
    @objc
    func goToWishList(_ note: Notification) {
        
        let customerId = sharedPrefrence.object(forKey: "customer_id")
        if(customerId == nil) {
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: NetworkManager.sharedInstance.language(key: "loginrequiredtoseewishlist"), preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
            })
            AC.addAction(okBtn)
            self.present(AC, animated: true, completion: nil)
        } else {
            self.tabBarController!.selectedIndex = 0
            self.performSegue(withIdentifier: "mywishlist", sender: "self")
        }
    }
    
   //MARK:- Load Home Page Data
    fileprivate func fetchDataFromJSONFile() {
        
        if let path = Bundle.main.path(forResource: HOME_DATA_JSON_FILE, ofType: "json") {
            guard let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe),
                  let jsonResult = try? JSONSerialization.jsonObject(with: data, options: .mutableLeaves),
                  let result = jsonResult as? Dictionary<String, AnyObject>
            else { return }
            print(JSON(result))
            homeData = JSON(result)
            getHomeOfflineData(data: JSON(result))
        }
    }
    
    func getHomeOfflineData(data: JSON) {
        
        let productModel = ProductViewModel()
        self.homeViewModel.getData(data: data, recentViewData : productModel.getProductDataFromDB()){(data : Bool) in
            if data {
                self.homeTableView.reloadDataWithAutoSizingCellWorkAround()
                self.launchView!.view.removeFromSuperview()
                self.tabBarController?.tabBar.isHidden = false
                refreshControl.endRefreshing()
                self.homeTableView.reloadDataWithAutoSizingCellWorkAround()
            }
        }
    }
    
    ///Refresh page for Recent View
    @objc
    func refreshPageRecentView()    
    {
        let productModel = ProductViewModel()
        
        homeViewModel  = HomeViewModel()
        self.homeViewModel.homeViewController = self
        self.homeTableView?.dataSource = homeViewModel
        self.homeTableView?.delegate = homeViewModel
        
        if homeData != nil {
            self.homeViewModel.getData(data: homeData, recentViewData : productModel.getProductDataFromDB()) {
                (data : Bool) in
                if data {
                    self.homeTableView.reloadData()
                }
            }
        }
    }
    
    //MARK:- API Calls
    func loginRequest() {
        
        var loginRequest = [String:String]()
        loginRequest["apiKey"] = API_USER_NAME
        loginRequest["apiPassword"] = API_KEY.md5
        if sharedPrefrence.object(forKey: "language") != nil {
            loginRequest["language"] = sharedPrefrence.object(forKey: "language") as? String;
        }
        if sharedPrefrence.object(forKey: "currency") != nil {
            loginRequest["currency"] =  "SAR"   //sharedPrefrence.object(forKey: "currency") as? String;
        }
        if sharedPrefrence.object(forKey: "customer_id") != nil {
            loginRequest["customer_id"] = sharedPrefrence.object(forKey: "customer_id") as? String;
        }
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self){val,responseObject in
            
            if val == 1 {
                let dict = JSON(responseObject as! NSDictionary)
                if dict["error"].intValue == 0 {

                    sharedPrefrence.set(dict["wk_token"].stringValue, forKey: "wk_token")
                    sharedPrefrence.set(dict["language"].stringValue, forKey: "language")
                    sharedPrefrence.set(dict["currency"].stringValue, forKey: "currency")
                    
                    sharedPrefrence.synchronize()
                    self.callingHttppApi()
                    
                } else {
                    
                    let AC = UIAlertController(title: "error".localized, message: "inavalidkeyandpassword".localized, preferredStyle: .alert)
                    self.present(AC, animated: true, completion: nil)
                    
                }
            } else if val == 2 {
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest()
            }
        }
    }
    
    
    func getAddress() {

        let sessionId = UserDefaults.standard.object(forKey:"wk_token")
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId

        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/getAddresses", cuurentView: AddressBook() )
        { success,responseObject in
            
            if success == 1 {
                
                let dict = responseObject as! NSDictionary;
                if let errorKey = dict.object(forKey: "fault") as? Bool,
                   errorKey {
                    
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: AddressBook() ) {
                            self.callingHttppApi()
                        }
                    
                } else {
                    
                    self.addressBookViewModel = AddressBookViewModel(data: JSON(responseObject as! NSDictionary))
                    if self.addressBookViewModel.addressDataModel.isEmpty == false {
                        for i in self.addressBookViewModel.addressDataModel {
                            if i.addressId == self.addressBookViewModel.defaultAddress {
                                self.address.text  = i.addressValue
                                self.hyperlocalView.isHidden = false
                                self.hyperlocalHeight.constant = 40
                                UserDefaults.standard.setValue(  i.addressValue , forKey:  "topAddressKey" )
                                let gesture = UITapGestureRecognizer(target: self, action:  #selector (self.openLocation(_:)))
                                self.hyperlocalView.addGestureRecognizer(gesture)
                                self.view.layoutIfNeeded()
                            }
                        }
                    } else {
                        self.hyperlocalHeight.constant = 0
                        self.hyperlocalView.isHidden = true
                    }
                    
                }
            } else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
    }
    
    
    @objc func openLocation(_ sender:UITapGestureRecognizer){
        print("heeey open locations  ")
        let storyBoard = UIStoryboard(name: "Main", bundle: nil )
        if  let vc = storyBoard.instantiateViewController(withIdentifier: "AddressBook") as? AddressBook {
            self.navigationController?.pushViewController( vc , animated: true )
        }
    }
    
    
    
    
    
    func callingHttppApi() {
        DispatchQueue.main.async{
            
            let customer_id = sharedPrefrence.value(forKey: "customer_id") as? String ?? ""
            
            let sessionId = sharedPrefrence.object(forKey:"wk_token");
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["width"] =   2000 // SCREEN_WIDTH
            requstParams["count"] = "10"
            if customer_id != "" {
                requstParams["customer_id"] = customer_id
            }
            if !self.refreshControl.isRefreshing {
                self.RefreshView.isHidden = false
            }
 //MARK: - HELLO THE NEW EDITS ON API
            // "common/homepage" OLD
            // "siteextra/homepage"  NEW
            
            
           // self.getcartData()
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname: "common/homepage" , cuurentView: self){val,responseObject in
                if val == 1 {
                    self.view.isUserInteractionEnabled = true
                   
                   
                    let dict = JSON(responseObject as! NSDictionary)
                    if dict["fault"].intValue == 1{
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    }else{
                        self.homeData = dict
                        self.refreshControl.endRefreshing()
                        
                        let productModel = ProductViewModel()
                        
                        self.homeViewModel.getData(data: dict, recentViewData : productModel.getProductDataFromDB()) {
                            (data : Bool) in
                            if !data {
                                return
                            }
                            self.homeTableView.reloadDataWithAutoSizingCellWorkAround()

                            UIView.animate(withDuration: 1  , animations: {
                                let imageView =  self.launchView.view.viewWithTag(999) as? UIImageView
                                imageView?.transform = CGAffineTransform(scaleX: 2 , y: 2 )
                                imageView?.alpha = 0.0
    
                            }) { _ in
                                self.launchView!.view.removeFromSuperview()
                               
                                self.tabBarController?.tabBar.isHidden = false
                                #if DEMO
                                ThemeManager.showWhatsNewFeatureWindow(homeController: self)
                                #endif
                            }
                            
                            // store the data to data base
                            if let data = NetworkManager.sharedInstance.json(from: responseObject as! NSDictionary){
                                DBManager.sharedInstance.storeDataToDataBase(data: data, ApiName: "common/homepage", dataBaseObject: self.dataBaseObject)
                            }
                            
                            if self.homeViewModel.guestCheckOut == true{
                                sharedPrefrence.set("true", forKey: "guest")
                         
                                
                            }else{
                                sharedPrefrence.set("false", forKey: "guest")
                                self.getAddress()
                             
                            }
                            if self.homeViewModel.cartCount > 0{
                                self.tabBarController?.tabBar.items?[3].badgeValue = "\(self.homeViewModel.cartCount)"
                                NetworkManager.sharedInstance.updateCartShortCut(count:"\(self.homeViewModel.cartCount)" , succ: true)
                            }
                            
                            if sharedPrefrence.object(forKey: "appstartlan") == nil{
                                sharedPrefrence.set(self.homeViewModel.defaultLanguage, forKey: "language")
                                sharedPrefrence.set(self.homeViewModel.defaultLanguage, forKey: "appstartlan")
                                sharedPrefrence.synchronize()
                                
                                if self.homeViewModel.defaultLanguage == "ar" {
                                    L102Language.setAppleLAnguageTo(lang: "ar")
                                    if #available(iOS 9.0, *) {
                                        UIView.appearance().semanticContentAttribute = .forceRightToLeft
                                    }
                                }
                                let rootviewcontroller: UIWindow = ((UIApplication.shared.delegate?.window)!)!
                                rootviewcontroller.rootViewController = self.storyboard?.instantiateViewController(withIdentifier: "rootnav")
                                let mainwindow = (UIApplication.shared.delegate?.window!)!
                                mainwindow.backgroundColor = UIColor(hue: 0.6477, saturation: 0.6314, brightness: 0.6077, alpha: 0.8)
                                UIView.transition(with: mainwindow,
                                                  duration: 0.55001,
                                                  options: .transitionFlipFromLeft,
                                                  animations: nil,
                                                  completion: nil)
                            }
                            sharedPrefrence.synchronize()
                            self.isHomeRefreshed = true
                            self.RefreshView.isHidden = true
                            #if HYPERLOCAL
                            if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
                               status {
                                self.hyperlocalHeight.constant = 50
                                self.hyperlocalView.isHidden = false
                                self.initializeHyperlocal()
                            } else {
                                self.hyperlocalHeight.constant = 0
                                self.hyperlocalView.isHidden = true
                            }
                            #endif
                            self.homeTableView.reloadData()
                            NetworkManager.sharedInstance.dismissLoader()
                        }
                    }
                }else if val == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                    
                }else if val == 3{
                    let productModel = ProductViewModel()
                    self.homeData = (responseObject as! JSON)
                    self.homeViewModel.getData(data: responseObject as! JSON, recentViewData : productModel.getProductDataFromDB()){
                        (data : Bool) in
                        if data {
                            
                            self.homeTableView.reloadDataWithAutoSizingCellWorkAround()
                            UIView.animate(withDuration: 1, animations: {
                                self.launchView?.view.transform = CGAffineTransform(scaleX: 1.3, y: 1.3)
                                self.launchView?.view.alpha = 0.0;
                            }) { _ in
                                if let Appname = self.launchView.view.viewWithTag(998) as? UILabel{
                                    Appname.stopBlink()
                                }
                                self.launchView!.view.removeFromSuperview()
                                self.tabBarController?.tabBar.isHidden = false
                            }
                            if self.homeViewModel.guestCheckOut == true{
                                sharedPrefrence.set("true", forKey: "guest");
                            }else{
                                sharedPrefrence.set("false", forKey: "guest");
                            }
                            sharedPrefrence.synchronize()
                            self.refreshControl.endRefreshing()
                            self.RefreshView.isHidden = true
                            
                        }
                        
                    }
                }
            }
        }
    }
    
    func callingExtraHttpi() {
        self.view.isUserInteractionEnabled = false
        
        NetworkManager.sharedInstance.showLoader(lotti: false )

        let sessionId = defaults.object(forKey:"wk_token")
        
        var APIName = ""
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId
        
        if whichApiToProcess == "addtowishlist" || whichApiToProcess == "removetowishlist" {
            requstParams["product_id"] = self.productId
            APIName = whichApiToProcess == "addtowishlist" ? "catalog/addToWishlist" : "customer/removeFromWishlist"
        } else if whichApiToProcess == "addtocart" {
            let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
            requstParams["width"] = width
            requstParams["product_id"] = self.productId
            requstParams["quantity"] = "1"
            APIName = "cart/addToCart"
        }
        NetworkManager.sharedInstance.callingHttpRequest(
            params:requstParams,
            apiname: APIName,
            cuurentView: self
        ) {success,responseObject in
            if success == 1{
                let dict = responseObject as! NSDictionary;
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool;
                    if fault == true{
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingExtraHttpi()
                        }
                    }
                } else {
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    let dict = JSON(responseObject as! NSDictionary)
                    if dict["error"].intValue == 0{
                        NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                        if self.whichApiToProcess == "addtowishlist" {
                            Analytics.logEvent(AnalyticsEventAddToWishlist,
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                            Analytics.logEvent("ADD_TO_WISHLIST",
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                        } else if self.whichApiToProcess == "addtocart" {
                            Analytics.logEvent(AnalyticsEventAddToCart,
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                            Analytics.logEvent("ADD_TO_CART",
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                            self.tabBarController!.tabBar.items?[3].badgeValue = dict["total"].stringValue
                        }
                    }else{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingExtraHttpi()
            }
        }
    }
    
    //MARK:- Segue Method
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "catalogproduct") {
            let viewController:CatalogProduct = segue.destination as UIViewController as! CatalogProduct
            viewController.productImageUrl = self.imageUrl
            viewController.productId = self.productId
            viewController.productName = self.productName
            viewController.productPrice = ""
            viewController.sellerProfilePageRedirectCallBack = { [weak self] in
                #if HYPERLOCAL
                if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
                   status,
                   let vc = self?.storyboard?.instantiateViewController(withIdentifier: "SellerProfileController") as? SellerProfileController {
                    vc.sellerId = $0
                    vc.productId = $1
                    vc.alsoShowProductData = true
                    viewController.navigationController?.popViewController(animated: false)
                    self?.navigationController?.pushViewController(vc, animated: false)
                }
                #endif
            }
        }
        if (segue.identifier! == "productcategory") {
            let viewController:Productcategory = segue.destination as UIViewController as! Productcategory
            viewController.categoryId = categoryId
            viewController.categoryName = categoryName;
            viewController.categoryType = categoryType;
        }else if (segue.identifier! == "search") {
            let viewController:SearchSuggestion = segue.destination as UIViewController as! SearchSuggestion
            viewController.isHome = true;
        }else if (segue.identifier == "subcategory") {
            let viewController:SubCategory = segue.destination as UIViewController as! SubCategory
            viewController.subName = categoryName
            viewController.subId = categoryId
            viewController.subImage = self.subImage
        }
    }
}

//MARK:- SerachBar Methods
//extension ViewController: UISearchBarDelegate {
//    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
//        view.endEditing(true)
//        self.performSegue(withIdentifier: "search", sender: self)
//    }
//}

//MARK:- TabBar Methods
extension ViewController: UITabBarControllerDelegate {
    func tabBarController(_ tabBarController: UITabBarController,
                          shouldSelect viewController: UIViewController) -> Bool {
        NetworkManager.sharedInstance.removePreviousNetworkCall()
        NetworkManager.sharedInstance.dismissLoader()
        refreshControl.endRefreshing()
        homeTableView.reloadDataWithAutoSizingCellWorkAround()
        return true
    }
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        let tabitem: Int = tabBarController.selectedIndex
        let navigation:UINavigationController = tabBarController.viewControllers?[tabitem] as! UINavigationController
        navigation.popToRootViewController(animated: true)
        
        if tabitem != 2{
            let navigation:UINavigationController = tabBarController.viewControllers?[2] as! UINavigationController
            navigation.popToRootViewController(animated: true)
        }
    }
}

//MARK:- Delegate Extensions
extension ViewController: RecentProductViewControllerHandlerDelegate {
    //MARK: Recent Views Delegate func
    func recentProductClick(name: String, image: String, id: String) {
        productName = name
        imageUrl = image
        productId = id
        self.performSegue(withIdentifier: "catalogproduct", sender: self)
    }
    
}

extension ViewController: BrandViewControllerHandlerDelegate {
    
    func brandProductClick(name:String,ID:String){
        categoryId = ID
        categoryName = name
        categoryType = "manufacture"
        self.performSegue(withIdentifier: "productcategory", sender: self);
    }
}

extension ViewController: bannerViewControllerHandlerDelegate {
    
    func bannerProductClick(type:String,image:String,id:String,title:String){
        if type == "category"{
            categoryId = id
            categoryName = title
            categoryType = ""
            self.performSegue(withIdentifier: "productcategory", sender: self)
        }else if type == "product"{
            self.imageUrl = ""
            self.productName = title
            self.productId = id
            self.performSegue(withIdentifier: "catalogproduct", sender: self)
        }
    }
    
}

extension ViewController: CategoryViewControllerHandlerDelegate {
    
    func categoryProductClick(name:String,ID:String,isChild:Bool,thumbnail:String) {
        categoryId = ID
        categoryName = name
        categoryType = ""
        subImage = thumbnail
        if isChild {
            self.performSegue(withIdentifier: "subcategory", sender: self);
        } else {
            self.performSegue(withIdentifier: "productcategory", sender: self);
        }
    }
    
}
extension ViewController: ProductViewControllerHandlerDelegate {
    func addtoCartClick(productId: String) {
        print(productId)
    }
    
    
    func addToWishList(productID:String,type:String,name:String) {
        let customerId = sharedPrefrence.object(forKey: "customer_id")
        if(customerId == nil){
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: NetworkManager.sharedInstance.language(key: "loginrequired"), preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "login"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "CustomerLogin") as? CustomerLogin
                self.navigationController?.pushViewController(vc!, animated: true)
            })
            let cancelBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
            })
            AC.addAction(okBtn)
            AC.addAction(cancelBtn)
            
            self.present(AC, animated: true, completion: {  })
        }else{
            self.productId = productID
            self.productName = name
            if type == "add"{
                whichApiToProcess = "addtowishlist"
            }else{
                whichApiToProcess = "removetowishlist"
            }
            self.callingExtraHttpi()
            
        }
    }
    
    func viewAllClick(type:String,name:String) {
        print("🩷⏳🩷⏳🩷⏳🩷⏳🩷⏳")
        print(type)
        print(name)
        
        if type == "carousel" ||  type == "featured" || type == "latestProduct" || type == "getBestProducts" || type == "recently" ||  type == "getPopularProducts" {
           categoryType = "crousal"
        }else {
            categoryType = ""
        }
        
        categoryName = name
        categoryId = type
        self.performSegue(withIdentifier: "productcategory", sender: self);
    }
    
    func productClick(name:String,image:String,id:String) {
        self.imageUrl = image
        self.productName = name
        self.productId = id
        self.performSegue(withIdentifier: "catalogproduct", sender: self)
    }
}

extension ViewController{
    func showLanguageOptionWindow(){
        self.hyperlocalHeight.constant = 0
        self.hyperlocalView.isHidden = true
        let popOverVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "LanguageChooseController") as! LanguageChooseController
        popOverVC.modalPresentationStyle = .overFullScreen
        popOverVC.modalTransitionStyle = .crossDissolve
        self.present(popOverVC, animated: true, completion: nil)
    }
    
    
    
    func getCurrentLaunchImage() -> UIImage? {
        
        guard let launchImages = Bundle.main.infoDictionary?["UILaunchImages"] as? [[String: Any]] else { return nil }
        
        let screenSize = UIScreen.main.bounds.size
        
        var interfaceOrientation: String
        switch UIApplication.shared.statusBarOrientation {
        case .portrait,
             .portraitUpsideDown:
            interfaceOrientation = "Portrait"
        default:
            interfaceOrientation = "Landscape"
        }
        
        for launchImage in launchImages {
            
            guard let imageSize = launchImage["UILaunchImageSize"] as? String else { continue }
            let launchImageSize = NSCoder.cgSize(for: imageSize)
            
            guard let launchImageOrientation = launchImage["UILaunchImageOrientation"] as? String else { continue }
            
            if
                launchImageSize.equalTo(screenSize),
                launchImageOrientation == interfaceOrientation,
                let launchImageName = launchImage["UILaunchImageName"] as? String {
                return UIImage(named: launchImageName)
            }
        }
        
        return nil
    }
}

