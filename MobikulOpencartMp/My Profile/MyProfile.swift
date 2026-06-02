//
//  MyProfile.swift
//  Magento2MobikulNew
//
//  Created by Kunal Parsad on 17/08/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit
import GoogleSignIn
import FBSDKCoreKit
import FBSDKLoginKit

class MyProfile: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    var bannerImageView: UIImageView!
    let defaults = UserDefaults.standard
    var profileData: [[String]] = []
    var showUserDataFlag: Int = 0
    var myOrdersData: [String] = []
    var userProfileData: [String] = []
    var marketPlaceData: [String] = []
    var userLogout: [String] = []
    var guestProfileData: [String] = []
    var currencyData  = [Currency]()
    var languageData = [Languages]()
    var showSellerProfile: Bool = false
    var productModel = ProductViewModel()
    var sinInView: [String] = [""]
    var privacyData: [String] = []
    var footerData = [FooterData]()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.navigationBar.barTintColor = UIColor(named: "MainColor")
        tableView.register(UINib(nibName: "ProfileCell", bundle: nil), forCellReuseIdentifier: "ProfileCell")
        tableView.register(UINib(nibName: "ProfileTableViewCell", bundle: nil), forCellReuseIdentifier: "ProfileTableViewCell")
        
        userProfileData = ["edityouraccountinfo".localized,
                           "notification".localized,
                           "changeyourpassword".localized,
                           "modifyyouraddressbook".localized,
                           "modifyyourwishlist".localized]
        
        myOrdersData = [ "viewyourorderhistory".localized,
                         "rewardpoints".localized,
                         "yourreturnrequest".localized,
                         "yourtransaction".localized,
                         "mydownloads".localized,
                         "contactus".localized];
        
        guestProfileData = [ "signin".localized,
                             "notification".localized,
                             "setting".localized,
                             "contactus".localized];
        
        userLogout = ["logout".localized];
        
        initiateData()
        self.navigationItem.title = "guestprofile".localized
        bannerImageView = UIImageView(image: UIImage(named: "beverley"))
        
        if defaults.object(forKey: "customer_id") != nil{
            profileData = [sinInView,guestProfileData,marketPlaceData,userProfileData,myOrdersData,privacyData,userLogout];
        }else{
            profileData = [sinInView,guestProfileData]
        }
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.view.isUserInteractionEnabled = true
        initiateData()
        
        let paymentViewNavigationController = self.tabBarController?.viewControllers?[0]
        let nav1 = paymentViewNavigationController as! UINavigationController;
        let paymentMethodViewController = nav1.viewControllers[0] as! ViewController
        currencyData = paymentMethodViewController.homeViewModel.currencyData
        languageData = paymentMethodViewController.homeViewModel.languageData
        self.footerData = paymentMethodViewController.homeViewModel.footerData
        privacyData.removeAll()
        for data in self.footerData{
            privacyData.append(data.title)
        }
        
        profileData = [sinInView,
                       guestProfileData,
                       marketPlaceData,
                       userProfileData,
                       myOrdersData,
                       privacyData,
                       userLogout ]
        
        if defaults.object(forKey: "customer_id") != nil{
            self.navigationController?.isNavigationBarHidden = true
            showUserDataFlag = 1;
            self.navigationItem.title = ""
        }else{
            self.navigationItem.title = "guestprofile".localized
            self.navigationController?.isNavigationBarHidden = false
            showUserDataFlag = 0
            profileData = [sinInView,guestProfileData]
        }
        tableView.delegate = self
        tableView.dataSource = self
        tableView.reloadData()
        
        
        self.tabBarController?.tabBar.isHidden = false 

    }
    
    fileprivate func initiateData() {
        #if MARKETPLACE || HYPERLOCAL
        if defaults.object(forKey: "partner") != nil{
            if defaults.object(forKey: "partner") as! String == "true"{
                showSellerProfile = true
                marketPlaceData = [ "sell".localized,
                                    "sellerdashboard".localized,
                                    "sellerorder".localized,
                                    "productlist".localised,
                                    "addproduct".localised,
                                    "review".localized,
                                    "transaction".localised]
                #if HYPERLOCAL
                if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
                   status {
                    marketPlaceData.append("sellerlocation".localized)
                }
                #endif
            }else if defaults.object(forKey: "partnerapprove") as! String == "true"{
                showSellerProfile = false
                marketPlaceData = ["sell".localized,
                                   "becomepartner".localized];
            }else{
                showSellerProfile = false
                marketPlaceData = ["sell".localized,
                                   "waitingapproval".localized];
            }
        }else{
            showSellerProfile = false
            marketPlaceData = ["sell".localized];
        }
        #endif
    }
    
    @objc
    func changeSetting(){
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "AppSettingController") as? AppSettingController
        vc?.languageData = self.languageData
        vc?.currencyData = self.currencyData
        self.navigationController?.pushViewController(vc!, animated: true)
    }
    
    
    //MARK:- Network calls
    
    func callingHttppApi(){
        DispatchQueue.main.async{
            let sessionId = self.defaults.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["wk_token"] = sessionId;
            requstParams["device_type"] = "ios";
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/customerLogout", cuurentView: self){success,responseObject in
                if success == 1 {
                    GIDSignIn.sharedInstance.signOut()
                    UserDefaults.standard.setValue( "" , forKey: "topAddressKey")
                    LoginManager().logOut()
                    NetworkManager.sharedInstance.dismissLoader()
                    let dict = responseObject as! NSDictionary
                    if let errorKey = dict.object(forKey: "fault") as? Bool,
                       errorKey {
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    } else{
                        for key in UserDefaults.standard.dictionaryRepresentation().keys {  //guestcheckout
                            if(key.description == "wk_token" ||
                                key.description == "language" ||
                                key.description == "AppleLanguages" ||
                                key.description == "currency" ||
                                key.description == "guest" ||
                                key.description == "touchIdFlag" ||
                                key.description == "TouchEmailId" ||
                                key.description == "TouchPasswordValue" ||
                                key.description == "deviceToken" ||
                                key.description == "appstartlan")
                            {
                                continue
                            }else{
                                UserDefaults.standard.removeObject(forKey: key.description)
                            }
                        }
                        
                        UserDefaults.standard.synchronize()
                        self.tabBarController!.tabBar.items?[3].badgeValue = nil
                        self.viewWillAppear(true)
                        NetworkManager.sharedInstance.updateCartShortCut(count:"", succ: false)
                        self.productModel.deleteAllRecentViewProductData()
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "refreshRecentView"), object: nil)
                        NetworkManager.sharedInstance.showSuccessSnackBar(msg:NetworkManager.sharedInstance.language(key: "logoutmessage"))
                        NotificationCenter.default.post(name: Notification.Name(rawValue: "removewishlistdata"), object: self)
                    }
                    
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        }
    }
    
    //MARK:- Hyperlocal Method
    private func  showSellerLocationOption() {
        #if HYPERLOCAL
        let alert = UIAlertController(title: "chooseoption".localized, message: "hyperlocaloptionmessage".localized, preferredStyle: .actionSheet)
        let storyboardRef = UIStoryboard(name: "Hyperlocal", bundle: nil)
        
        alert.addAction(
            UIAlertAction(title: "addlocation".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                let secondViewController:AddLocationController = storyboardRef.instantiateViewController(withIdentifier: "AddLocationController") as! AddLocationController
                self.navigationController?.pushViewController(secondViewController, animated: true)
            })
        )
        alert.addAction(
            UIAlertAction(title: "shippinglist".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                let secondViewController:ShippingListController = storyboardRef.instantiateViewController(withIdentifier: "ShippingListController") as! ShippingListController
                self.navigationController?.pushViewController(secondViewController, animated: true)
            })
        )
        alert.addAction(
            UIAlertAction(title: "timeSlot".localized,
                          style: .default,
                          handler: {(_ action: UIAlertAction) -> Void in
                            if let vc = storyboardRef.instantiateViewController(withIdentifier: "TimeSlotViewController") as? TimeSlotViewController {
                                self.navigationController?.pushViewController(vc, animated: true)
                            }
                          })
        )
        
        let cancel = UIAlertAction(title:"cancel".localized, style: .cancel, handler: {(_ action: UIAlertAction) -> Void in
        })
        alert.addAction(cancel)
        
        // Support display in iPad
        alert.popoverPresentationController?.sourceView = self.view
        alert.popoverPresentationController?.sourceRect = CGRect(x:self.view.bounds.size.width / 2.0, y: self.view.bounds.size.height / 2.0, width : 1.0, height : 1.0)
        self.present(alert, animated: true, completion: nil)
        #endif
    }
    
}

//MARK:- TableView Methods
extension MyProfile: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return profileData.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 && showUserDataFlag == 1{
            return 180
        }else if indexPath.section == 0 && showUserDataFlag == 0{
            return 0
        }
        else{
            return 60
        }
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return CGFloat.leastNonzeroMagnitude
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if showUserDataFlag == 1 && section == 0{
            return 1
        }else if showUserDataFlag == 0 && section == 0{
            return 0
        }else if showUserDataFlag == 0 && section == 1{
            return profileData[section].count
        }else if showUserDataFlag == 1 && section == 1{
            return 0;
        }else if section == 2 || section == 5 {
            return profileData[section].count
        }else if showUserDataFlag == 1{
            return profileData[section].count
        }else {
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 || section == 1{
            return CGFloat.leastNonzeroMagnitude
        }else if section == 2 || section == 5{
            return CGFloat.leastNonzeroMagnitude
        }
        else if showUserDataFlag == 0{
            return CGFloat.leastNonzeroMagnitude
        }
        else{
            return CGFloat.leastNonzeroMagnitude
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.section == 0{
            let cell:ProfileTableViewCell = tableView.dequeueReusableCell(withIdentifier: "ProfileTableViewCell") as! ProfileTableViewCell
            cell.profileEmail.text = self.defaults.object(forKey:"email") as? String
            cell.profileName.text = self.defaults.object(forKey:"firstname") as? String
            let tap: UITapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(MyProfile.changeSetting))
            cell.editView.addGestureRecognizer(tap)
            return cell
            
        }else{
            let cell:UITableViewCell = UITableViewCell(style:.value1, reuseIdentifier:"cell")
            cell.textLabel?.text = profileData[indexPath.section][indexPath.row]
            cell.accessoryType = .disclosureIndicator
         cell.textLabel?.font = UIFont(name: "URWDINArabic-Regular", size: 15)
            
            
//            cell.imageView?.layer.borderColor = UIColor(userInterfaceStyleDarkColor: .lightGray, defaultColor: .darkGray).cgColor
           // cell.imageView?.backgroundColor = Colors.ACCENT_COLOR
            #if DEMO
         //   cell.imageView?.backgroundColor = .black
            #endif
//            cell.imageView?.layer.cornerRadius = 20 
//            cell.imageView?.clipsToBounds = true
            cell.selectionStyle = .none
           // cell.imageView?.contentMode = .scaleAspectFit
            //cell.imageView?.layer.cornerRadius = 20
            
            cell.textLabel?.alingment()
            
            if indexPath.section == 1 {
                if indexPath.row == 0 {
                    cell.imageView?.image = UIImage(named: "Group 21")!
                }else if indexPath.row == 1 {
                    cell.imageView?.image = UIImage(named: "Group 10")!
                }else if indexPath.row == 2 {
                    cell.imageView?.image = UIImage(named: "Group 22")!
                }else if indexPath.row == 3 {
                    cell.imageView?.image = UIImage(named: "Group 20")!
                }
            }
            
            //-----  here profile icons  ----
            //
          
            else if indexPath.section == 2 {
                if indexPath.row == 0 {
                    cell.imageView?.image = UIImage(named: "Group 8")!
                }else
                if indexPath.row == 1 {
                    cell.imageView?.image = UIImage(named: "Group 7")!
                }else if indexPath.row == 2 {
                    cell.imageView?.image = UIImage(named: "Group 29")!
                }else if indexPath.row == 3 {
                    cell.imageView?.image = UIImage(named: "Group 30")!
                }else if indexPath.row == 4 {
                    cell.imageView?.image = UIImage(named: "Group 31")!
                }else if indexPath.row == 5 {
                    cell.imageView?.image = UIImage(named: "Group 32")!
                }else if indexPath.row == 6 {
                    cell.imageView?.image = UIImage(named: "Group 18")!
                }else if indexPath.row == 7 {
                    cell.imageView?.image = UIImage(named: "Group 25")!
                }
            }
            else if indexPath.section == 3{
                if indexPath.row == 0{
                    cell.imageView?.image = UIImage(named: "Group 9")!
                }
                else if indexPath.row == 1{
                    cell.imageView?.image = UIImage(named: "Group 10")!
                }
                else if indexPath.row == 2{
                    cell.imageView?.image = UIImage(named: "Group 11")!
                }else if indexPath.row == 3{
                    cell.imageView?.image = UIImage(named: "Group 12")!
                }else if indexPath.row == 4{
                    cell.imageView?.image = UIImage(named: "Group 13")!
                }
            }else if indexPath.section == 4{
                if indexPath.row == 0{
                    cell.imageView?.image = UIImage(named: "Group 14")!
                }else if indexPath.row == 1{
                    cell.imageView?.image = UIImage(named: "Group 16")!
                }else if indexPath.row == 2{
                    cell.imageView?.image = UIImage(named: "Group 17")!
                }else if indexPath.row == 3{
                    cell.imageView?.image = UIImage(named: "Group 18")!
                }else if indexPath.row == 4{
                    cell.imageView?.image = UIImage(named: "Group 19")!
                }else if indexPath.row == 5{
                    cell.imageView?.image = UIImage(named: "Group 20")!
                }
            } else if indexPath.section == 5 {
                
                if indexPath.row == 0{
                    // من نحن
                    cell.imageView?.image = UIImage(named: "Group 25")!
                } else if indexPath.row == 1 {
                    //الشحن و التوصيل
                    cell.imageView?.image = UIImage(named: "Group 26")!
                    
                }  else if indexPath.row == 2 {
                    // سياسة الخصوصيه
                    cell.imageView?.image = UIImage(named: "Group 27")!
                    
                } else if indexPath.row == 3 {
                    
                    cell.imageView?.image = UIImage(named: "Group 28")!
                    
                } else {
                    cell.imageView?.image = UIImage(named: "Group 25")!
                }
                
                
            }
            
            else if indexPath.section == 6{
                if indexPath.row == 0{
                    cell.imageView?.image = UIImage(named: "Group 21")!
                }
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        
        
        
        if indexPath.section == 1{
            if indexPath.row == 0{
              //  self.performSegue(withIdentifier: "customerLogin", sender: self)
                
               // insted of customerLogin push the new additional screen
              
                let storyboard = UIStoryboard.init(name: "Main", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "additionalLoginScreen") as! additionalLoginScreen
                self.navigationController?.pushViewController( vc , animated: true)
                //self.present(vc, animated: true)
                
                
            }else if indexPath.row == 1{
                self.performSegue(withIdentifier: "notification", sender: self)
            }else if indexPath.row == 2{
                self.changeSetting()
            }else if indexPath.row == 3{
                let storyboardRef = UIStoryboard(name: "Main", bundle: nil)
                if let vc = storyboardRef.instantiateViewController(withIdentifier: "ContactUSController") as? ContactUSController {
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
        }else if indexPath.section == 2{
            if defaults.string(forKey: "partner") == "true"{
                if indexPath.row == 0{
                    self.performSegue(withIdentifier: "sell", sender: self)
                }else
                if indexPath.row == 1{
                    self.performSegue(withIdentifier: "sellerdashboard", sender: self)
                }else if indexPath.row == 2{
                    self.performSegue(withIdentifier: "sellerorder", sender: self)
                } else if indexPath.row == 3{
                    #if MARKETPLACE || HYPERLOCAL
                    let storyboardRef = UIStoryboard(name: "AddProduct", bundle: nil)
                    let vc = storyboardRef.instantiateViewController(withIdentifier: "ProductListViewController") as! ProductListViewController
                    self.navigationController?.pushViewController(vc, animated: true)
                    #endif
                }else if indexPath.row == 4{
                    #if MARKETPLACE || HYPERLOCAL
                    let storyboardRef = UIStoryboard(name: "AddProduct", bundle: nil)
                    let vc = storyboardRef.instantiateViewController(withIdentifier: "AddProductViewController") as! AddProductViewController
                    self.navigationController?.pushViewController(vc, animated: true)
                    #endif
                }else if indexPath.row == 5{
                    #if MARKETPLACE || HYPERLOCAL
                    let storyboardRef = UIStoryboard(name: "ReviewStoryboard", bundle: nil)
                    let vc = storyboardRef.instantiateViewController(withIdentifier: "ReviewsListing") as! ReviewsListing
                    self.navigationController?.pushViewController(vc, animated: true)
                    #endif
                }else if indexPath.row == 6{
                    #if MARKETPLACE || HYPERLOCAL
                    let storyboardRef = UIStoryboard(name: "Transaction", bundle: nil)
                    let vc = storyboardRef.instantiateViewController(withIdentifier: "SellerTransactionController") as! SellerTransactionController
                    self.navigationController?.pushViewController(vc, animated: true)
                    #endif
                } else if indexPath.row == 7{
                    self.showSellerLocationOption()
                }
            } else if defaults.string(forKey: "partnerapprove") == "true" && defaults.string(forKey: "partner") == "false"{
                if indexPath.row == 0{
                    self.performSegue(withIdentifier: "sell", sender: self)
                }else if indexPath.row == 1{
                    #if MARKETPLACE || HYPERLOCAL
                    let storyboardRef = UIStoryboard(name: "Main", bundle: nil)
                    let vc = storyboardRef.instantiateViewController(withIdentifier: "BecomeSellerController") as! BecomeSellerController
                    self.navigationController?.pushViewController(vc, animated: true)
                    #endif
                }
            } else {
                if indexPath.row == 0{
                    self.performSegue(withIdentifier: "sell", sender: self)
                }else if indexPath.row == 1{
                    NetworkManager.sharedInstance.showInfoSnackBar(msg: "waitingisrequired".localized)
                }
            }
        }else if indexPath.section == 3{
            if indexPath.row == 0{
                self.performSegue(withIdentifier: "myProfileToAccountInformation", sender: self)
            }else if indexPath.row == 1{
                self.performSegue(withIdentifier: "notification", sender: self)
            }else if indexPath.row == 2{
                self.performSegue(withIdentifier: "changePassword", sender: self)
            }else if indexPath.row == 3{
                self.performSegue(withIdentifier: "addressbook", sender: self)
            }else if indexPath.row == 4{
                self.performSegue(withIdentifier: "mywishlist", sender: self)
            }
        }else if indexPath.section == 4{
            if indexPath.row == 0{
                self.performSegue(withIdentifier: "orderhistory", sender: self)
            }else if indexPath.row == 1{
                self.performSegue(withIdentifier: "rewardpoints", sender: self)
            }else if indexPath.row == 2{
                self.performSegue(withIdentifier: "returnrequest", sender: self)
            }else if indexPath.row == 3{
                self.performSegue(withIdentifier: "yourtransaction", sender: self)
            }else if indexPath.row == 4{
                self.performSegue(withIdentifier: "mydownloads", sender: self)
            }else if indexPath.row == 5{
                let storyboardRef = UIStoryboard(name: "Main", bundle: nil)
                if let vc = storyboardRef.instantiateViewController(withIdentifier: "ContactUSController") as? ContactUSController {
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
            
            // ----
        }else if indexPath.section == 5 {
            
            
            let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "FooterViewController") as? FooterViewController
            vc?.titleData = self.footerData[indexPath.row].title
            vc?.id = self.footerData[indexPath.row].information_id
            self.navigationController?.pushViewController(vc!, animated: true)
        }
        else if indexPath.section == 6{
            if indexPath.row == 0{
                let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "message"), message: NetworkManager.sharedInstance.language(key: "logoutmessagewarning"), preferredStyle: .alert)
                let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                    self.callingHttppApi()
                })
                let noBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
                })
                AC.addAction(okBtn)
                AC.addAction(noBtn)
                self.present(AC, animated: true, completion: nil)
            }
        }
    }
}

let APPLE_LANGUAGE_KEY = "AppleLanguages"

/// L102Language

public class L102Language {
    
    /// get current Apple language
    
    class func currentAppleLanguage() -> String{
        
        let userdef = UserDefaults.standard
        let langArray = userdef.object(forKey: APPLE_LANGUAGE_KEY) as! NSArray
        let current = langArray.firstObject as! String
        
        return current
    }
    
    /// set @lang to be the first in Applelanguages list
    
    class func setAppleLAnguageTo(lang: String) {
        
        let userdef = UserDefaults.standard
        userdef.set([lang,currentAppleLanguage()], forKey: APPLE_LANGUAGE_KEY)
        userdef.synchronize()
    }
}
