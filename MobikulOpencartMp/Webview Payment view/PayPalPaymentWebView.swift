//
//  PayPalPaymentWebView.swift
//  Shop767
//
//  Created by kunal prasad on 07/04/17.
//  Copyright © 2017 Webkul. All rights reserved.
//

import UIKit
import WebKit

class PayPalPaymentWebView: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet weak var paymentWebView: WKWebView!
    @IBOutlet weak var cancelBtnOutlet: UIBarButtonItem!
    
    //MARK:- Properties
    public var paymentURL: String = ""
    var state: String = ""
    let defaults = UserDefaults.standard;
    var successMessage: String = ""
    var successURL : String = ""
    var failureURL: String = ""
    var status = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = NetworkManager.sharedInstance.language(key: "payment")
        self.cancelBtnOutlet.title = NetworkManager.sharedInstance.language(key: "cancel")
        self.tabBarController?.tabBar.isHidden = true
        self.navigationItem.setHidesBackButton(true, animated:true);
        
        paymentWebView.navigationDelegate = self
        let requestData = paymentURL
        let url = NSURL (string: requestData)
        let requestObj = URLRequest(url: url! as URL)
        paymentWebView.load(requestObj)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NetworkManager.sharedInstance.dismissLoader()
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "orderConfirmation") {
            let viewController:OrderConfirmation = segue.destination as UIViewController as! OrderConfirmation
            viewController.successMessage = successMessage
            viewController.status = status
        }
    }
    
    @IBAction func cancelPayment(_ sender: Any) {
        let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning") , message: NetworkManager.sharedInstance.language(key: "nopayment"), preferredStyle: .alert)
        let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
            self.state = "0";
            self.callingApi()
        })
        let noBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
        })
        AC.addAction(okBtn)
        AC.addAction(noBtn)
        self.parent!.present(AC, animated: true, completion: nil)
    }
    
    //MARK:- Network Calls
    func loginRequest(){
        var loginRequest = [String:String]();
        loginRequest["apiKey"] = API_USER_NAME;
        loginRequest["apiPassword"] = API_KEY.md5;
        if self.defaults.object(forKey: "language") != nil{
            loginRequest["language"] = self.defaults.object(forKey: "language") as? String;
        }
        if self.defaults.object(forKey: "currency") != nil{
            loginRequest["currency"] = self.defaults.object(forKey: "currency") as? String;
        }
        if self.defaults.object(forKey: "customer_id") != nil{
            loginRequest["customer_id"] = self.defaults.object(forKey: "customer_id") as? String;
        }
        NetworkManager.sharedInstance.callingHttpRequest(params: loginRequest,
                                                         apiname: "common/apiLogin",
                                                         cuurentView: self)
        { val, responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                self.defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                self.defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                self.defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                self.defaults.synchronize();
                self.callingApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest();
            }
        }
    }
    
    func callingApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["state"] = state;
        NetworkManager.sharedInstance.callingHttpRequest(params: requstParams,
                                                         apiname: "checkout/confirmOrder",
                                                         cuurentView: self)
        { success, responseObject in
            if success == 1 {
                self.view.isUserInteractionEnabled = true
                NetworkManager.sharedInstance.dismissLoader()
                let dict = JSON(responseObject as! NSDictionary)
                if dict["fault"].intValue == 1{
//                    self.loginRequest()
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                            self.callingApi()
                    }
                }else{
                    self.doFurtherProcessingWithresult(data:dict)
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingApi();
            }
        }
    }
    
    func doFurtherProcessingWithresult(data:JSON){
        if data["error"].intValue == 0{
            successMessage = data["success"]["text_message"].stringValue
            status = true
            self.performSegue(withIdentifier: "orderConfirmation", sender: self)
        }else{
            successMessage = data["message"].stringValue
            status = false
            self.performSegue(withIdentifier: "orderConfirmation", sender: self)
        }
    }
}

//MARK:- WebKit Methods
extension PayPalPaymentWebView: WKNavigationDelegate {
    
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        NetworkManager.sharedInstance.dismissLoader()
        print("Loaded", webView.url as Any)
        if let urlString = webView.url?.absoluteString {
            print(urlString)
            if urlString.contains(successURL) {
                state =  "1"
                paymentWebView.stopLoading()
                callingApi()
            } else if urlString.contains(failureURL) {
                state = "0"
                paymentWebView.stopLoading()
                callingApi()
            }
        }
    }
    
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("Error for WEBVIEW:" ,error)
        NetworkManager.sharedInstance.dismissLoader()
    }
}
