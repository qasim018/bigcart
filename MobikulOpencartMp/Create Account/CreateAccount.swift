//
//  CreateAccount.swift
//  OpenCartApplication
//
//  Created by shobhit on 16/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit
import FirebaseAnalytics
import MaterialComponents
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import GoogleSignIn
import AuthenticationServices
import FBSDKLoginKit
import FBSDKCoreKit

class CreateAccount: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet weak var firstNameTextField: MDCOutlinedTextField!
    @IBOutlet weak var lastNameTextField: MDCOutlinedTextField!
    @IBOutlet weak var emailTextField: MDCOutlinedTextField!
    @IBOutlet weak var mobilrNumberTextField: MDCOutlinedTextField!
    @IBOutlet weak var faxTextField: MDCOutlinedTextField!
    @IBOutlet weak var companyTextField: UIFloatLabelTextField!
    @IBOutlet weak var address1TextField: UIFloatLabelTextField!
    @IBOutlet weak var address2TextField: UIFloatLabelTextField!
    @IBOutlet weak var cityTextField: UIFloatLabelTextField!
    @IBOutlet weak var zipTextField: UIFloatLabelTextField!
    @IBOutlet weak var countryTextField: UIFloatLabelTextField!
    @IBOutlet weak var stateTextField: UIFloatLabelTextField!
    @IBOutlet weak var newsLetterSwitch: UISwitch!
    @IBOutlet weak var agreeSwitch: UISwitch!
    @IBOutlet var passwordTextField: MDCOutlinedTextField!
    @IBOutlet var confirmPasswordTextField: MDCOutlinedTextField!
    @IBOutlet weak var buttonRegisterUsingOTP: UIButton!
    @IBOutlet weak var newsLaterLabel: UILabel!
    @IBOutlet weak var privacypolicyLabel: UILabel!
 
    @IBOutlet var becomeSellerView: UIView!
    @IBOutlet var becomeSellerLabel: UILabel!
    @IBOutlet var shopUrlField: UIFloatLabelTextField!
    @IBOutlet weak var registerButton: UIButton!
   
    @IBOutlet weak var addressView: UIStackView!
    
    //MARK:- Properties
    var FirstTextFieldController: MDCTextInputControllerOutlined!
    var createAccountViewModel:CreateAccountViewModel!
    var stateArray = [CountryDataModel.Zone]()
    var newsLetterSubscribeStr = false
    var groupIdStr = "1"
    var agreeStr = false
    var countryId = ""
    var zoneId = ""
    var isSeller = false
    let defaults = UserDefaults.standard;
    var whichApiToProcess = "" {
        didSet {
            callingHttppApi()
        }
    }
    let facebookLoginButton = FBLoginButton(frame: .zero)

    //MARK:- View LifeCycle
    override func viewDidLoad() {
        super.viewDidLoad()
        title = "createaccount".localized
        navigationController?.isNavigationBarHidden = false
        tabBarController?.tabBar.isHidden = true
        
        
//        #if OC_BUILDER
        addressView.isHidden = true
//        #endif
        
        applyColor(txtFields: [
        
            companyTextField,
            address1TextField,
            address2TextField,
            cityTextField,
            zipTextField,
            countryTextField,
            stateTextField,
           
            shopUrlField
        ])
        
        buttonRegisterUsingOTP.setTitle("REGISTER USING OTP", for: .normal)
        buttonRegisterUsingOTP.layer.cornerRadius = 10
        buttonRegisterUsingOTP.layer.borderWidth = 1.0
        buttonRegisterUsingOTP.layer.borderColor = Colors.ACCENT_COLOR.cgColor
        buttonRegisterUsingOTP.backgroundColor = Colors.PRIMARY_COLOR
        buttonRegisterUsingOTP.setTitleColor(.black, for: .normal)
        
        if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
            if languageCode == "ar" {
                firstNameTextField.textAlignment = .right
                lastNameTextField.textAlignment = .right
                emailTextField.textAlignment = .right
                mobilrNumberTextField.textAlignment = .right
                faxTextField.textAlignment = .right
                passwordTextField.textAlignment = .right
                confirmPasswordTextField.textAlignment = .right
            } else {
                
                firstNameTextField.textAlignment = .left
                lastNameTextField.textAlignment = .left
                emailTextField.textAlignment = .left
                mobilrNumberTextField.textAlignment = .left
                faxTextField.textAlignment = .left
                passwordTextField.textAlignment = .left
                confirmPasswordTextField.textAlignment = .left
                
            }
        }
   
        // --- edited
        firstNameTextField.label.text =  "firstname".localized + " *"
        lastNameTextField.label.text = "lastname".localized + " *"
        emailTextField.label.text = "email".localized + " *"
        mobilrNumberTextField.label.text = "mobileno".localized + " *"
        passwordTextField.label.text =  "password".localized + " *"
        faxTextField.label.text =  "fax".localized
        confirmPasswordTextField.label.text = "conpassword".localized + " *"
        
        
        
        // -----
        address1TextField.addReqPlaceHolder(of: "street1".localized + " *")
        cityTextField.addReqPlaceHolder(of: "city".localized + " *")
        zipTextField.addReqPlaceHolder(of: "zip".localized + " *")
        countryTextField.addReqPlaceHolder(of: "country".localized + " *")
        stateTextField.addReqPlaceHolder(of: "state".localized + " *")
        
        companyTextField.addReqPlaceHolder(of: "companyname".localized)
        address2TextField.addReqPlaceHolder(of: "street2".localized)
        shopUrlField.addReqPlaceHolder(of: "shopurl".localized+" *")
        
     
        newsLaterLabel.text = "newsletter".localized
        
//        privacypolicyLabel.attributedText = NSAttributedString(string: "privacypolicy".localized,
//                                                               attributes: [.underlineStyle: NSUnderlineStyle.single.rawValue])
        
        let attributedWithTextColor: NSAttributedString = "privacypolicy".localized.attributedStringWithColor(["Terms", "&", "Condition"], color: UIColor.link)

         privacypolicyLabel.attributedText = attributedWithTextColor
        
        
        
        privacypolicyLabel.addGestureRecognizer(UITapGestureRecognizer(
                                                    target: self,
                                                    action: #selector(CreateAccount.privacyPolicy)))
        view.addGestureRecognizer(UITapGestureRecognizer(
                                    target: self,
                                    action: #selector(CreateAccount.dismissKeyboard)))
        
      //  headerView.isHidden = true
     //   headerView.applyGradientToTopView(colours: Colors.GRADIENTCOLOR, locations: nil)
       // headerTitleLabel.text = "applicationname".localized
        
        
        registerButton.layer.cornerRadius = 10
      //  registerButton.setTitle( "register".localized , for: .normal)
            
            
           // .initializeBtn(with: "register".localized)
        
        whichApiToProcess = ""
        
        becomeSellerLabel.text = "becomeseller".localized
        shopUrlField.isHidden = true
        
        #if MARKETPLACE || HYPERLOCAL
        self.becomeSellerView.isHidden = false
        #else
        self.becomeSellerView.isHidden = true
        #endif
        
        countryTextField.delegate = self
        stateTextField.delegate = self
        
        
        let button = UIButton(type: .custom)
        button.setImage( UIImage(named: "ic_eye_closed"), for: .normal)
        button.frame = CGRect(x: CGFloat(0), y: CGFloat(0), width: CGFloat(50), height: CGFloat(50))
        self.passwordTextField.rightView = button
        self.passwordTextField.rightViewMode = .always
        button.addTarget(self, action: #selector(hideunHidePassword(sender:)), for: .touchUpInside)
        
        
        
        let button2 = UIButton(type: .custom)
        button2.setImage( UIImage(named: "ic_eye_closed"), for: .normal)
        button2.frame = CGRect(x: CGFloat(0), y: CGFloat(0), width: CGFloat(50), height: CGFloat(50))
        self.confirmPasswordTextField.rightView = button2
        self.confirmPasswordTextField.rightViewMode = .always
        button2.addTarget(self, action: #selector(hideunHideConfirmPassword(sender:)), for: .touchUpInside)

    }
    
    override func viewWillAppear(_ animated: Bool) {
        navigationController?.isNavigationBarHidden = false
        self.tabBarController?.tabBar.isHidden = true
    }
   
    fileprivate func applyColor(txtField: MDCTextField, txtFieldController:  MDCTextInputControllerOutlined) {
        
        txtField.textColor = traitCollection.userInterfaceStyle == .dark ? .white : .black
        txtField.applyAlingment()
        
        txtFieldController.activeColor = Colors.ACCENT_COLOR
        txtFieldController.floatingPlaceholderActiveColor = Colors.ACCENT_COLOR
        
        txtFieldController.floatingPlaceholderNormalColor = .lightGray
        txtFieldController.inlinePlaceholderColor = .lightGray
        
        txtFieldController.textInputClearButtonTintColor = Colors.ACCENT_COLOR
    }
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        
        if (segue.identifier! == "privacypolicy") {
            let viewController:PrivacyPolicy = segue.destination as UIViewController as! PrivacyPolicy
            viewController.titleString = "termandcondition".localised
            viewController.privacyMessage = self.createAccountViewModel.getAgreeDescription
        }
    }
    
    fileprivate func applyColor(txtFields: [UITextField]) {
        if txtFields.isEmpty { return }
        for txtField in txtFields {
            txtField.applyAlingment()
            txtField.tintColor = Colors.ACCENT_COLOR
            if let floatTxtField = txtField as? UIFloatLabelTextField {
                floatTxtField.floatLabelActiveColor = Colors.ACCENT_COLOR
            }
        }
    }
    
    @objc func hideunHidePassword(sender: UIButton){
        if self.passwordTextField.isSecureTextEntry{
            self.passwordTextField.isSecureTextEntry = false
            sender.setImage(UIImage(named: "ic_eye_open")!, for: .normal)
        }else{
            passwordTextField.isSecureTextEntry = true
            sender.setImage(UIImage(named: "ic_eye_closed")!, for: .normal)
        }
    }
  
    
    @objc func hideunHideConfirmPassword(sender: UIButton){
        if self.confirmPasswordTextField.isSecureTextEntry{
            self.confirmPasswordTextField.isSecureTextEntry = false
            sender.setImage(UIImage(named: "ic_eye_open")!, for: .normal)
        }else{
            self.confirmPasswordTextField.isSecureTextEntry = true
            sender.setImage(UIImage(named: "ic_eye_closed")!, for: .normal)
        }
    }
    
    
    
    //MARK:- IBActions
    @IBAction func newsLetterSwitchAction(_ sender: UISwitch) {
        newsLetterSubscribeStr = sender.isOn
    }
    
    @IBAction func actionRegisterUsingOTP(_ sender: UISwitch) {

        let EmailLoginVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "LoginOTPVC") as! LoginOTPVC
        EmailLoginVC.modalPresentationStyle = .overCurrentContext
        EmailLoginVC.RegisterEmail = true
        self.navigationController?.pushViewController(EmailLoginVC, animated: true)
        
    }
    
    @IBAction func becomeSellerClick(_ sender: UISwitch) {
        if sender.isOn{
            isSeller = true
            shopUrlField.isHidden = false
        }else{
            isSeller = false
            shopUrlField.isHidden = true
        }
    }
    
    @IBAction func agreeSwitchAction(_ sender: UISwitch) {
        agreeStr = sender.isOn
    }
    
//    @IBAction func selectCountryClick(_ sender: UIFloatLabelTextField) {
//        let thePicker = UIPickerView()
//        thePicker.tag = 1000
//        countryTextField.inputView = thePicker
//        thePicker.delegate = self
//        
//        if createAccountViewModel.getCountryData.count > 0{
//            countryTextField.text = createAccountViewModel.getCountryData[0].countryName
//            countryId = createAccountViewModel.getCountryData[0].countryId
//            stateArray = createAccountViewModel.getCountryData[0].zone
//            if stateArray.count>0{
//                stateTextField.text = stateArray[0].name
//                zoneId = stateArray[0].zone_id
//            }
//        }
//    }
    
//    @IBAction func selectStateClick(_ sender: UIFloatLabelTextField) {
//        let thePicker = UIPickerView()
//        thePicker.tag = 2000
//        stateTextField.inputView = thePicker
//        thePicker.delegate = self
//    }
    
    @IBAction func registerAccount(_ sender: Any) {
        var errorMessage:String = "pleasefill".localized+" "
        
        if !firstNameTextField.isValid(name:"firstname".localized){
            firstNameTextField.becomeFirstResponder()
            return
        }
        else if !lastNameTextField.isValid(name:"lastname".localized){
            lastNameTextField.becomeFirstResponder()
            return
        }
        else if !emailTextField.isValid(name:"email".localized){
            emailTextField.becomeFirstResponder()
            return
        }
        else if !emailTextField.text!.isValidEmail(){
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "invalidemail".localized)
            emailTextField.becomeFirstResponder()
            return
        }
        else if !mobilrNumberTextField.isValid(name:"mobileno".localized){
            mobilrNumberTextField.becomeFirstResponder()
            return
        }
//        #if MARKETPLACE || HYPERLOCAL
//        if !address1TextField.isValid(name:"street1".localized){
//            address1TextField.becomeFirstResponder()
//            return
//        }
//        else if !cityTextField.isValid(name:"city".localized){
//            cityTextField.becomeFirstResponder()
//            return
//        }
//        else if !zipTextField.isValid(name:"zip".localized){
//            zipTextField.becomeFirstResponder()
//            return
//        }
//        else if !countryTextField.isValid(name:"country".localized){
//            return
//        }
//        else if !stateTextField.isValid(name:"state".localized){
//            return
//        }
//        #endif
        if passwordTextField.text == "" {
            errorMessage = errorMessage+NetworkManager.sharedInstance.language(key:"password")
            NetworkManager.sharedInstance.showErrorSnackBar(msg: errorMessage)
            passwordTextField.becomeFirstResponder()
            return
        } else if (passwordTextField.text?.count)! < 4{
            NetworkManager.sharedInstance.showErrorSnackBar(msg:"passwordmusthave4characters".localized)
            passwordTextField.becomeFirstResponder()
            return
        } else if confirmPasswordTextField.text == ""{
            errorMessage = errorMessage+NetworkManager.sharedInstance.language(key:"conpassword")
            NetworkManager.sharedInstance.showErrorSnackBar(msg:errorMessage)
            confirmPasswordTextField.becomeFirstResponder()
            return
            
        } else if (passwordTextField.text != confirmPasswordTextField.text){
            errorMessage = NetworkManager.sharedInstance.language(key:"passwordnotmatch")
            NetworkManager.sharedInstance.showErrorSnackBar(msg:errorMessage)
            passwordTextField.becomeFirstResponder()
            return
            
        } else if !(agreeSwitch.isOn){
            errorMessage = NetworkManager.sharedInstance.language(key:"pleasecheckprivacypolicy")
            NetworkManager.sharedInstance.showErrorSnackBar(msg:errorMessage)
            return
        }else {
            #if MARKETPLACE || HYPERLOCAL
            if isSeller{
                if !shopUrlField.isValid(name:"shopurl".localized){
                    return
                }
            }
            #endif
        }
        whichApiToProcess = "addCustomer"
    }
    
    //MARK:- @objc Methods
    @objc
    func privacyPolicy(){
        NetworkManager.sharedInstance.dismissLoader()
        self.performSegue(withIdentifier: "privacypolicy", sender: self)
    }
    
    @objc
    func dismissKeyboard() {
        view.endEditing(true)
    }
    
    //MARK: Social Logins
    
    @IBAction func actionLoginGoogle(_ sender: UIButton) {
        self.googleLogin()
    }
    
    @IBAction func actionLoginWhatsApp(_ sender: UIButton) {
        
        
        let numberVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "LoginWithNumberVC") as! LoginWithNumberVC
        numberVC.modalPresentationStyle = .overCurrentContext
        numberVC.signupUserFlow = true
        self.navigationController?.pushViewController(numberVC, animated: true)
        
//        performSegue(withIdentifier: "showotpscreen", sender: self)
    }
    
    @IBAction func googleLogin(_ sender: UIButton) {
        self.googleLogin()
        
    }
    
    @IBAction func facebookLogin(_ sender: UIButton) {
        self.loginWithFacebook()
    }
    

    @IBAction func appleLogin(_ sender: UIButton) {
        self.loginWithApple()
    }
    
    // MARK: - SERVIRE SIDE
    func servireSocialAction ( socialType : String , social_account_id : String , userName : String  , lastName : String , firstName : String , phone : String ) {
        
        let sessionId = sharedPrefrence.object(forKey:"wk_token")
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId
        requstParams["email"] = userName
        requstParams["social_type"] = socialType
        requstParams["social_account_id"] = social_account_id
        requstParams["username"] = userName
        requstParams["isSubscribe"] = "1"
        requstParams["agree"] =  "1"
        requstParams["lastname"] = lastName
        requstParams["firstname"] = firstName
        
  
        NetworkManager.sharedInstance.showLoader()
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/customerSocial", cuurentView: self){success,responseObject in
            if success == 1 {
               
                let dict = responseObject as! NSDictionary;
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool;
                    if fault {
                    //    self.loginRequest()
                    }
                }else{
                    print("✅✅✅✅✅ server side social login ✅✅✅✅")
                    //  i need two response
                    // 1 - if he an old user back with the same response if he  logged in  successfully
                    // 2 - if he  a new user go to the a  registeration form to fill all additional params
                    // ( register need the following ) 1- first name 2- last name 3- email  4- mobile , 5- fax( optional )
                    
                    self.doFurtherProcessingWithResult(data:responseObject!, socialFirstName: firstName , socialSecName:lastName , socialEmail: userName  , socialPhone: "" )
                }
                
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                print(" 🥺 success == 2  ")
             //   self.callingHttppApi()
            }
        }
    }
    
    func doFurtherProcessingWithResult(data:AnyObject , socialFirstName : String , socialSecName : String  , socialEmail : String , socialPhone :String) {
        self.view.isUserInteractionEnabled = true
        let resultDict = data as! NSDictionary
        let resultJson : JSON = JSON(resultDict)
        if resultJson["error"].number == 1{
            NetworkManager.sharedInstance.dismissLoader()
            let message = resultJson["message"].stringValue
            NetworkManager.sharedInstance.showInfoSnackBar(msg: message)
           
            
        }else{
            
            
            NotificationCenter.default.post(name: Notification.Name(rawValue: "removewishlistdata"), object: self)
            NetworkManager.sharedInstance.dismissLoader()
            
            
            defaults.set(resultJson["customer_id"].stringValue, forKey: "customer_id")
            
            
            
            // check if response back with no additional info add the socail info
            if resultJson["email"].stringValue == "" {
                print("--- no email back from the server response--- ")
                defaults.set(socialEmail, forKey: "email")
            } else {
                defaults.set(resultJson["email"].stringValue, forKey: "email" )
            }
            
            if resultJson["firstname"].stringValue == "" {
                defaults.set(socialFirstName, forKey: "firstname")
            } else {
                defaults.set(resultJson["firstname"].stringValue, forKey: "firstname")
            }
            
            if resultJson["lastname"].stringValue == "" {
                defaults.set(socialSecName , forKey: "lastname")
            } else {
                defaults.set(resultJson["lastname"].stringValue, forKey: "lastname")
            }
                    
           
            defaults.set(resultJson["phone"].stringValue, forKey: "phone")
            defaults.set(resultJson["wallet_balance"].stringValue, forKey: "wallet_balance")
            defaults.set(resultJson["image"].stringValue, forKey: "profileImage")
            defaults.set(resultJson["image"].stringValue, forKey: "image")
            
            
            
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
            
            
            
            // dismiss and go to home
            self.navigationController?.popToRootViewController(animated: true)
            
             
        }
    }
    
    
    //MARK:- API Call
    func callingHttppApi(){
        DispatchQueue.main.async{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader()
            if self.whichApiToProcess == "addCustomer"{
                let sessionId = self.defaults.object(forKey:"wk_token");
                var requstParams = [String:Any]();
                requstParams["wk_token"] = sessionId;
                requstParams["customer_group_id"] = self.groupIdStr
                requstParams["firstname"] = self.firstNameTextField.text
                requstParams["lastname"] = self.lastNameTextField.text
                requstParams["email"] = self.emailTextField.text
                requstParams["telephone"] = self.mobilrNumberTextField.text
                requstParams["fax"] = self.faxTextField.text
//                requstParams["company"] = self.companyTextField.text
//                requstParams["address_1"] = self.address1TextField.text
//                requstParams["address_2"] = self.address2TextField.text
//                requstParams["city"] = self.cityTextField.text
//                requstParams["postcode"] = self.zipTextField.text
//                requstParams["country_id"] = self.countryId
//                requstParams["zone_id"] = self.zoneId
                requstParams["password"] = self.passwordTextField.text
                requstParams["isSubscribe"] = self.newsLetterSubscribeStr ? "1" : "0"
                requstParams["agree"] = self.agreeStr ? "1" : ""
                let regToken = self.defaults.string(forKey: "deviceToken")
                if regToken != "" {
                    requstParams["ios_device_id"] = regToken
                }
                if self.isSeller{
                    requstParams["tobecomepartner"]  = "1"
                    requstParams["shoppartner"] =  self.shopUrlField.text!
                    
                }
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/addCustomer", cuurentView: self){success,responseObject in
                    if success == 1 {
                        let dict = responseObject as! NSDictionary;
                        if let errorKey = dict.object(forKey: "fault") as? Bool,
                           errorKey {
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        } else {
                            self.view.isUserInteractionEnabled = true
                            NetworkManager.sharedInstance.dismissLoader()
                            let resultDict = JSON(responseObject as! NSDictionary)
                            
                            if resultDict["error"].intValue == 1{
                                NetworkManager.sharedInstance.showErrorSnackBar(msg: resultDict["message"].stringValue)
                            }else{
                                self.defaults.set(resultDict["customer_id"].stringValue, forKey: "customer_id")
                                self.defaults.set(self.emailTextField.text, forKey: "email")
                                self.defaults.set(self.firstNameTextField.text, forKey: "firstname")
                                self.defaults.set("", forKey: "image")
                                self.defaults.set(self.lastNameTextField.text, forKey: "lastname")
                                self.defaults.set(self.mobilrNumberTextField.text, forKey: "phone")
                                self.defaults.set("", forKey: "profileImage")
                                
                                if resultDict["partner"].intValue  == 1{
                                    self.defaults.set("true", forKey: "partner")
                                }else{
                                    self.defaults.set("false", forKey: "partner")
                                }
                                if resultDict["partner_approve_required"].intValue  == 0{
                                    self.defaults.set("true", forKey: "partnerapprove")
                                }else{
                                    self.defaults.set("false", forKey: "partnerapprove")
                                }
                                self.defaults.synchronize()
                                //MARK: Analytic Event
                                Analytics.logEvent(AnalyticsEventScreenView,
                                                   parameters: [AnalyticsParameterScreenName: "CreateAccount",
                                                                AnalyticsParameterScreenClass: "CreateAccount.class"])
                                Analytics.logEvent(AnalyticsEventSignUp,
                                                   parameters: [AnalyticsParameterItemName: self.emailTextField.text!,
                                                                AnalyticsParameterItemID: resultDict["customer_id"].stringValue])
                                Analytics.logEvent("SIGN_UP",
                                                   parameters: [AnalyticsParameterItemName: self.emailTextField.text!,
                                                                AnalyticsParameterItemID: resultDict["customer_id"].stringValue])
                                
                                let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "success"), message: resultDict["message"].stringValue, preferredStyle: .alert)
                                let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                                    self.navigationController?.popToRootViewController(animated: true)
                                })
                                AC.addAction(okBtn)
                                self.present(AC, animated: true, completion: nil)
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
            }else{
                self.view.isUserInteractionEnabled = false
                let sessionId = self.defaults.object(forKey:"wk_token");
                var requstParams = [String:Any]();
                requstParams["wk_token"] = sessionId;
                
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/registerAccount", cuurentView: self){success,responseObject in
                    
                    if success == 1 {
                        let dict = responseObject as! NSDictionary;
                        if let errorKey = dict.object(forKey: "fault") as? Bool,
                           errorKey {
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        } else {
                            self.view.isUserInteractionEnabled = true
                            NetworkManager.sharedInstance.dismissLoader()
                            
                            self.createAccountViewModel = CreateAccountViewModel(data: JSON(responseObject as! NSDictionary))
                            self.doFurtherProcessingWithResult()
                        }
                        
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
            }
        }
    }
    
    func doFurtherProcessingWithResult(){
//        #if MARKETPLACE || HYPERLOCAL
//        for i in 0..<createAccountViewModel.getCountryData.count {
//            if createAccountViewModel.getCountryData[i].countryId == createAccountViewModel.createAccountModel.defaultCountryCode {
//                countryTextField.text = createAccountViewModel.getCountryData[i].countryName
//                countryId = createAccountViewModel.getCountryData[i].countryId
//                stateArray = createAccountViewModel.getCountryData[i].zone
//                if stateArray.count > 0 {
//                    stateTextField.text = stateArray[0].name
//                    zoneId = stateArray[0].zone_id
//                }
//                break
//            }
//        }
        if !createAccountViewModel.createAccountModel.become_seller {
            becomeSellerView.isHidden = true
        }
//        #endif
    }
}

//MARK:- PickerView Methods
//extension CreateAccount: UIPickerViewDelegate, UIPickerViewDataSource {
//
//    func numberOfComponents(in pickerView: UIPickerView) -> Int {
//        return 1
//    }
//
//    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
//        if pickerView.tag == 1000 {
//            return self.createAccountViewModel.getCountryData.count
//        } else if pickerView.tag == 2000 {
//            return stateArray.count
//        } else {
//            return 0
//        }
//    }
//
//    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
//        if pickerView.tag == 1000 {
//            return createAccountViewModel.getCountryData[row].countryName
//        } else if pickerView.tag == 2000 {
//            return stateArray[row].name
//        } else {
//            return ""
//        }
//    }
//
//    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
//        if pickerView.tag == 1000 {
//            countryTextField.text = createAccountViewModel.getCountryData[row].countryName
//            countryId = createAccountViewModel.getCountryData[row].countryId
//            stateArray = createAccountViewModel.getCountryData[row].zone
//            if stateArray.count > 0 {
//                stateTextField.text = stateArray[0].name
//                zoneId = stateArray[0].zone_id
//            }
//        } else if pickerView.tag == 2000 {
//            if stateArray.count > 0 {
//                stateTextField.text = stateArray[row].name
//                zoneId = stateArray[row].zone_id
//            }
//        }
//    }
//}

//MARK:- TextField Methods
extension CreateAccount: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == countryTextField || textField == stateTextField{
            return false
        }
        return true
    }
}



//MARK: -  GOOGLE LOGIN METHOD
extension CreateAccount   {
    
   
   private func googleLogin () {
        
        print("------")
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { signInResult, error in
            guard error == nil else { return }
            // If sign in succeeded, display the app's main content View.
            guard let signInResult = signInResult else { return }
            print("🧐🧐🧐 google user info 🧐🧐🧐🧐")
            let userId = signInResult.user.userID
            let access = signInResult.user.accessToken.tokenString
            let user = signInResult.user
            let emailAddress = user.profile?.email
            let firstName = user.profile?.givenName
            let familyName = user.profile?.familyName
           
            let profilePicUrl = user.profile?.imageURL(withDimension: 320)
            
            // back end service + home screen
            print(userId ?? "" ) // social id send it to the server
            self.servireSocialAction(socialType: "google", social_account_id: userId ?? "" , userName:  emailAddress  ?? "", lastName: familyName ?? "", firstName: firstName ?? "", phone: ""  )
            
            
        }
        
    }
   // customerSocial
    
}




//MARK: - LOGIN WITH APPLE


extension CreateAccount  : ASAuthorizationControllerDelegate{
    
    private func loginWithApple () {
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.performRequests()
    }
    
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as?  ASAuthorizationAppleIDCredential {
            let userIdentifier = appleIDCredential.user
            let fullName = appleIDCredential.fullName
            let email = appleIDCredential.email
           
            print("User id is \(userIdentifier) \n Full Name is \(String(describing: fullName)) \n Email id is \(String(describing: email))")
            var nameToSent = ""
            print(userIdentifier) // == social id
          //  self.SocialID = userIdentifier
            if email != nil {
                print("✅")
            } else {
                print("❌")
            }
            self.servireSocialAction(socialType: "apple", social_account_id: userIdentifier , userName:  email ?? ""  , lastName: appleIDCredential.fullName?.familyName ?? "" , firstName: appleIDCredential.fullName?.givenName ?? "", phone: ""  )
          
        }
    }
    
    
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print(error)
    }
}

//MARK: - LOGIN WITH FACEBOOK



extension CreateAccount   {
    
    
    
    func loginWithFacebook () {
        print("🎁🎁🎁🎁")
        let loginManager = LoginManager()
        loginManager.logIn(permissions: ["public_profile", "email" ], from: self) { (result, error) in
            print("🎁🎁🎁🎁")
            print(result)
            print(result?.token)
            if let error = error {
                // Handle login error here
                print("Error: \(error.localizedDescription)")
            } else if let result = result, !result.isCancelled {
                // Login successful, you can access the user's Facebook data here
                self.fetchFacebookUserData()
            } else {
                // Login was canceled by the user
                print("Login was cancelled.")
            }
        }
    }
    
    
    
    func fetchFacebookUserData() {
        if AccessToken.current != nil {
            // You can make a Graph API request here to fetch user data
            GraphRequest(graphPath: "me", parameters: ["fields": "id, name, email"]).start { (connection, result, error) in
                if let error = error {
                    print("🎁")
                    // Handle API request error here
                    print("Error: \(error.localizedDescription)")
                } else if let userData = result as? [String: Any] {
                    print("🎁🎁🎁🎁")
                    // Access the user data here
                    let userID = userData["id"] as? String
                    let name = userData["name"] as? String
                    
                    // Handle the user data as needed
                    print("User ID: \(userID ?? "")")
                    print("Name: \(name ?? "")")
                    
                }
            }
        } else {
            print("🎁🎁🎁🎁")
            print("No active Facebook access token.")
        }
    }
}
