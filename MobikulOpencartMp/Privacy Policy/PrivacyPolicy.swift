//
//  PrivacyPolicy.swift
//
//  Created by kunal on 15/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit
import WebKit
import Alamofire

class PrivacyPolicy: UIViewController, WKNavigationDelegate {
    
    @IBOutlet weak var webView: WKWebView!
    
    var privacyMessage:String = ""
    var titleString:String = ""
    var urlLink: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = titleString
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.loadHTMLString(NetworkManager.sharedInstance.darkModeCSS, baseURL: nil)
        if privacyMessage != "" {
            webView.loadHTMLString(NetworkManager.sharedInstance.darkModeCSS + privacyMessage, baseURL: nil)
        }
        if urlLink != "" {
            let sessionId = UserDefaults.standard.value(forKey: "wk_token") as! String
            let params = [
                "wk_token":   sessionId
            ]
            callApiRequst(urlString: urlLink, params: params)
        }
    }
    
    func callApiRequst(urlString: String, params: Dictionary<String, Any>) {
        Alamofire.request(urlString,method: .post , parameters:params).response
        { response in
            guard let data = response.data else {
                return
            }
            self.webView.loadHTMLString(
                NetworkManager.sharedInstance.darkModeCSS + String(decoding: data, as: UTF8.self),
                baseURL: nil
            )
        }
    }
}
