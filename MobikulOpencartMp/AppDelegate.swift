//
//  AppDelegate.swift
//  OpenCartMpV3
//
//  Created by kunal on 11/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//

import UIKit
import GoogleMaps
import FirebaseAnalytics
import FirebaseMessaging
import FirebaseInstanceID
import UserNotifications
import IQKeyboardManagerSwift
import Siren
import RealmSwift
import Firebase
import Alamofire
import SystemConfiguration
import GooglePlaces

import GoogleSignIn
import FBSDKCoreKit



var deviceTokenData = ""


@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    
    var launchedShortcutItem: UIApplicationShortcutItem?
    let realmCurrentVersion = 1
    var window: UIWindow?
    var location:CLLocationManager?
    

//MARK: - GOOGLE SIGNIN METHODS
    func application(_ app: UIApplication, open url: URL,
              options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
      var handled: Bool

      handled = GIDSignIn.sharedInstance.handle(url)
      if handled {
        return true
      }

        
        return false
      // Handle other custom URL types.
//        return ApplicationDelegate.shared.application(
//            app,
//            open: url,
//            options: options
//        )
      // If not handled by this app, return false.
     
    }
    
    func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
           guard let url = URLContexts.first?.url else {
               return
           }

           ApplicationDelegate.shared.application(
               UIApplication.shared,
               open: url,
               sourceApplication: nil,
               annotation: [UIApplication.OpenURLOptionsKey.annotation]
           )
       }
 
 
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        
        ApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions)

        GIDSignIn.sharedInstance.restorePreviousSignIn { user, error in
            if error != nil || user == nil {
                // Show the app's signed-out state.
            } else {
                // Show the app's signed-in state.
            }
        }
        // change it also in orderReview+tabby 
//"sk_test_f8253324-9036-4aa8-a8b4-e78248df94ea"
        
        //pk_cf92d6cc-d972-42c3-bd45-4098db060f16
        //sk_caf5c27b-9c31-4abe-b382-35b5f19826db
       TabbySDK.shared.setup(withApiKey: "sk_caf5c27b-9c31-4abe-b382-35b5f19826db")
        
        
        GMSServices.provideAPIKey("AIzaSyA7nhBa7YZtIb6KoG47O0_y2PwxYfsHiBs")
        GMSPlacesClient.provideAPIKey("AIzaSyA7nhBa7YZtIb6KoG47O0_y2PwxYfsHiBs")
        
        
        //AIzaSyBZ_HvWQhCIRhpsM5I3frhF_16H1ZrshTo
        
        self.location?.requestAlwaysAuthorization()
        self.location?.requestWhenInUseAuthorization()
        
        IQKeyboardManager.shared.enable = true
        self.setupSiren()
        self.migration()
        FirebaseApp.configure()
        self.window?.tintColor = UIColor(named: "MainColor")
        ThemeManager.applyTheme()
        //sk_test_f8253324-9036-4aa8-a8b4-e78248df94ea
        //pk_test_54ffc1b7-7109-4502-84fe-d67c7eeeae7c
        
        
        for family in UIFont.familyNames.sorted() {
            
            let names = UIFont.fontNames(forFamilyName: family)
            print("Family: \(family) Font names: \(names)")
        }
       
    
       
        
        if #available(iOS 11.0, *) {
            UIImageView.appearance().accessibilityIgnoresInvertColors = true
        }
      
        
        if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
            
            if languageCode == "ar" {
                UIView.appearance().semanticContentAttribute = .forceRightToLeft
            }else {
                UIView.appearance().semanticContentAttribute = .forceLeftToRight
                
            }
            self.setupAppShortCut(application, launchOptions: launchOptions)
        }
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.tokenRefreshNotification),
                                               name: Notification.Name.MessagingRegistrationTokenRefreshed,
                                               object: nil)
        
        if #available(iOS 10.0, *) {
            // For iOS 10 display notification (sent via APNS)
          // FirebaseApp.configure()
            UNUserNotificationCenter.current().delegate = self
            Messaging.messaging().delegate = self

            let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
            UNUserNotificationCenter.current().requestAuthorization(
                options: authOptions,
                completionHandler: {_, _ in })
        } else {
            let settings: UIUserNotificationSettings =
            UIUserNotificationSettings(types: [.alert, .badge, .sound], categories: nil)
            application.registerUserNotificationSettings(settings)
        }

        
      
        
        if let remoteNotif = launchOptions?[UIApplication.LaunchOptionsKey.remoteNotification] as? [AnyHashable: Any] {
            UserDefaults.standard.set(remoteNotif, forKey: "NotificationData")
            UserDefaults.standard.synchronize()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1, execute: {
                self.application(application, didReceiveRemoteNotification: remoteNotif)
            })
        }
        
        
        
        
        if let shortcutItem = launchOptions?[UIApplication.LaunchOptionsKey.shortcutItem] as? UIApplicationShortcutItem {
            launchedShortcutItem = shortcutItem
        }
        
        application.registerForRemoteNotifications()
        
        return true
        
    }
    
    //MARK: Check App Update
    func setupSiren() {
        let siren = Siren.shared
        siren.rulesManager = RulesManager(globalRules: .annoying,
                                          showAlertAfterCurrentVersionHasBeenReleasedForDays: 0)
        
        siren.wail { (results, error) in
            if let results = results {
                print("AlertAction ", results.alertAction)
                print("Localization ", results.localization)
                print("LookupModel ", results.lookupModel)
                print("UpdateType ", results.updateType)
            } else if let error = error {
                print(error.localizedDescription)
            }
        }
    }
    
    //MARK:- Social Login Update
    
    
    //MARK:- FCM SetUp
    func messaging(_ messaging: Messaging, didRefreshRegistrationToken fcmToken: String) {
        
        
        print("Firebase registration token: \(fcmToken)")
        if Messaging.messaging().fcmToken != nil {
            
            Messaging.messaging().subscribe(toTopic: "/topics/global")
        }
        
    }
    
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        var tokenq = ""
        
        for i in 0..<deviceToken.count {
            tokenq = tokenq + String(format: "%02.2hhx", arguments: [deviceToken[i]])
        }
        
        Messaging.messaging().apnsToken = deviceToken
        deviceTokenData = tokenq;
        Messaging.messaging().subscribe(toTopic: "/topics/global")
    }
    
    func application(_ application: UIApplication, didRegister notificationSettings: UIUserNotificationSettings) {
        print("Hooray! I'm registered!")
        Messaging.messaging().subscribe(toTopic: "/topics/global")
    }
    
    @objc func tokenRefreshNotification(_ notification: Notification) {
        InstanceID.instanceID().instanceID { (result, error) in
            if let error = error {
                print("Error fetching remote instange ID: \(error)")
            } else if let result = result {
                
                print("InstanceID token: \(result.token)")
                deviceTokenData = result.token
                let defaults = UserDefaults.standard;
                defaults.set(result.token, forKey: "deviceToken")
                
                if defaults.object(forKey:"customer_id") != nil {
                    var dict = [String: Any]()
                    dict["wk_token"] = defaults.object(forKey:"wk_token")
                    dict["ios_device_id"] = result.token
                    self.callingHttpAPI(dict)
                }
                
                defaults.synchronize()
                Messaging.messaging().subscribe(toTopic: "/topics/global")
            }
        }
        
        // Connect to FCM since connection may have failed when attempted before having a token.
        connectToFcm()
    }
    
    
    func callingHttpAPI(_ dict: [String:Any]){
        DispatchQueue.main.async{
            print("customer/registerDeviceToken")
            NetworkManager.sharedInstance.callingHttpRequest(params:dict, apiname:"customer/registerDeviceToken", cuurentView: UIViewController()){success,responseObject in
                if success == 1 {
                    print("Hello world")
                }
            }
        }
    }
    
    func connectToFcm() {
        // Won't connect since there is no token
        
        InstanceID.instanceID().instanceID { (result, error) in
            if let error = error {
                print("Error fetching remote instange ID: \(error)")
                return
            }
            
        }
        // Disconnect previous FCM connection if it exists.
        Messaging.messaging().shouldEstablishDirectChannel = true
        if Messaging.messaging().isDirectChannelEstablished {
            print("Connected to FCM.")
            
        } else {
            print("Unable to connect with FCM.")
        }
        
    }
    
    //MARK:-
    
    func applicationDidEnterBackground(_ application: UIApplication) {
        // Use this method to release shared resources, save user data, invalidate timers, and store enough application state information to restore your application to its current state in case it is terminated later.
        // If your application supports background execution, this method is called instead of applicationWillTerminate: when the user quits.
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        if defaults.object(forKey: "notificationCount") == nil {
            defaults.set("0", forKey: "notificationCount");
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
        
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        if defaults.object(forKey: "notificationCount") == nil {
            defaults.set("0", forKey: "notificationCount");
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
        self.startMonitoring()
        guard let shortcut = launchedShortcutItem else { return }
        
        _ = handleShortCutItem(shortcut)
        
        launchedShortcutItem = nil
        
       
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        // Called when the application is about to terminate. Save data if appropriate. See also applicationDidEnterBackground:.
    }
}

//MARK:- Font Configure
struct AppFontName {//"HelveticaNeue-Thin"
    static let regular =  "URWDINArabic-Regular"
    static let bold =  "URWDINArabic-Regular"
    static let italic = "URWDINArabic-Regular"
}



extension UIFont {
    
    @objc class func mySystemFont(ofSize size: CGFloat) -> UIFont {
        return UIFont(name: AppFontName.regular, size: size)!
    }
    
    @objc class func myBoldSystemFont(ofSize size: CGFloat) -> UIFont {
        return UIFont(name: AppFontName.bold, size: size)!
    }
    
    @objc class func myItalicSystemFont(ofSize size: CGFloat) -> UIFont {
        return UIFont(name: AppFontName.italic, size: size)!
    }
    
    @objc convenience init(myCoder aDecoder: NSCoder) {
        if let fontDescriptor = aDecoder.decodeObject(forKey: "UIFontDescriptor") as? UIFontDescriptor {
            if let fontAttribute = fontDescriptor.fontAttributes[UIFontDescriptor.AttributeName(rawValue: "NSCTFontUIUsageAttribute")] as? String {
                var fontName = ""
                switch fontAttribute {
                case "CTFontRegularUsage":
                    fontName = AppFontName.regular
                case "CTFontEmphasizedUsage", "CTFontBoldUsage":
                    fontName = AppFontName.bold
                case "CTFontObliqueUsage":
                    fontName = AppFontName.italic
                case "CTFontHeavyUsage":
                    fontName = AppFontName.bold
                    
                default:
                    fontName = AppFontName.regular
                }
                self.init(name: fontName, size: fontDescriptor.pointSize)!
            }else {
                self.init(myCoder: aDecoder)
            }
        }else {
            self.init(myCoder: aDecoder)
        }
    }
    
    class func overrideInitialize() {
        if self == UIFont.self {
            let systemFontMethod = class_getClassMethod(self, #selector(systemFont(ofSize:)))
            let mySystemFontMethod = class_getClassMethod(self, #selector(mySystemFont(ofSize:)))
            method_exchangeImplementations(systemFontMethod!, mySystemFontMethod!)
            
            let boldSystemFontMethod = class_getClassMethod(self, #selector(boldSystemFont(ofSize:)))
            let myBoldSystemFontMethod = class_getClassMethod(self, #selector(myBoldSystemFont(ofSize:)))
            method_exchangeImplementations(boldSystemFontMethod!, myBoldSystemFontMethod!)
            
            let italicSystemFontMethod = class_getClassMethod(self, #selector(italicSystemFont(ofSize:)))
            let myItalicSystemFontMethod = class_getClassMethod(self, #selector(myItalicSystemFont(ofSize:)))
            method_exchangeImplementations(italicSystemFontMethod!, myItalicSystemFontMethod!)
            
            let initCoderMethod = class_getInstanceMethod(self, #selector(UIFontDescriptor.init(coder:))) // Trick to get over the lack of UIFont.init(coder:))
            let myInitCoderMethod = class_getInstanceMethod(self, #selector(UIFont.init(myCoder:)))
            method_exchangeImplementations(initCoderMethod!, myInitCoderMethod!)
        }
    }
}

//MARK:- Push Notification
extension AppDelegate : UNUserNotificationCenterDelegate {
    
    // Receive displayed notifications for iOS 10 devices.
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        let userInfo = notification.request.content.userInfo
        
        var count:Int = 0
        if defaults.object(forKey: "notificationCount") != nil{
            let stored = (defaults.object(forKey: "notificationCount") as! String);
            count = Int(stored)! + 1
            let data =  String(format: "%d", count as CVarArg)
            defaults.set(data, forKey: "notificationCount");
        }else{
            defaults.set("1", forKey: "notificationCount");
            count = 1
        }
        UIApplication.shared.applicationIconBadgeNumber = count
        
        print(userInfo)
        
        // Change this to your preferred presentation option
        completionHandler(UNNotificationPresentationOptions.alert)
    }
    
    //background Siddhant
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any]) {
        print(userInfo)
        
        if UIApplication.shared.applicationState == .inactive {// tap
            
            var count:Int = 0
            if defaults.object(forKey: "notificationCount") != nil{
                let stored = (defaults.object(forKey: "notificationCount") as! String)
                count = Int(stored)! - 1
                if count > 0    {
                    let data =  String(format: "%d", count as CVarArg)
                    defaults.set(data, forKey: "notificationCount")
                }else{
                    defaults.set("0", forKey: "notificationCount")
                }
            }
            
            UIApplication.shared.applicationIconBadgeNumber = count
            
            
            if userInfo["type"] == nil {
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pushNotificationforNotificationPage"), object: nil, userInfo: userInfo)
            } else if userInfo["type"] as! String  == "product"{
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pushNotificationforProductOnTap"), object: nil, userInfo: userInfo)
            }
            else if userInfo["type"] as! String  == "category"{
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pushNotificationforCategoryOnTap"), object: nil, userInfo: userInfo)
            }
            else if userInfo["type"] as! String  == "Custom"{
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pushNotificationforCustomCategoryOnTap"), object: nil, userInfo: userInfo)
            }
            else if userInfo["type"] as! String  == "other"{
                NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pushNotificationforOtherOnTap"), object: nil, userInfo: userInfo)
            }
            
        } else if UIApplication.shared.applicationState == .background {
            var count:Int = 0;
            if defaults.object(forKey: "notificationCount") != nil{
                let stored = (defaults.object(forKey: "notificationCount") as! String);
                count = Int(stored)! + 1
                let data =  String(format: "%d", count as CVarArg)
                defaults.set(data, forKey: "notificationCount");
            }else{
                defaults.set("1", forKey: "notificationCount");
                count = 1;
            }
            application.applicationIconBadgeNumber = count;
        }
    }
    
    // Foreground Notification
    func userNotificationCenter(_ center: UNUserNotificationCenter,
                                didReceive response: UNNotificationResponse,
                                withCompletionHandler completionHandler: @escaping () -> Void) {
        let userInfo = response.notification.request.content.userInfo
        
        print("tap on on forground app",userInfo)
        
        // topController should now be your topmost view controller
        if var topController = UIApplication.shared.keyWindow?.rootViewController {
            while let presentedViewController = topController.presentedViewController {
                topController = presentedViewController
            }
            // For Checkout Case
            topController.dismiss(animated: true, completion: nil)
            if var mainController = UIApplication.shared.keyWindow?.rootViewController {
                while let presentedViewController = topController.presentedViewController {
                    mainController = presentedViewController
                }
                (mainController as! UITabBarController).selectedIndex = 0
                let navigation:UINavigationController = (mainController as! UITabBarController).viewControllers?[0] as! UINavigationController
                navigation.popToRootViewController(animated: true)
            } else {
                (topController as! UITabBarController).selectedIndex = 0
                let navigation:UINavigationController = (topController as! UITabBarController).viewControllers?[0] as! UINavigationController
                navigation.popToRootViewController(animated: true)
            }
        }
        
        var count:Int = 0
        if defaults.object(forKey: "notificationCount") != nil{
            let stored = (defaults.object(forKey: "notificationCount") as! String)
            count = Int(stored)! - 1
            if count > 0    {
                let data =  String(format: "%d", count as CVarArg)
                defaults.set(data, forKey: "notificationCount")
            }else{
                defaults.set("0", forKey: "notificationCount")
            }
        }
        UIApplication.shared.applicationIconBadgeNumber = count
        
        if userInfo["type"] == nil {
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pushNotificationforNotificationPage"), object: nil, userInfo: userInfo)
        }else if userInfo["type"] as! String  == "product"{
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pushNotificationforProductOnTap"), object: nil, userInfo: userInfo)
        }
        else if userInfo["type"] as! String  == "category"{
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pushNotificationforCategoryOnTap"), object: nil, userInfo: userInfo)
        }
        else if userInfo["type"] as! String  == "Custom"{
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pushNotificationforCustomCategoryOnTap"), object: nil, userInfo: userInfo)
        }
        else if userInfo["type"] as! String  == "other"{
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "pushNotificationforOtherOnTap"), object: nil, userInfo: userInfo)
        }
        
        completionHandler()
    }
    
    func switchViewControllers() {
        // switch root view controllers
        let storyboard = UIStoryboard.init(name: "Main", bundle: nil)
        let nav = storyboard.instantiateViewController(withIdentifier: "rootnav")
        
        self.window?.rootViewController = nav
    }
}

extension AppDelegate : MessagingDelegate {
    // [START refresh_token]
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String) {
        print("Firebase registration token: \(fcmToken)")
        Messaging.messaging().subscribe(toTopic: "/topics/global")
        Messaging.messaging().shouldEstablishDirectChannel = true
        connectToFcm()
        // TODO: If necessary send token to application server.
        // Note: This callback is fired at each app startup and whenever a new token is generated.
    }
    // [END refresh_token]
    // [START ios_10_data_message]
    // Receive data messages on iOS 10+ directly from FCM (bypassing APNs) when the app is in the foreground.
    // To enable direct data messages, you can set Messaging.messaging().shouldEstablishDirectChannel to true.
    func messaging(_ messaging: Messaging, didReceive remoteMessage: MessagingRemoteMessage) {
        print("Received data message: \(remoteMessage)")
    }
}

//MARK:- Siri ShortCut
enum AppShortCutKey:String {
    case cartKey = "cartselection"
    case searchKey = "searchselection"
    case wishlist = "wishlistselection"
}
extension AppDelegate{
    func setupAppShortCut(_ application: UIApplication,launchOptions: [UIApplication.LaunchOptionsKey: Any]?){
        // If a shortcut was launched, display its information and take the appropriate action.
        if let shortcutItem = launchOptions?[UIApplication.LaunchOptionsKey.shortcutItem] as? UIApplicationShortcutItem {
            launchedShortcutItem = shortcutItem
        }
        
        if let shortcutItems = application.shortcutItems, shortcutItems.isEmpty {
            
            let icon1 = UIApplicationShortcutIcon(templateImageName:"ic_cart")
            let item1 = UIApplicationShortcutItem(type: AppShortCutKey.cartKey.rawValue, localizedTitle: "cart".localized, localizedSubtitle: "startshopping".localized, icon: icon1, userInfo: nil)
            
            let icon2 = UIApplicationShortcutIcon(templateImageName:"ic_search")
            let item2 = UIApplicationShortcutItem(type: AppShortCutKey.searchKey.rawValue, localizedTitle: "search".localized, localizedSubtitle: "searchentirestore".localized, icon: icon2, userInfo: nil)
            
            let icon3 = UIApplicationShortcutIcon(templateImageName:"ic_wishlist_fill")
            let item3 = UIApplicationShortcutItem(type: AppShortCutKey.wishlist.rawValue, localizedTitle: "mywishlist".localized, localizedSubtitle: "checkyourwishlist".localized, icon: icon3, userInfo: nil)
            UIApplication.shared.shortcutItems = [item2,item1,item3]
            
        }
    }
    
    func handleShortCutItem(_ shortcutItem: UIApplicationShortcutItem) -> Bool {
        var handled = false
        
        guard let shortCutType = shortcutItem.type as String? else { return false }
        
        switch shortCutType {
        case AppShortCutKey.searchKey.rawValue:
            handled = true
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "shortcutsearchtap"), object: nil, userInfo: nil)
            break
            
        case AppShortCutKey.cartKey.rawValue:
            handled = true
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "shortcutcarttap"), object: nil, userInfo: nil)
            break
            
        case AppShortCutKey.wishlist.rawValue:
            handled = true
            NotificationCenter.default.post(name: NSNotification.Name(rawValue: "shortcutwishlisttap"), object: nil, userInfo: nil)
            break
            
        default:
            break
        }
        return handled
    }
    
    
    
    private func handleUserActivity() {
        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "sirishortcutforcart"), object: nil, userInfo: nil)
    }
}

//MARK:- Realm Configuration
extension AppDelegate{
    
    func migration(){
        
        let config = Realm.Configuration(
            
            // Set the new schema version. This must be greater than the previously used
            // version (if you've never set a schema version before, the version is 0).
            
            schemaVersion: 1,
            
            // Set the block which will be called automatically when opening a Realm with
            // a schema version lower than the one set above
            
            migrationBlock: { migration, oldSchemaVersion in
                
                // We haven’t migrated anything yet, so oldSchemaVersion == 0
                
                if (oldSchemaVersion < self.realmCurrentVersion ) {
                    
                    //                    migration.enumerateObjects(ofType: AllDataCollection.className()) { oldObject, newObject in
                    //
                    //                    }
                    
                }
            })
        
        Realm.Configuration.defaultConfiguration = config
    }
}
// Deep linking+ShortCut functionality

extension AppDelegate {
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        let handledShortCutItem = handleShortCutItem(shortcutItem)
        completionHandler(handledShortCutItem)
    }
    
    func application(_ application: UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
        if userActivityType == kNewArticleActivityType {
            return true
        }
        return true
    }
    
    
    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        if userActivity.activityType == kNewArticleActivityType {
            handleUserActivity()
           // return true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            DispatchQueue.main.async{
             
            if userActivity.activityType == NSUserActivityTypeBrowsingWeb, let url = userActivity.webpageURL  {
                print(url.absoluteString)
                if url.absoluteString.contains("product/product") {
                    let url1 = URL(string: url.absoluteString)
                    let productId = url1?["product_id"] ?? ""
                    let productName = url1?["name"] ?? ""
                    
                    let userInfo: [String:String] = ["id":productId , "name":productName]
                    
                    NotificationCenter.default.post(name: NSNotification.Name(rawValue: "productPage"), object: nil, userInfo: userInfo)
 
                }
            }
        }
        }
        return true
    }
    
}
// add offline product into cart
extension AppDelegate {
    func startMonitoring() {
        
        let reachability = NetworkReachabilityManager()//NetworkReachabilityManager()
        //        NotificationCenter.default.addObserver(self,
        //                                               selector: #selector(self.reachabilityChanged),
        //                                               name: NSNotification.Name.n ,
        //                                               object: reachability)
        //        do{
        reachability?.startListening()
        reachability?.listener = { status in
            if let isNetworkReachable = reachability?.isReachable,
               isNetworkReachable == true {
                //Internet Available
                if Defaults.isShowAlert {
                    self.alertShow()
                }
            } else {
                
                print("Network became unreachable")
                //                                    }
                //Internet Not Available"
            }
        }
       
    }
    
    
    func alertShow(){
        if Defaults.addToCart > 0{
            Defaults.isShowAlert = false
            let alertController = UIAlertController(title: "Offline Cart".localized, message: "There are some pending add to cart instances on this device which are not synced with server. Would you like to sync them?".localized, preferredStyle: .alert)
            let okBtn = UIAlertAction(title: "Sync Now".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                self.callingOfflineAddToCart()
            })
            let noBtn = UIAlertAction(title: "Clear All".localized, style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
                if Defaults.addToCart > 0{
                    for i in 1..<Defaults.addToCart+1{
                        DBManager.sharedInstance.deleteSpecificFromDatabase(hashKey: GetHashKey.sharedInstance.getHashKey(controllerName: "cartApis"+"\(i)"))
                    }
                    Defaults.addToCart = 0
                }
            })
            alertController.addAction(okBtn)
            alertController.addAction(noBtn)
            NetworkManager.sharedInstance.topMostController().present(alertController, animated: true, completion: { })
        }
    }
    
    func callingOfflineAddToCart(){
        if Defaults.addToCart > 0{
            for i in 1..<Defaults.addToCart+1{
                guard var params = DBManager.sharedInstance.convertToDictionary(hashKey: GetHashKey.sharedInstance.getHashKey(controllerName: "cartApis"+"\(i)")) else { return }
                NetworkManager.sharedInstance.callingHttpRequest(params:params, apiname:"cart/addToCart", cuurentView: UIViewController()){success,responseObject in
                    NetworkManager.sharedInstance.dismissLoader()
                    if success == 1 {
                        let data =  JSON(responseObject as? NSDictionary ?? [:])
                       // if data["success"].boolValue {
                            //(Defaults.cartBadge) = data["cartCount"].stringValue
//                            if data["quoteId"].stringValue.count > 0  {
//                                Defaults.quoteId = data["quoteId"].stringValue
//                            }
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: data["message"].stringValue)
                     //   }
                        DBManager.sharedInstance.deleteSpecificFromDatabase(hashKey: GetHashKey.sharedInstance.getHashKey(controllerName: "cartApis"+"\(i)"))
                        
                    } else {
                        DBManager.sharedInstance.deleteSpecificFromDatabase(hashKey: GetHashKey.sharedInstance.getHashKey(controllerName: "cartApis"+"\(i)"))
                    }
                }
            }
            Defaults.addToCart = 0
        }
    }

}
extension URL {
    subscript(queryParam:String) -> String? {
        guard let url = URLComponents(string: self.absoluteString) else { return nil }
        return url.queryItems?.first(where: { $0.name == queryParam })?.value
    }
}
