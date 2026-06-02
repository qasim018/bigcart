//
//  peresentWebView.swift
//  bigcart
//
//  Created by Reham Ayman on 26/02/2024.
//

import UIKit
import WebKit


class WebViewController: UIViewController {
    lazy private var webView: WKWebView = {
        let webView = WKWebView(frame: view.bounds)
        return webView
    }()
    
    private var url: URL!
    
    init(url: URL) {
        self.url = url
        super.init(nibName: nil, bundle: nil)
        
        self.loadWebsite()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    private func loadWebsite() {
        view.addSubview(webView)
        webView.load(URLRequest(url: url))
    }
}




import SafariServices

class PresentVC: UIViewController {

private var safariVC: SFSafariViewController

override func viewDidLoad() {
    super.viewDidLoad()
    addChild(safariVC)
    self.view.addSubview(safariVC.view)
    self.safariVC.didMove(toParent: self)
    self.safariVC.view.translatesAutoresizingMaskIntoConstraints = false
    self.safariVC.view.topAnchor.constraint(equalTo: self.view.topAnchor).isActive = true
    self.safariVC.view.bottomAnchor.constraint(equalTo: self.view.bottomAnchor).isActive = true
    self.safariVC.view.leadingAnchor.constraint(equalTo: self.view.leadingAnchor).isActive = true
    self.safariVC.view.trailingAnchor.constraint(equalTo: self.view.trailingAnchor).isActive = true
}

init(safariVC: SFSafariViewController) {
    self.safariVC = safariVC
    super.init(nibName: nil, bundle: nil)
}

required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
}

}
