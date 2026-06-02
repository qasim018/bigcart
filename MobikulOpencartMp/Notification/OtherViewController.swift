//
//  OtherViewController.swift
//  jsluxuryfashion
//
//  Created by kunal on 30/08/18.
//

import UIKit
import WebKit

class OtherViewController: UIViewController {
    
    
    @IBOutlet weak var webView: WKWebView!
    var titleValue: String = ""
    var message: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = titleValue
        webView.isOpaque = false
        webView.backgroundColor = .clear
        let htmlContent = "<html>\(NetworkManager.sharedInstance.darkModeCSS)<body>"+message+"</body></html>";
        self.webView.loadHTMLString(htmlContent, baseURL: nil)
        
    }
}
