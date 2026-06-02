//
//  Description.swift
//  OpenCartApplication
//
//  Created by Kunal Parsad on 30/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit
import WebKit


class Description: UIViewController, WKNavigationDelegate {
    var descriptionData:String!
    
    @IBOutlet weak var webview: WKWebView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        webview.isOpaque = false
        webview.backgroundColor = .clear
        self.navigationItem.title = NetworkManager.sharedInstance.language(key: "description")
        webview.loadHTMLString(NetworkManager.sharedInstance.darkModeCSS + descriptionData, baseURL: nil)
        webview.navigationDelegate = self
        webview.configuration.userContentController.addUserScript(NetworkManager.sharedInstance.scaleWebView())
    }
}
