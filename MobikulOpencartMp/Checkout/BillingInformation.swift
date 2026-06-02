//
//  BillingInformation.swift
//  OpenCartMpV3
//
//  Created by kunal on 19/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//



@objc protocol BillingAddressPickerDelegate: class {
    func selectBillingAddress(data:Bool,addressId:String,address:String,postalCode:String,addressWithoutSpace:String,city:String)
    
}

import UIKit
import CoreLocation
import FirebaseAnalytics
import Foundation

class BillingInformation: UIViewController,BillingAddressPickerDelegate{
    
    //MARK:- Outlets
    @IBOutlet weak var ParentView: UIView!
    @IBOutlet weak var billingView: UIView!
    @IBOutlet weak var line1: UILabel!
    
    @IBOutlet weak var shippingView: UIView!
    @IBOutlet weak var line2: UILabel!
    @IBOutlet weak var line3: UILabel!
    @IBOutlet weak var shipmentView: UIView!
    @IBOutlet weak var line4: UILabel!
    @IBOutlet weak var line5: UILabel!
    @IBOutlet weak var paymentView: UIView!
    @IBOutlet weak var line6: UILabel!
    @IBOutlet weak var line7: UILabel!
    @IBOutlet weak var reviewView: UIView!
    @IBOutlet weak var line8: UILabel!
    
    @IBOutlet weak var billingLabel: UILabel!
    @IBOutlet weak var shippingLabel: UILabel!
    @IBOutlet weak var shipmentLabel: UILabel!
    @IBOutlet weak var paymentLabel: UILabel!
    @IBOutlet weak var reviewLabel: UILabel!
    @IBOutlet weak var billingAddressLabel: UILabel!
    
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var view3: UIView!
    @IBOutlet weak var view4: UIView!
    @IBOutlet weak var view5: UIView!
    
    @IBOutlet weak var billingAddress: UILabel!
    @IBOutlet weak var changeAddressButton: UIButton!
    @IBOutlet weak var signInViewHeight: NSLayoutConstraint!
    @IBOutlet weak var signInView: UIView!
    @IBOutlet weak var guestView: UIView!
    @IBOutlet weak var firstNametextField: UIFloatLabelTextField!
    @IBOutlet weak var lastNameTextfield: UIFloatLabelTextField!
    @IBOutlet weak var emailAddresstextField: UIFloatLabelTextField!
    @IBOutlet weak var telephoneTextFiel: UIFloatLabelTextField!
    @IBOutlet weak var faxTextField: UIFloatLabelTextField!
    @IBOutlet weak var companyTextField: UIFloatLabelTextField!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var street1Textfield: UIFloatLabelTextField!
    @IBOutlet weak var street2textField: UIFloatLabelTextField!
    @IBOutlet weak var citytextField: UIFloatLabelTextField!
    @IBOutlet weak var ziptextField: UIFloatLabelTextField!
    @IBOutlet weak var countryTextField: UIFloatLabelTextField!
    @IBOutlet weak var stateTextField: UIFloatLabelTextField!
    @IBOutlet weak var shipToThisLabel: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    
    @IBOutlet var mainView: UIView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    @IBOutlet weak var gpsBtn: UIBarButtonItem!
    
    
    // MARK:- Properties
    var stateArray:NSArray = []
    var countryId:String  = ""
    var zoneId:String = ""
    var addressId:String = ""
    var whichApiToProcess = ""
    let defaults = UserDefaults.standard;
    var billingAddressViewModel:BillingAddressViewModel!
    var shippingAddressViewModel:ShippingAddressViewModel!
    var shipmentMethodViewModel:ShipmentMethodViewModel!
    var paymentMethodViewModel :PaymentMethodViewModel!
    var defaultCountryIndex:Int = 0
    var billingShippingSameFlag = "0";
    var locationManager:CLLocationManager!
    
    //MARK: - Setting Up view
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = "billingaddress".localized
        self.navigationController!.isNavigationBarHidden = false
        self.tabBarController?.navigationController?.navigationBar.isHidden = true
        self.tabBarController?.tabBar.isHidden = true
        self.changeAddressButton.layer.addBasicShadow(cornerRadius: 15)
        self.changeAddressButton.titleEdgeInsets = UIEdgeInsets(top: 0,left: 10,bottom: 0,right: 10)
        signInView.layer.addBasicShadow(cornerRadius: 10)
        setUpView()
 
         
        let sessionId = defaults.object(forKey:"wk_token")
        let customerId = sharedPrefrence.object(forKey:"customer_id");
        whichApiToProcess = ""
        if customerId != nil{
            signInView.isHidden = false
            guestView.isHidden  = true
            navigationItem.rightBarButtonItem = nil
        }else{
            signInView.isHidden = true
            guestView.isHidden = false
            gpsBtn.isEnabled = true
            signInViewHeight.constant = 0;
            setUpGPS()
        }
        
        if(sessionId == nil){
            loginRequest();
        }
        else{
            callingHttppApi();
        }
        self.mainView.isHidden = true
        addingDataToView()
        applyColor(txtFields: [
            firstNametextField,
            lastNameTextfield,
            emailAddresstextField,
            telephoneTextFiel,
            faxTextField,
            companyTextField,
            street1Textfield,
            street2textField,
            citytextField,
            ziptextField,
            countryTextField,
            stateTextField
        ])
        //MARK: Analytic Event
        Analytics.logEvent(AnalyticsEventScreenView,
                           parameters: [AnalyticsParameterScreenName: "CheckoutBegin",
                                        AnalyticsParameterScreenClass: "BillingInformation.class"])
        Analytics.logEvent(AnalyticsEventBeginCheckout,
                           parameters: [ AnalyticsParameterItemID: self.defaults.object(forKey:"customer_id") ?? ""])
        Analytics.logEvent("BEGIN_CHECKOUT",
                           parameters:[ AnalyticsParameterItemID: self.defaults.object(forKey:"customer_id") ?? ""])
    }
    
    private func setUpView() {
        
        line1.backgroundColor = UIColor(named: "select")
        line2.backgroundColor = UIColor(named: "select")
        line3.backgroundColor = UIColor(named: "select")
        line4.backgroundColor = UIColor(named: "select")
        line5.backgroundColor = UIColor(named: "select")
        line6.backgroundColor = UIColor(named: "select")
        line7.backgroundColor = UIColor(named: "select")
        line8.backgroundColor = UIColor(named: "select")
        
        billingView.layer.borderWidth = 2.0
        billingView.layer.backgroundColor =  UIColor.white.cgColor
        billingView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        
        applyCorner(views: [
            billingView,
            shippingView,
            shipmentView,
            paymentView,
            reviewView,
            signInView
        ])
        
      
      
        
        continueButton.initializeBtn(with: "continue".localized)
    }
    
    fileprivate func applyCorner(views: [UIView]) {
        if views.isEmpty { return }
        for view in views {
            view.layer.cornerRadius = 10
            view.layer.masksToBounds = true
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
       
        billingView.layer.borderColor = Colors.ACCENT_COLOR.cgColor
    }
    
    private func setUpGPS() {
        locationManager = CLLocationManager()
        locationManager.requestAlwaysAuthorization()
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.delegate = self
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
    
    private func addingDataToView() {
        addressLabel.text = "address".localized
        firstNametextField.addReqPlaceHolder(of: "firstname".localized+" *")
        lastNameTextfield.addReqPlaceHolder(of: "lastname".localized+" *")
        faxTextField.addReqPlaceHolder(of: "fax".localized)
        companyTextField.addReqPlaceHolder(of: "companyname".localized)
        street1Textfield.addReqPlaceHolder(of: "street1".localized+" *")
        street2textField.addReqPlaceHolder(of: "street2".localized)
        citytextField.addReqPlaceHolder(of: "city".localized+" *")
        ziptextField.addReqPlaceHolder(of: "zip".localized+" *")
        countryTextField.addReqPlaceHolder(of: "country".localized+" *")
        stateTextField.addReqPlaceHolder(of: "state".localized+" *")
        emailAddresstextField.addReqPlaceHolder(of: "email".localized+" *")
        telephoneTextFiel.addReqPlaceHolder(of: "telephoneno".localized+" *")
        shipToThisLabel.text = "shiptothisaddress".localized
        billingAddressLabel.text = "billingaddress".localized
        changeAddressButton.setTitle("changeaddress".localized, for: .normal)
        billingLabel.text = "billingadd".localized
        shippingLabel.text = "shippingadd".localized
        paymentLabel.text = "payment".localized
        shipmentLabel.text = "shipment".localized
        reviewLabel.text = "reviews".localized
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "addresspicker") {
            let viewController:BillingAddressPicker = segue.destination as UIViewController as! BillingAddressPicker
            viewController.billingAddressViewModel = GlobalVariables.billingAddressViewModel
            viewController.addressID = self.addressId
            viewController.addressPickerDelegate = self
        }
    }
    
    // MARK:- IBActions
    @IBAction func ClickOnCountry(_ sender: UIFloatLabelTextField) {
        let thePicker = UIPickerView()
        thePicker.tag = 2000;
        countryTextField.inputView = thePicker
        thePicker.delegate = self
        
        if self.billingAddressViewModel.getCountryData.count > 0 {
            thePicker.selectRow(defaultCountryIndex, inComponent: 0, animated: false)
            self.pickerView(thePicker, didSelectRow: defaultCountryIndex, inComponent: 0)
        }
    }
    
    @IBAction func ClickOnState(_ sender: UIFloatLabelTextField) {
        let thePicker = UIPickerView()
        thePicker.tag = 3000;
        stateTextField.inputView = thePicker
        thePicker.delegate = self
    }
    
    @IBAction func ShipToThisAddressSwitch(_ sender: UISwitch) {
        if sender.isOn{
            billingShippingSameFlag = "1";
        }else{
            billingShippingSameFlag = "0";
        }
    }
    
    @IBAction func gpsClicked(_ sender: Any) {
        var flag = 1;
        if CLLocationManager.locationServicesEnabled() {
            switch CLLocationManager.authorizationStatus() {
            case .notDetermined:
                flag = 0
            case .restricted:
                flag = 0
            case .denied:
                flag = 0
            case .authorizedAlways:
                flag = 1
            case .authorizedWhenInUse:
                flag = 1
            @unknown default:
                break
            }
        }
        if flag == 1{
            if (CLLocationManager.locationServicesEnabled()) {
                locationManager.startUpdatingLocation()
            }
        }else {
            NetworkManager.sharedInstance.dismissLoader()
            
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: "locationpermission".localized, preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "open"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                    return
                }
                
                if UIApplication.shared.canOpenURL(settingsUrl) {
                    if #available(iOS 10.0, *) {
                        UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                            // Checking for setting is opened or not
                            print("Setting is opened: \(success)")
                        })
                    } else {
                        // Fallback on earlier versions
                    }
                }
            })
            let noBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
            })
            AC.addAction(okBtn)
            AC.addAction(noBtn)
            self.present(AC, animated: true, completion: { })
        }
    }
    
    @IBAction func ChangeAddressClick(_ sender: UIButton) {
        self.performSegue(withIdentifier: "addresspicker", sender: self)
    }
    
    @IBAction func continueClick(_ sender: UIButton) {
        let customerId = sharedPrefrence.object(forKey:"customer_id");
        if customerId != nil{
            self.tabBarController?.tabBar.items?[1].isEnabled = true
            GlobalVariables.CurrentIndex = 2;
            whichApiToProcess = "shippingAddress"
            if self.addressId == ""{
                let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message:NetworkManager.sharedInstance.language(key: "youdonthaveaddress") , preferredStyle: .alert)
                let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                })
                AC.addAction(okBtn)
                self.present(AC, animated: true, completion: {  })
            }else{
                callingHttppApi()
            }
        }else{
            var isValid:Int = 0
            var errorMessage = NetworkManager.sharedInstance.language(key: "pleaseenter")+" ";
            if firstNametextField.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "firstname");
                firstNametextField.becomeFirstResponder()
            }else if lastNameTextfield.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "lastname");
                lastNameTextfield.becomeFirstResponder()
            }else if emailAddresstextField.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "email");
                emailAddresstextField.becomeFirstResponder()
            }else if !emailAddresstextField.text!.isValidEmail(){
                isValid = 1;
                errorMessage = NetworkManager.sharedInstance.language(key:"invalidemail");
                emailAddresstextField.becomeFirstResponder()
            }
            else if telephoneTextFiel.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "telephoneno");
                telephoneTextFiel.becomeFirstResponder()
            }else if street1Textfield.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "street1");
                street1Textfield.becomeFirstResponder()
            }else if citytextField.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "city");
                citytextField.becomeFirstResponder()
            }else if ziptextField.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "zip");
                ziptextField.becomeFirstResponder()
            }else if countryTextField.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "country");
                countryTextField.becomeFirstResponder()
            }else if stateTextField.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "state");
                stateTextField.becomeFirstResponder()
            }
            if isValid == 1{
                NetworkManager.sharedInstance.showErrorSnackBar(msg: errorMessage)
            }else{
                whichApiToProcess = "saveguest";
                callingHttppApi()
            }
        }
    }
    
    
    @IBAction func CloseController(_ sender: UIBarButtonItem) {
        GlobalVariables.proceedToCheckOut = false
        self.dismiss(animated: true)
    }
    
    func selectBillingAddress(data:Bool,addressId:String,address:String,postalCode:String,addressWithoutSpace:String,city:String){
        self.addressId = addressId
        billingAddress.text = address
        
        MyCart.tabbyData.address = addressWithoutSpace
        MyCart.tabbyData.postalCode = postalCode
        MyCart.tabbyData.city = city
        
        signInViewHeight.constant = (billingAddress.text?.height(withConstrainedWidth: SCREEN_WIDTH - 40, font: UIFont.systemFont(ofSize: 15)))! + 70
    }
    
    //MARK:- Network Methods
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
                self.activityIndicator.stopAnimating()
                self.loginRequest();
            }
        }
    }
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        self.activityIndicator.startAnimating()
        let customerId = self.defaults.object(forKey:"customer_id");
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        
        if whichApiToProcess == "shippingAddress"{
            if customerId != nil{
                requstParams["function"] = "shippingAddress"
                requstParams["address_id"] = self.addressId
                requstParams["payment_address"] = "existing"
            }
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    }else{
                        self.view.isUserInteractionEnabled = true
                        self.activityIndicator.stopAnimating()
                        self.shippingAddressViewModel = ShippingAddressViewModel(data:JSON(responseObject as! NSDictionary))
                        GlobalVariables.shippingAddressViewModel = self.shippingAddressViewModel
                        if self.billingAddressViewModel.isShippingRequired == 0{
                            self.paymentMethodViewModel = PaymentMethodViewModel(data:JSON(responseObject as! NSDictionary))
                        }
                        self.doFurtherWork()
                    }
                }else if success == 2{
                    self.activityIndicator.stopAnimating()
                    self.callingHttppApi();
                }
            }
        }else if whichApiToProcess == "saveguest"{
            requstParams["function"] = "saveGuest"
            requstParams["address_id"] = ""
            requstParams["shipping_address"] = self.billingShippingSameFlag
            requstParams["email"] = self.emailAddresstextField.text
            requstParams["telephone"] = self.telephoneTextFiel.text
            requstParams["fax"] = self.faxTextField.text
            requstParams["firstname"] = self.firstNametextField.text
            requstParams["lastname"] = self.lastNameTextfield.text
            requstParams["company"] = self.companyTextField.text
            requstParams["address_1"] = self.street1Textfield.text
            requstParams["address_2"] = self.street2textField.text
            requstParams["city"] = self.citytextField.text
            requstParams["zone_id"] = self.zoneId
            requstParams["postcode"] = self.ziptextField.text
            requstParams["country_id"] = self.countryId
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    }else{
                        self.view.isUserInteractionEnabled = true
                        self.activityIndicator.stopAnimating()
                        if self.billingShippingSameFlag == "1"{
                            self.shipmentMethodViewModel = ShipmentMethodViewModel(data:JSON(responseObject as! NSDictionary))
                        }else{
                            self.shippingAddressViewModel = ShippingAddressViewModel(data:JSON(responseObject as! NSDictionary))
                        }
                        self.doFurtherWork()
                    }
                }else if success == 2{
                    self.activityIndicator.stopAnimating()
                    self.callingHttppApi();
                }
            }
        }
        else{
            if customerId != nil{
                requstParams["function"] = "paymentAddress"
            }else{
                requstParams["function"] = "guest"
            }
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    }else{
                        self.view.isUserInteractionEnabled = true
                        self.activityIndicator.stopAnimating()
                        self.mainView.isHidden = false
                        let responseData =  JSON(responseObject as! NSDictionary)
                        
                        if responseData["error"].intValue == 1{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: "somethingwentwrongpleasetryagain".localized)
                            GlobalVariables.proceedToCheckOut = false
                            self.dismiss(animated: true)
                        }else{
                            self.billingAddressViewModel = BillingAddressViewModel(data:responseData)
                            GlobalVariables.billingAddressViewModel = self.billingAddressViewModel
                            self.doFurtherWork()
                            NetworkManager.sharedInstance.ApplyPulseAnimation(parentView: self.view1, childView: self.billingView)
                        }
                    }
                }else if success == 2{
                    self.activityIndicator.stopAnimating()
                    self.callingHttppApi();
                }
            }
        }
    }
    
    func doFurtherWork(){
        if whichApiToProcess == "shippingAddress"{
            if self.billingAddressViewModel.isShippingRequired == 1{
                GlobalVariables.CurrentIndex = 2;
                self.tabBarController!.selectedIndex = 1
            }else{
                GlobalVariables.CurrentIndex = 4;
                self.tabBarController!.selectedIndex = 3
            }
        }else if self.whichApiToProcess == "saveguest"{
            if self.billingShippingSameFlag == "1"{
                GlobalVariables.ExecuteShippingAddress = false
                self.tabBarController?.tabBar.items?[1].isEnabled = true
                self.tabBarController?.tabBar.items?[2].isEnabled = true
                self.tabBarController!.selectedIndex = 2
            }else{
                self.tabBarController?.tabBar.items?[1].isEnabled = true
                GlobalVariables.CurrentIndex = 2;
                self.tabBarController!.selectedIndex = 1
            }
        }
        else{
            let customerId = sharedPrefrence.object(forKey:"customer_id");
            if customerId != nil{
                if self.billingAddressViewModel.getBillingAddressData.count > 0{
                    let indx = self.billingAddressViewModel.defaultSelectedIndex > self.billingAddressViewModel.getBillingAddressData.count ? 0 : self.billingAddressViewModel.defaultSelectedIndex
                    billingAddress.text = self.billingAddressViewModel.getBillingAddressData[indx].addressData
                    addressId = self.billingAddressViewModel.getBillingAddressData[indx].addressId
                   
                    MyCart.tabbyData.clientName = self.billingAddressViewModel.getBillingAddressData[indx].clientName
                    MyCart.tabbyData.city = self.billingAddressViewModel.getBillingAddressData[indx].city
                    MyCart.tabbyData.address = self.billingAddressViewModel.getBillingAddressData[indx].addressWithoutSpace ?? ""
                    MyCart.tabbyData.postalCode = self.billingAddressViewModel.getBillingAddressData[indx].postcode ?? ""
                }else{
                    addressId = ""
                    billingAddress.text = NetworkManager.sharedInstance.language(key: "youdonthaveaddress");
                }
                signInViewHeight.constant = (billingAddress.text?.height(withConstrainedWidth: SCREEN_WIDTH - 40, font: UIFont.systemFont(ofSize: 15)))! + 70
            }else{
                let defaultCountryID = billingAddressViewModel.countryID
                var pos = -1;
                var i = 0
                
                for data in self.billingAddressViewModel.billingCountryData{
                    if data.countryId == defaultCountryID{
                        pos = i
                        defaultCountryIndex = i;
                        break;
                    }
                    i = i+1
                }
                
                if pos != -1{
                    countryTextField.text = billingAddressViewModel.getCountryData[pos].countryName
                    countryId = billingAddressViewModel.getCountryData[pos].countryId
                    stateArray = billingAddressViewModel.getCountryData[pos].zoneArr! as NSArray
                    if stateArray.count>0{
                        let dict = stateArray.object(at: 0) as! NSDictionary;
                        stateTextField.text = dict.object(forKey: "name") as? String
                        zoneId = (dict.object(forKey: "zone_id") as? String)!
                    }
                }
            }
        }
    }
}

// MARK:- Picker View Methods
extension BillingInformation: UIPickerViewDelegate,UIPickerViewDataSource  {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if(pickerView.tag == 2000){
            return self.billingAddressViewModel.getCountryData.count;
        }
        else if(pickerView.tag == 3000){
            return stateArray.count;
        }else {
            return 0
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 2000{
            return billingAddressViewModel.getCountryData[row].countryName
        }else if pickerView.tag == 3000{
            let dict = stateArray.object(at: row) as! NSDictionary;
            return dict.object(forKey: "name") as? String
        }
        else {
            return ""
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
        if(pickerView.tag == 2000){
            countryTextField.text = billingAddressViewModel.getCountryData[row].countryName
            countryId = billingAddressViewModel.getCountryData[row].countryId
            stateArray = billingAddressViewModel.getCountryData[row].zoneArr! as NSArray
            defaultCountryIndex = row
            if stateArray.count>0{
                let dict = stateArray.object(at: 0) as! NSDictionary;
                stateTextField.text = dict.object(forKey: "name") as? String
                zoneId = (dict.object(forKey: "zone_id") as? String)!
            }
        }else if (pickerView.tag == 3000){
            if stateArray.count>0{
                let dict = stateArray.object(at: row) as! NSDictionary;
                stateTextField.text = dict.object(forKey: "name") as? String
                zoneId = (dict.object(forKey: "zone_id") as? String)!
            }
        }
    }
}

//MARK:- Location Methods
extension BillingInformation: CLLocationManagerDelegate{
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let locationArray = locations as NSArray
        let locationObj = locationArray.lastObject as! CLLocation
        //var coordinator = locationObj.coordinate
        let geocoder = CLGeocoder()
        
        geocoder.reverseGeocodeLocation(locationObj, completionHandler: {(placemarks, error)->Void in
            var placemark:CLPlacemark!
            
            if error == nil && (placemarks?.count)! > 0 {
                placemark = placemarks?[0]
                self.citytextField.text = placemark.locality
                self.street1Textfield.text = placemark.subLocality
                self.stateTextField.text = placemark.administrativeArea
                self.ziptextField.text = placemark.postalCode
                self.countryTextField.text = placemark.country
                
                let countryName = placemark.country
                
                for i in 0..<self.billingAddressViewModel.getCountryData.count{
                    if  countryName ==  self.billingAddressViewModel.getCountryData[i].countryName{
                        self.countryId = self.billingAddressViewModel.getCountryData[i].countryId
                        self.stateArray = self.billingAddressViewModel.getCountryData[i].zoneArr! as NSArray
                        break;
                    }
                }
                
                for i in 0..<self.stateArray.count{
                    let dict = self.stateArray.object(at: i) as! NSDictionary;
                    if  self.stateTextField.text == dict.object(forKey: "name") as? String{
                        self.zoneId = (dict.object(forKey: "zone_id") as? String)!
                        break;
                    }else{
                        self.stateTextField.text = ""
                        self.zoneId = ""
                    }
                }
            }
        })
        
        locationManager.stopUpdatingLocation()
    }
}
