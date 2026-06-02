//
//  DataManager.swift
//  bigcart
//
//  Created by Muhammad Qasim on 01/11/2024.
//

import Foundation
import UIKit
import GoogleSignIn
import FBSDKCoreKit
import FBSDKLoginKit
//DataManager.shared.callingHttppApi(currentView: self)
class DataManager: NSObject {
    
    let defaults = UserDefaults.standard
    var productModel = ProductViewModel()
    
    static let shared = DataManager()
    
    /*
    
    NetworkManager.sharedInstance.loginRequest(
        currentView: self) {
        self.callingHttppApi()
    }
     
    */
    
    
    func callingHttppApi(currentView: UIViewController){
        DispatchQueue.main.async{
            let sessionId = self.defaults.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["wk_token"] = sessionId;
            requstParams["device_type"] = "ios";
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/customerLogout", cuurentView: currentView){success,responseObject in
                if success == 1 {
                    GIDSignIn.sharedInstance.signOut()
                    UserDefaults.standard.setValue( "" , forKey: "topAddressKey")
                    LoginManager().logOut()
                    NetworkManager.sharedInstance.dismissLoader()
                    let dict = responseObject as! NSDictionary
                    if let errorKey = dict.object(forKey: "fault") as? Bool,
                       errorKey {
                        NetworkManager.sharedInstance.loginRequest( currentView: currentView) {
                            self.callingHttppApi(currentView: currentView)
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
//                        currentView.tabBarController!.tabBar.items?[3].badgeValue = nil
//                        currentView.viewWillAppear(true)
                        self.switchToFourthTab()
                        NetworkManager.sharedInstance.updateCartShortCut(count:"", succ: false)
                        self.productModel.deleteAllRecentViewProductData()
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "refreshRecentView"), object: nil)
                        NetworkManager.sharedInstance.showSuccessSnackBar(msg:NetworkManager.sharedInstance.language(key: "logoutmessage"))
                        NotificationCenter.default.post(name: Notification.Name(rawValue: "removewishlistdata"), object: self)
                    }
                    
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi(currentView: currentView)
                }
            }
        }
    }
    
    
    func switchToFourthTab() {
        // Get the current scene's window
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let window = windowScene.windows.first,
              let tabBarController = window.rootViewController as? UITabBarController else {
            return
        }

        // If the navigation controller is not at the root (i.e., inside a pushed view controller)
        if let navigationController = tabBarController.selectedViewController as? UINavigationController,
           navigationController.viewControllers.count > 1 {
            // Pop to the root view controller
            navigationController.popToRootViewController(animated: false)
        }

        // Ensure the tab bar is visible
        tabBarController.tabBar.isHidden = false

        // Switch to the 4th tab
        tabBarController.selectedIndex = 4 // Index starts from 0, so 3 is the 4th tab
    }
    
}
