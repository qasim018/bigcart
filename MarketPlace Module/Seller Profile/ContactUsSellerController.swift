//
/**
 MobikulOpencartMp
 @Category Webkul
 @author Webkul <support@webkul.com>
 FileName: ContactUsSellerController.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license   https://store.webkul.com/license.html
 */

import UIKit

class ContactUsSellerController: UIViewController {
    
    
    @IBOutlet var subjectLAbel: UILabel!
    @IBOutlet var subjectField: UITextField!
    @IBOutlet var askLabel: UILabel!
    @IBOutlet var askField: UITextView!
    @IBOutlet var sendButton: UIButton!
    let defaults = UserDefaults.standard;
    var seller_id:String = ""
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = "contactseller".localised
        subjectLAbel.halfTextColorChange(fullText: "subject".localised+" *", changeText: "*", changeColor: .systemRed)
        askLabel.halfTextColorChange(fullText: "ask".localised+" *", changeText: "*", changeColor: .systemRed)
        sendButton.applyCorner()
        sendButton.setTitle("send".localised, for: .normal)
    }
    
    
    @IBAction func sendClick(_ sender: UIButton) {
        var errorMessage :String = NetworkManager.sharedInstance.language(key: "pleasefill")+" ";
        var isValid:Int = 0;
        if subjectField.text == ""{
            isValid = 1;
            errorMessage = errorMessage+NetworkManager.sharedInstance.language(key:"subject");
        }else   if askField.text == ""{
            isValid = 1;
            errorMessage = errorMessage+NetworkManager.sharedInstance.language(key:"details");
        }
        
        if isValid == 1{
            NetworkManager.sharedInstance.showWarningSnackBar(msg: errorMessage)
        }else{
            self.callingHttppApi()
        }
        
    }
    
    
    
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
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self){val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                
                
                self.defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                self.defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                self.defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                self.defaults.synchronize();
                self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest()
                
            }
        }
    }
    
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader(lotti: false )
        
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["seller_id"] = self.seller_id
        requstParams["message"] = self.askField.text!
        requstParams["subject"] = self.subjectField.text!
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/contactToSeller", cuurentView: self){success,responseObject in
            if success == 1 {
                self.view.isUserInteractionEnabled = true
                NetworkManager.sharedInstance.dismissLoader()
                let dict = JSON(responseObject as! NSDictionary)
                if dict["fault"].intValue == 1{
//                    self.loginRequest()
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                }else{
                    if dict["error"].intValue == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:dict["message"].stringValue)
                    }else{
                        self.navigationController?.popViewController(animated: true)
                        NetworkManager.sharedInstance.showSuccessSnackBar(msg:dict["message"].stringValue)
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
        
    }
    
    
}
