//
//  ShowDownloadFile.swift
//  Shop767
//
//  Created by Webkul on 23/06/17.
//  Copyright © 2017 Webkul. All rights reserved.
//

import UIKit
import WebKit

class ShowDownloadFile: UIViewController {
    
    @IBOutlet weak var webView: WKWebView!
    
    public var documentUrl: URL!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        webView.isOpaque = false
        webView.backgroundColor = .clear
        let urlRequest = URLRequest(url: documentUrl)
        webView.load(urlRequest)
    }
    
    @IBAction func shareToOther(_ sender: Any) {
        do {
            let largeImageData = try Data(contentsOf: documentUrl)
            let activityItems = [largeImageData]
            let activityController = UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
            activityController.popoverPresentationController?.sourceView = self.view
            if UI_USER_INTERFACE_IDIOM() != .phone {
                activityController.popoverPresentationController?.sourceRect = CGRect(x: CGFloat(self.view.frame.size.width / 2), y: CGFloat(self.view.frame.size.height / 4), width: CGFloat(0), height: CGFloat(0))
            }
            self.present(activityController, animated: true, completion: nil)
            
        } catch {
            print(error)
        }
    }
}
