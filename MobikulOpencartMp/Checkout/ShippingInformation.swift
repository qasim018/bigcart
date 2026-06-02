//
//  ShippingInformation.swift
//  OpenCartMpV3
//
//  Created by kunal on 20/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//



@objc protocol ShippingAddressPickerDelegate: AnyObject {
    func selectShippingAddress(data:Bool,addressId:String,address:String)
    
}


import UIKit
import CoreLocation

class ShippingInformation: UIViewController,ShippingAddressPickerDelegate{
    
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
    
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var view3: UIView!
    @IBOutlet weak var view4: UIView!
    @IBOutlet weak var view5: UIView!
    
    @IBOutlet weak var continueButton: UIButton!
    
    @IBOutlet weak var shippingAddress: UILabel!
    @IBOutlet weak var shippingAddressLabel: UILabel!
    @IBOutlet weak var changeAddressButton: UIButton!
    @IBOutlet weak var signInViewHeight: NSLayoutConstraint!
    @IBOutlet weak var signInView: UIView!
    
    @IBOutlet weak var guestView: UIView!
    @IBOutlet weak var firstNametextField: UIFloatLabelTextField!
    @IBOutlet weak var lastNameTextfield: UIFloatLabelTextField!
    @IBOutlet weak var companyTextField: UIFloatLabelTextField!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var street1Textfield: UIFloatLabelTextField!
    @IBOutlet weak var street2textField: UIFloatLabelTextField!
    @IBOutlet weak var citytextField: UIFloatLabelTextField!
    @IBOutlet weak var ziptextField: UIFloatLabelTextField!
    @IBOutlet weak var countryTextField: UIFloatLabelTextField!
    @IBOutlet weak var stateTextField: UIFloatLabelTextField!
    
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var gpsBtn: UIBarButtonItem!
    
    //MARK:- Properties
    
    var whichApiToProcess = ""
    let defaults = UserDefaults.standard;
    var shippingId:String = ""
    var shippingAddressViewModel:ShippingAddressViewModel!
    var shipmentMethodViewModel:ShipmentMethodViewModel!
    var billingAddressViewModel:BillingAddressViewModel!
    var stateArray:NSArray = []
    var countryId:String  = ""
    var zoneId:String = ""
    var billingShippingSameFlag = "0";
    var isPulse:Bool = false
    var locationManager:CLLocationManager!
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpView()
        //
        self.continueButton.layer.addBasicShadow(cornerRadius: 15 )
        self.changeAddressButton.layer.addBasicShadow(cornerRadius: 15)
        self.changeAddressButton.titleEdgeInsets = UIEdgeInsets(top: 0,left: 10,bottom: 0,right: 10)
        self.signInView.layer.addBasicShadow(cornerRadius: 10 )
        //
        
        
        let customerId = sharedPrefrence.object(forKey:"customer_id");
        
        let billingNavigationController = self.tabBarController?.viewControllers?[0]
        let nav = billingNavigationController as! UINavigationController;
        let billingViewController = nav.viewControllers[0] as! BillingInformation
        shippingAddressViewModel = billingViewController.shippingAddressViewModel
        
        if customerId != nil {
            signInView.isHidden = false
            guestView.isHidden  = true
            navigationItem.rightBarButtonItem = nil
            if self.shippingAddressViewModel.getShippingAddressData.count > 0 {
                let indx = self.shippingAddressViewModel.defaultSelectedIndex > self.shippingAddressViewModel.getShippingAddressData.count ? 0 : self.shippingAddressViewModel.defaultSelectedIndex
                shippingAddress.text = self.shippingAddressViewModel.getShippingAddressData[indx].addressData
                shippingId = self.shippingAddressViewModel.getShippingAddressData[indx].addressId
            }
            signInViewHeight.constant = (shippingAddress.text?.height(withConstrainedWidth: SCREEN_WIDTH - 40, font: UIFont.systemFont(ofSize: 15)))! + 70
        }else{
            signInView.isHidden = true;
            guestView.isHidden = false
            gpsBtn.isEnabled = true
            signInViewHeight.constant = 0;
            setUpGPS()
        }
        
        self.navigationItem.title = "shippingaddress".localized
        addingDataToView()
        applyColor(txtFields: [
            firstNametextField,
            lastNameTextfield,
            companyTextField,
            street1Textfield,
            street2textField,
            citytextField,
            ziptextField,
            countryTextField,
            stateTextField
        ])
        isPulse = false
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        if !isPulse{
            NetworkManager.sharedInstance.ApplyPulseAnimation(parentView: self.view2, childView: self.shippingView)
            isPulse = true
        }
    }
    
    private func setUpView() {
        line1.backgroundColor = UIColor(named: "select")
        line2.backgroundColor =  UIColor(named: "select")
        line3.backgroundColor =  UIColor(named: "select")
        line4.backgroundColor =  UIColor(named: "select")
        line5.backgroundColor =  UIColor(named: "select")
        line6.backgroundColor =  UIColor(named: "select")
        line7.backgroundColor =  UIColor(named: "select")
        line8.backgroundColor =  UIColor(named: "select")
        
        
        billingView.layer.borderWidth = 2.0
        billingView.layer.backgroundColor =  UIColor(named: "MainColor")?.cgColor
        billingView.layer.borderColor =  UIColor(named: "MainColor")?.cgColor
        
        shippingView.layer.borderWidth = 2.0
        shippingView.layer.backgroundColor =  UIColor.white.cgColor
        shippingView.layer.borderColor =  UIColor(named: "MainColor")?.cgColor
        
        applyCorner(views: [
            billingView,
            shippingView,
            shipmentView,
            paymentView,
            reviewView,
            signInView
        ])
        
        signInView.layer.addBasicShadow(cornerRadius: 10)
      
        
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
        shippingView.layer.borderColor = Colors.ACCENT_COLOR.cgColor
        billingView.layer.backgroundColor = Colors.ACCENT_COLOR.cgColor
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
        shippingAddressLabel.text = "shippingaddress".localized
        changeAddressButton.setTitle("changeaddress".localized, for: .normal)
        billingLabel.text = "billingadd".localized
        shippingLabel.text = "shippingadd".localized
        paymentLabel.text = "payment".localized
        shipmentLabel.text = "shipment".localized
        reviewLabel.text = "reviews".localized
        addressLabel.text = "address".localized
        
        firstNametextField.addReqPlaceHolder(of: "firstname".localized+" *")
        lastNameTextfield.addReqPlaceHolder(of: "lastname".localized+" *")
        companyTextField.addReqPlaceHolder(of: "companyname".localized)
        street1Textfield.addReqPlaceHolder(of: "street1".localized+" *")
        street2textField.addReqPlaceHolder(of: "street2".localized)
        citytextField.addReqPlaceHolder(of: "city".localized+" *")
        ziptextField.addReqPlaceHolder(of: "zip".localized+" *")
        countryTextField.addReqPlaceHolder(of: "country".localized+" *")
        stateTextField.addReqPlaceHolder(of: "state".localized+" *")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        let billingNavigationController = self.tabBarController?.viewControllers?[0]
        let navBilling = billingNavigationController as! UINavigationController;
        let billingViewController = navBilling.viewControllers[0] as! BillingInformation
        
        let customerId = sharedPrefrence.object(forKey:"customer_id");
        if customerId == nil{
            if billingViewController.billingShippingSameFlag == "1"{
                billingAddressViewModel = billingViewController.billingAddressViewModel;
                billingShippingSameFlag = "1";
                if GlobalVariables.ExecuteShippingAddress == false{
                    firstNametextField.text = billingViewController.firstNametextField.text
                    lastNameTextfield.text = billingViewController.lastNameTextfield.text
                    companyTextField.text = billingViewController.companyTextField.text
                    street1Textfield.text = billingViewController.street1Textfield.text
                    street2textField.text = billingViewController.street2textField.text
                    citytextField.text = billingViewController.citytextField.text
                    ziptextField.text = billingViewController.ziptextField.text
                    countryTextField.text = billingViewController.countryTextField.text
                    stateTextField.text = billingViewController.stateTextField.text
                    countryId = billingViewController.countryId
                    zoneId = billingViewController.zoneId
                    GlobalVariables.ExecuteShippingAddress = true;
                }
            } else {
                let billingNavigationController = self.tabBarController?.viewControllers?[0]
                let nav = billingNavigationController as! UINavigationController;
                let billingViewController = nav.viewControllers[0] as! BillingInformation
                shippingAddressViewModel = billingViewController.shippingAddressViewModel;
            }
        }
    }
    
    //MARK:- IBActions
    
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
    
    @IBAction func billingClick(_ sender: UITapGestureRecognizer) {
        self.tabBarController!.selectedIndex = 0
    }
    
    @IBAction func closeController(_ sender: UIBarButtonItem) {
        GlobalVariables.proceedToCheckOut = false
        self.dismiss(animated: true)
    }
    
    @IBAction func CountryClick(_ sender: UIFloatLabelTextField) {
        let thePicker = UIPickerView()
        thePicker.tag = 2000;
        countryTextField.inputView = thePicker
        thePicker.delegate = self
    }
    
    @IBAction func StsteClick(_ sender: UIFloatLabelTextField) {
        let thePicker = UIPickerView()
        thePicker.tag = 3000;
        stateTextField.inputView = thePicker
        thePicker.delegate = self
    }
    
    @IBAction func continueClick(_ sender: UIButton) {
        let customerId = sharedPrefrence.object(forKey:"customer_id");
        if customerId != nil{
            whichApiToProcess = "shippingmethod"
            callingHttppApi()
        }else{
            var isValid:Int = 0
            var errorMessage = NetworkManager.sharedInstance.language(key: "pleaseenter") + " "
            if firstNametextField.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "firstname");
                firstNametextField.becomeFirstResponder()
            }else if lastNameTextfield.text == ""{
                isValid = 1;
                errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "lastname");
                lastNameTextfield.becomeFirstResponder()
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
                whichApiToProcess = "";
                callingHttppApi()
            }
        }
    }
    
    @IBAction func ChangeAddressClick(_ sender: UIButton) {
        self.performSegue(withIdentifier: "addresspicker", sender: self)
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
        
        if whichApiToProcess == "shippingmethod"{
            if customerId != nil{
                requstParams["function"] = "shippingMethod"
                requstParams["address_id"] = self.shippingId
                requstParams["shipping_address"] = "existing"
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
                        self.shipmentMethodViewModel = ShipmentMethodViewModel(data:JSON(responseObject as! NSDictionary))
                        self.doFurtherWork()
                    }
                }else if success == 2{
                    self.activityIndicator.stopAnimating()
                    self.callingHttppApi();
                }
            }
        }else{
            requstParams["function"] = "saveGuestShipping"
            requstParams["address_id"] = ""
            //requstParams["shipping_address"] = ""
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
                        self.shipmentMethodViewModel = ShipmentMethodViewModel(data:JSON(responseObject as! NSDictionary))
                        self.doFurtherWork()
                    }
                }else if success == 2{
                    self.activityIndicator.stopAnimating()
                    self.callingHttppApi();
                }
            }
        }
    }
    
    func doFurtherWork(){
        self.tabBarController?.tabBar.items?[2].isEnabled = true
        GlobalVariables.CurrentIndex = 3;
        self.tabBarController!.selectedIndex = 2
    }
    
    func selectShippingAddress(data:Bool,addressId:String,address:String){
        self.shippingId = addressId
        shippingAddress.text = address
        signInViewHeight.constant = (shippingAddress.text?.height(withConstrainedWidth: SCREEN_WIDTH - 40, font: UIFont.systemFont(ofSize: 15)))! + 70
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "addresspicker") {
            let viewController:ShippingAddressPicker = segue.destination as UIViewController as! ShippingAddressPicker
            viewController.shippingAddressViewModel = GlobalVariables.shippingAddressViewModel
            viewController.shippingId = self.shippingId
            viewController.addressPickerDelegate = self
        }
    }
    
}

//MARK:- UIPickerView Methods
extension ShippingInformation: UIPickerViewDelegate,UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if(pickerView.tag == 2000){
            if billingShippingSameFlag == "1"{
                return self.billingAddressViewModel.getCountryData.count
            }else{
                return self.shippingAddressViewModel.getCountryData.count;
            }
        }
        else if(pickerView.tag == 3000){
            return stateArray.count;
        }else{
            return shippingAddressViewModel.getShippingAddressData.count
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 2000{
            if billingShippingSameFlag == "1"{
                return billingAddressViewModel.getCountryData[row].countryName
            }
            else{
                return shippingAddressViewModel.getCountryData[row].countryName
                
            }
        }
        else if pickerView.tag == 3000{
            let dict = stateArray.object(at: row) as! NSDictionary;
            return dict.object(forKey: "name") as? String
        }else{
            pickerView.subviews[1].backgroundColor = UIColor.black
            pickerView.subviews[2].backgroundColor = UIColor.black
            return  shippingAddressViewModel.getShippingAddressData[row].addressData
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
        if(pickerView.tag == 2000){
            if billingShippingSameFlag == "1"{
                countryTextField.text = billingAddressViewModel.getCountryData[row].countryName
                countryId = billingAddressViewModel.getCountryData[row].countryId
                stateArray = billingAddressViewModel.getCountryData[row].zoneArr! as NSArray
                if stateArray.count>0{
                    let dict = stateArray.object(at: 0) as! NSDictionary;
                    stateTextField.text = dict.object(forKey: "name") as? String
                    zoneId = (dict.object(forKey: "zone_id") as? String)!
                }
            }
            else{
                countryTextField.text = shippingAddressViewModel.getCountryData[row].countryName
                countryId = shippingAddressViewModel.getCountryData[row].countryId
                stateArray = shippingAddressViewModel.getCountryData[row].zoneArr! as NSArray
                if stateArray.count>0{
                    let dict = stateArray.object(at: 0) as! NSDictionary;
                    stateTextField.text = dict.object(forKey: "name") as? String
                    zoneId = (dict.object(forKey: "zone_id") as? String)!
                }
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
extension ShippingInformation: CLLocationManagerDelegate{
    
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
                
                for i in 0..<self.shippingAddressViewModel.getCountryData.count{
                    if  countryName ==  self.shippingAddressViewModel.getCountryData[i].countryName{
                        self.countryId = self.shippingAddressViewModel.getCountryData[i].countryId
                        self.stateArray = self.shippingAddressViewModel.getCountryData[i].zoneArr! as NSArray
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
