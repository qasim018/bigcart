//
//  CustomerLogin.swift
//  OpenCartMpV3
//
//  Created by kunal on 13/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//

import UIKit
import TransitionButton
import MaterialComponents
import FirebaseAnalytics

import AuthenticationServices
import SwiftKeychainWrapper


class CustomerLogin: UIViewController   {
    
    @IBOutlet var ParentView: UIView!
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var emailAddressandpasswordLabel: UILabel!
    
    @IBOutlet var emailTextField: MDCOutlinedTextField!
    @IBOutlet var passwordTextField: MDCOutlinedTextField!
    
    @IBOutlet var loginButton: TransitionButton!
    @IBOutlet weak var forgotpasswordButton: UIButton!
    @IBOutlet weak var signupbutton: UIButton!
    @IBOutlet weak var buttonLoginUsingOTP: UIButton!
    
   
    
    var whichApiToProcess:String = ""
    public var moveToSignal:String = ""
    var userEmail:String = ""
    let defaults = UserDefaults.standard
    var touchID:TouchID!
    var NotAgainCallTouchId :Bool = false
    
   // var emailTextFieldController: MDCTextInputControllerOutlined!
  //  var passwordTextFieldController: MDCTextInputControllerOutlined!
    
    private var fourDigitNumber: String {
        var result = ""
        repeat {
         
            result = String(format:"%04d", arc4random_uniform(10000) )
        } while Set<Character>(result).count < 4
        return result
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.isNavigationBarHidden = false
        
        emailTextField.label.text = "email".localized
        passwordTextField.label.text = "password".localized
   
        if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
            if languageCode == "ar" {
                emailTextField.textAlignment = .right
                passwordTextField.textAlignment = .right
            }else {
                emailTextField.textAlignment = .left
                passwordTextField.textAlignment = .left
            }
        }
        //headerLabel.text = "applicationname".localized
        //headerLabel.textColor = Colors.ACCENT_COLOR
       
        self.title  = "signinwithemail".localized
        
        loginButton.setTitle("login".localized, for: .normal)
        loginButton.setTitleColor(.white, for: .normal)
        loginButton.spinnerColor = Colors.PRIMARY_COLOR
        loginButton.layer.cornerRadius = 10
        loginButton.backgroundColor = Colors.ACCENT_COLOR
        
       
        
        forgotpasswordButton.setTitle("forgotpassword".localized, for: .normal)
        
        touchID = TouchID(view:self)
        
      //  emailTextFieldController = MDCTextInputControllerOutlined(textInput: emailTextField)
     //   emailTextFieldController.lac  = "email".localized
      //  applyColor(txtField: emailTextField, txtFieldController: emailTextFieldController)
        
       
      //  passwordTextFieldController = MDCTextInputControllerOutlined(textInput: passwordTextField)
     //   passwordTextFieldController.placeholderText = "password".localized
   //     applyColor(txtField: passwordTextField, txtFieldController: passwordTextFieldController)

      
        buttonLoginUsingOTP.setTitle("Login Using OTP", for: .normal)
        buttonLoginUsingOTP.layer.cornerRadius = 10
        buttonLoginUsingOTP.layer.borderWidth = 1.0
        buttonLoginUsingOTP.layer.borderColor = Colors.ACCENT_COLOR.cgColor
        buttonLoginUsingOTP.backgroundColor = Colors.PRIMARY_COLOR
        buttonLoginUsingOTP.setTitleColor(.black, for: .normal)
        
        
        signupbutton.setTitle("iwanttosignup".localized, for: .normal)
        signupbutton.layer.cornerRadius = 10
        signupbutton.layer.borderWidth = 1.0
        signupbutton.layer.borderColor = Colors.ACCENT_COLOR.cgColor
        signupbutton.backgroundColor = Colors.PRIMARY_COLOR
        signupbutton.setTitleColor(.black, for: .normal)
        
        let button = UIButton(type: .custom)
        button.setImage( UIImage(named: "ic_eye_closed"), for: .normal)
        button.frame = CGRect(x: CGFloat(0), y: CGFloat(0), width: CGFloat(50), height: CGFloat(50))
        passwordTextField.rightView = button
        passwordTextField.rightViewMode = .always
        button.addTarget(self, action: #selector(hideunHidePassword(sender:)), for: .touchUpInside)
        
       
    }
    
    

//    
//    fileprivate func applyColor(txtField: MDCTextField, txtFieldController:  MDCTextInputControllerOutlined) {
//        txtField.textColor = traitCollection.userInterfaceStyle == .dark ? .white : .black
//        txtField.applyAlingment()
//        
//        txtFieldController.activeColor = Colors.ACCENT_COLOR
//        txtFieldController.floatingPlaceholderActiveColor = Colors.ACCENT_COLOR
//        
//        txtFieldController.floatingPlaceholderNormalColor = .lightGray
//        txtFieldController.inlinePlaceholderColor = .lightGray
//        
//        txtFieldController.textInputClearButtonTintColor = Colors.ACCENT_COLOR
//    }
//    
//    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
//        signupbutton.layer.borderColor = Colors.ACCENT_COLOR.cgColor
//        applyColor(txtField: emailTextField, txtFieldController: emailTextFieldController)
//        applyColor(txtField: passwordTextField, txtFieldController: passwordTextFieldController)
//    }
//    
    
    
    
    
    @objc func hideunHidePassword(sender: UIButton){
        if passwordTextField.isSecureTextEntry{
            passwordTextField.isSecureTextEntry = false
            sender.setImage(UIImage(named: "ic_eye_open")!, for: .normal)
        }else{
            passwordTextField.isSecureTextEntry = true
            sender.setImage(UIImage(named: "ic_eye_closed")!, for: .normal)
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        navigationController?.isNavigationBarHidden = false
        self.tabBarController?.tabBar.isHidden = true
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
      //  self.navigationController?.isNavigationBarHidden = false
        self.tabBarController?.tabBar.isHidden = false
    }
    
    override func viewDidAppear(_ animated: Bool) {
        if defaults.object(forKey: "touchIdFlag") as! String == "1"{
            touchID.askForLocalAuthentication(message: "loginthrough".localized) { [weak self] in
                if $0 {
                    self?.touchID.checkUserAuthentication(taskCallback: { (sucess) in
                        if sucess{
                            self?.emailTextField.text = self?.defaults.object(forKey: "TouchEmailId") as? String
                            self?.passwordTextField.text = self?.defaults.object(forKey: "TouchPasswordValue") as? String
                            self?.NotAgainCallTouchId = true
                            self?.loginButton.startAnimation()
                            self?.whichApiToProcess = ""
                            self?.callingHttppApi()
                        }
                    })
                }
            }
        }
    }
    
    
    func loginRequest(){
        var loginRequest = [String:String]();
        loginRequest["apiKey"] = API_USER_NAME;
        loginRequest["apiPassword"] = API_KEY.md5;
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self){val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                sharedPrefrence.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                sharedPrefrence.set(dict.object(forKey: "language") as! String, forKey: "language")
                sharedPrefrence.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                sharedPrefrence.synchronize();
                self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest()
            }
        }
    }
    
    func callingHttppApi(){
        DispatchQueue.main.async{
            self.view.isUserInteractionEnabled = false
            let sessionId = sharedPrefrence.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["wk_token"] = sessionId;
            
            
            if self.whichApiToProcess == "forgotpassword"{
                
                
                NetworkManager.sharedInstance.showLoader()
                requstParams["email"] = self.userEmail;
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/forgotPassword", cuurentView: self){success,responseObject in
                    if success == 1 {
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        let dict = JSON(responseObject as! NSDictionary)
                        
                        
                        if dict["fault"].intValue == 1{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                            
                        }else{
                            if dict["error"].intValue == 0{
                                NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                            }else{
                                NetworkManager.sharedInstance.showInfoSnackBar(msg: dict["message"].stringValue)
                            }
                        }
                        
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
            }
            else{
                requstParams["username"] = self.emailTextField.text
                requstParams["password"] = self.passwordTextField.text
                let regToken = self.defaults.string(forKey: "deviceToken")
                if regToken != "" {
                    requstParams["ios_device_id"] = regToken
                }
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/customerLogin", cuurentView: self){success,responseObject in
                    if success == 1 {
                        NetworkManager.sharedInstance.dismissLoader()
                        let dict = responseObject as! NSDictionary;
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault {
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            
                            self.doFurtherProcessingWithResult(data:responseObject!)
                        }
                        
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
            }
        }
    }
    
    func doFurtherProcessingWithResult(data:AnyObject){
        self.view.isUserInteractionEnabled = true
        let resultDict = data as! NSDictionary
        let resultJson : JSON = JSON(resultDict)
        if resultJson["error"].number == 1{
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: resultJson["message"].stringValue, preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                self.loginButton.stopAnimation(animationStyle: .shake, completion:nil)
            })
            AC.addAction(okBtn)
            self.present(AC, animated: true, completion: nil)
        }else{
            NotificationCenter.default.post(name: Notification.Name(rawValue: "removewishlistdata"), object: self)
            NetworkManager.sharedInstance.dismissLoader()
            defaults.set(resultJson["customer_id"].stringValue, forKey: "customer_id")
            defaults.set(resultJson["email"].stringValue, forKey: "email")
            defaults.set(resultJson["firstname"].stringValue, forKey: "firstname")
            defaults.set(resultJson["image"].stringValue, forKey: "image")
            defaults.set(resultJson["lastname"].stringValue, forKey: "lastname")
            defaults.set(resultJson["phone"].stringValue, forKey: "phone")
            defaults.set(resultJson["wallet_balance"].stringValue, forKey: "wallet_balance")
            defaults.set(resultJson["image"].stringValue, forKey: "profileImage")
            defaults.synchronize()
            let welcomMsg = NetworkManager.sharedInstance.language(key: "welcome")+"  "+(resultJson["firstname"].stringValue)+" "+(resultJson["lastname"].stringValue)
            NetworkManager.sharedInstance.showSuccessSnackBar(msg:welcomMsg)
            
            if resultJson["partner"].intValue  == 1{
                defaults.set("true", forKey: "partner")
            }else{
                defaults.set("false", forKey: "partner")
            }
            
            if resultJson["partner_approve_required"].intValue  == 0{
                defaults.set("true", forKey: "partnerapprove")
            }else{
                defaults.set("false", forKey: "partnerapprove")
            }
            
            if resultJson["cart_total"].intValue > 0{
                self.tabBarController!.tabBar.items?[3].badgeValue = resultJson["cart_total"].stringValue
            }
            //MARK:- Analytic Event
            Analytics.logEvent(AnalyticsEventScreenView,
                               parameters: [AnalyticsParameterScreenName: "CustomerLogin",
                                            AnalyticsParameterScreenClass: "CustomerLogin.class"])
            Analytics.logEvent("LOGIN",
                               parameters: [AnalyticsParameterItemName: (String.init(format: "%@ %@",
                                                                                     resultJson["firstname"].stringValue,
                                                                                     resultJson["lastname"].stringValue)),
                                            AnalyticsParameterItemID: resultJson["customer_id"].stringValue])
            if defaults.object(forKey: "touchIdFlag") != nil && self.NotAgainCallTouchId == false{
                if defaults.object(forKey: "touchIdFlag") as! String == "0"{
                    touchID.askForLocalAuthentication(message: "wouldyouliketoconnectappwith".localized) { [weak self] in
                        if $0 {
                            self?.touchID.checkUserAuthentication(taskCallback: { (sucess) in
                                if sucess{
                                    self?.defaults.set("1", forKey: "touchIdFlag");
                                    self?.defaults.set(self?.emailTextField.text!, forKey: "TouchEmailId")
                                    self?.defaults.set(self?.passwordTextField.text!, forKey: "TouchPasswordValue")
                                    self?.defaults.synchronize()
                                    self?.loginButton.stopAnimation(animationStyle: .expand) {
                                        
                                        
                                        self?.navigationController?.popToRootViewController(animated: true)
                                        
                                      //  self?.navigationController?.popViewController(animated: true)
                                    }
                                }else{
                                    
                                    
                                    
                                    
                                    
                                    self?.defaults.set("0", forKey: "touchIdFlag");
                                    self?.loginButton.stopAnimation(animationStyle: .expand) {
                                     //   self?.navigationController?.popViewController(animated: true)
                                        self?.navigationController?.popToRootViewController(animated: true)
                                    }
                                }
                            })
                        } else {
                            
                            
                            
                            self?.defaults.set("0", forKey: "touchIdFlag")
                            self?.defaults.synchronize()
                            self?.loginButton.stopAnimation(animationStyle: .expand) {
                                
//                                
//                                let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "MyProfile") as! MyProfile
//          
//                                self?.navigationController?.popToViewController( vc  , animated: true )
                              //  self?.navigationController?.popViewController(animated: true)
                                self?.navigationController?.popToRootViewController(animated: true)
                            }
                        }
                    }
                }else if defaults.object(forKey: "touchIdFlag") as! String == "1" {
                    touchID.askForLocalAuthentication(message: "wouldyouliketoreset".localized) { [weak self] in
                        if $0 {
                            self?.touchID.checkUserAuthentication(taskCallback: { (sucess) in
                                if sucess{
                                    self?.defaults.set("1", forKey: "touchIdFlag");
                                    self?.defaults.set(self?.emailTextField.text!, forKey: "TouchEmailId")
                                    self?.defaults.set(self?.passwordTextField.text!, forKey: "TouchPasswordValue")
                                    self?.defaults.synchronize()
                                    self?.loginButton.stopAnimation(animationStyle: .expand) {
                                        
                                        self?.navigationController?.popToRootViewController(animated: true)
                                        
                                     //   self?.navigationController?.popViewController(animated: true)
                                    }
                                }else{
                                    self?.defaults.set("0", forKey: "touchIdFlag");
                                    self?.loginButton.stopAnimation(animationStyle: .expand) {
                                        
                                        
                                        self?.navigationController?.popToRootViewController(animated: true)
                                     //   self?.navigationController?.popViewController(animated: true)
                                    }
                                }
                            })
                        } else {
                            self?.defaults.set("0", forKey: "touchIdFlag")
                            self?.defaults.synchronize()
                            self?.loginButton.stopAnimation(animationStyle: .expand) {
                                
                                
                                
                                
                               
                                self?.navigationController?.popToRootViewController(animated: true)
                                
                              //  self?.navigationController?.popViewController(animated: true)
                            }
                        }
                    }
                } else {
                    self.loginButton.stopAnimation(animationStyle: .expand) {
                        
                        
                        self.navigationController?.popToRootViewController(animated: true)
                        
                        //self.navigationController?.popViewController(animated: true)
                    }
                }
            }else{
                self.loginButton.stopAnimation(animationStyle: .expand) {
                    
                    
                    
//                    let vc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "MyProfile") as! MyProfile
//
//                    self.navigationController?.popToViewController( vc  , animated: true )
                  //  self.navigationController?.popViewController(animated: true)
                    self.navigationController?.popToRootViewController(animated: true)
                }
            }
        }
    }
    
    @IBAction func ActionLoginOTP(_ sender: UIButton) {
//        performSegue(withIdentifier: "loginotp", sender: self)
    }
    
    @IBAction func dismissController(_ sender: UIButton) {
        
        
        
       // self.navigationController?.popViewController(animated: true)
    }
    
    
    
    @IBAction func loginClick(_ sender: TransitionButton) {
        var errorMessage :String = NetworkManager.sharedInstance.language(key: "pleasefill")+" ";
        var isValid:Int = 0;
        if emailTextField.text == ""{
            isValid = 1;
            errorMessage = errorMessage+NetworkManager.sharedInstance.language(key:"email");
            emailTextField.becomeFirstResponder()
        }
        else if !emailTextField.text!.isValidEmail(){
            isValid = 1;
            errorMessage = NetworkManager.sharedInstance.language(key:"invalidemail");
            emailTextField.becomeFirstResponder()
        }
        else if passwordTextField.text == ""{
            isValid = 1;
            errorMessage = errorMessage+NetworkManager.sharedInstance.language(key:"password")
            passwordTextField.becomeFirstResponder()
        }
        else if (passwordTextField.text?.count)! < 4{
            isValid = 1;
            errorMessage = NetworkManager.sharedInstance.language(key:"passwordmusthave4characters")
            passwordTextField.becomeFirstResponder()
        }
        
        if isValid == 1{
            NetworkManager.sharedInstance.showErrorSnackBar(msg: errorMessage)
        }else{
            sender.startAnimation()
            whichApiToProcess = ""
            callingHttppApi()
        }
        
    }
    
    
    @IBAction func forgotPasswordClick(_ sender: Any) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "addedForgetPasswordVC") as! addedForgetPasswordVC
        vc.okActaion = { email in
            self.userEmail = email
            self.whichApiToProcess = "forgotpassword"
            self.callingHttppApi()
        }
        self.present( vc , animated: true )
        
        
        
        
        
//        let AC = UIAlertController(title:NetworkManager.sharedInstance.language(key:"enteremail"), message: "", preferredStyle: .alert)
//        
//        
//      AC.view.tintColor = UIColor( named: "MainColor")
//        
//        AC.addTextField { (textField) in
//            textField.placeholder = NetworkManager.sharedInstance.language(key:"email");
//            textField.applyAlingment()
//        }
//        let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key:"ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
//            let textField = AC.textFields![0]
//            if((textField.text?.count)! < 2){
//                NetworkManager.sharedInstance.showErrorSnackBar(msg: "enteremail".localized)
//            }
//            else{
//                if !textField.text!.isValidEmail(){
//                    NetworkManager.sharedInstance.showWarningSnackBar(msg: NetworkManager.sharedInstance.language(key:"invalidemail"));
//                }else{
//                    self.userEmail = textField.text!;
//                    self.whichApiToProcess = "forgotpassword"
//                    self.callingHttppApi();
//                }
//            }
//        })
//        let noBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style:.destructive, handler: {(_ action: UIAlertAction) -> Void in
//        })
//        AC.addAction(okBtn)
//        AC.addAction(noBtn)
//        self.parent!.present(AC, animated: true, completion: nil)
    }
    
    
    @IBAction func signupClick(_ sender: Any) {
        self.performSegue(withIdentifier: "createaccount", sender: self)
    }

}

