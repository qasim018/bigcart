//
//  FooterViewController.swift
//  Bierbrunnen
//
//  Created by kunal on 12/09/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit
import WebKit

class FooterViewController: UIViewController {
    
    @IBOutlet weak var webView: WKWebView!
    
    var id: String = ""
    var titleData: String = ""

    
    
    
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = titleData
        navigationController?.isNavigationBarHidden = false
        webView.navigationDelegate = self
        webView.isOpaque = false
        webView.backgroundColor = .clear
        
      
        
        webView.loadHTMLString(NetworkManager.sharedInstance.darkModeCSS, baseURL: nil)
        webView.configuration.userContentController.addUserScript(NetworkManager.sharedInstance.scaleWebView())
        
        callingHttppApi()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NetworkManager.sharedInstance.dismissLoader()
    }
    
    
    //MARK:- API Calls
    func callingHttppApi(){
        DispatchQueue.main.async{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader(lotti: false )
            let sessionId = sharedPrefrence.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["wk_token"] = sessionId;
            requstParams["information_id"] = self.id
            
            NetworkManager.sharedInstance.callingHttpRequest(params: requstParams,
                                                             apiname: "common/getInformationPage",
                                                             cuurentView: self )
            {success,responseObject in
                if success == 1 {
                    self.view.isUserInteractionEnabled = true
                    let dict = JSON(responseObject as! NSDictionary)
                    if dict["fault"].intValue == 1{
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    }else{
                        if dict["error"].intValue == 0{
                            self.webView.loadHTMLString(NetworkManager.sharedInstance.darkModeCSS + dict["description"].stringValue, baseURL: nil)
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
        }
    }
}

extension FooterViewController: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        NetworkManager.sharedInstance.dismissLoader() 
    }
}
