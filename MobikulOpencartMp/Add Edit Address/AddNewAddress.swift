//
//  AddNewAddress.swift
//  OpenCartApplication
//
//  Created by shobhit on 23/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

@objc protocol NewAddressAddHandlerDelegate: AnyObject {
    func newAddAddreressSuccess(data:Bool)
}

import UIKit
import CoreLocation
import MaterialComponents

class AddNewAddress: UIViewController, sendDataBackDelegate {
    func finishPassing(location: String, lat: Double, lng: Double, postalCode: String, country: String, state: String, city: String) {
        
        print("google maps back with")
        print(location)
        print(lat)
        print(lng)
        address1TextField.text = location
        countryTextField.text = country
        zipTextField.text = postalCode
        stateTextField.text = state
        cityTextField.text = city
    }
    
 
    
   
    
    
    //MARK:- @IBOutlets
    @IBOutlet weak var saveAddressBtn: UIButton!
    @IBOutlet weak var firstNameTextField: MDCOutlinedTextField!
    @IBOutlet weak var lastNameTextField: MDCOutlinedTextField!
    @IBOutlet weak var companyTextField: MDCOutlinedTextField!
    @IBOutlet weak var address1TextField: MDCOutlinedTextField!
    @IBOutlet weak var address2TextField: MDCOutlinedTextField!
    @IBOutlet weak var cityTextField: MDCOutlinedTextField!
    @IBOutlet weak var zipTextField: MDCOutlinedTextField!
    @IBOutlet weak var countryTextField: MDCOutlinedTextField!
    @IBOutlet weak var stateTextField: MDCOutlinedTextField!
    @IBOutlet weak var defaultAddressSwitch: UISwitch!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var defaultAddress: UILabel!
    @IBOutlet weak var labelTitle: UILabel!
   // @IBOutlet weak var addressLabel: UILabel!
    //@IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    //MARK:- Properties
    var defaultAddressStr = false
    var locationManager:CLLocationManager!
    var addNewAddressViewModel:AddNewAddressViewModel!
    var stateArray = [AddNewAddressModel.Zone]()
    var countryId:String = ""
    var zoneId:String = ""
    let defaults = UserDefaults.standard;
    var receivedStrFromAddressBook : String = ""
    var receivedAddressId : String = ""
    var addNewAddress:Bool = true
    var keyBoardFlag:Int = 1;
    var whichApiToProcess:String = "";
    var newAddressDelegate:NewAddressAddHandlerDelegate?
    var viaCheckout = false
    var defaultCountryIndex:Int = 0
    
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationController?.isNavigationBarHidden = false
        title = addNewAddress ? "addnewaddress".localized : "editaddress".localized
        
        labelTitle.text = addNewAddress ? "addnewaddress".localized : "editaddress".localized
        
        countryTextField.delegate = self
        stateTextField.delegate = self
        
        callingHttppApi()
        firstNameTextField.label.text = "firstname".localized + " *"
        lastNameTextField.label.text =  "lastname".localized + " *"
        companyTextField.label.text = "companyname".localized
        address1TextField.label.text = "street1".localized + " *"
        address2TextField.label.text = "street2".localized
        cityTextField.label.text = "city".localized + " *"
        zipTextField.label.text = "zip".localized + " *"
        countryTextField.label.text = "country".localized + " *"
        stateTextField.label.text = "state".localized + " *"
        
        firstNameTextField.applyAlingment()
        lastNameTextField.applyAlingment()
        companyTextField.applyAlingment()
        address1TextField.applyAlingment()
        address2TextField.applyAlingment()
        cityTextField.applyAlingment()
        zipTextField.applyAlingment()
        countryTextField.applyAlingment()
        stateTextField.applyAlingment()
        
       // firstNameTextField.addReqPlaceHolder(of: "firstname".localized + " *")
      //  lastNameTextField.addReqPlaceHolder(of: "lastname".localized + " *")
      //  companyTextField.addReqPlaceHolder(of: "companyname".localized)
       // address1TextField.addReqPlaceHolder(of: "street1".localized + " *")
      //  address2TextField.addReqPlaceHolder(of: "street2".localized)
      //  cityTextField.addReqPlaceHolder(of: "city".localized + " *")
     //   zipTextField.addReqPlaceHolder(of: "zip".localized + " *")
      //  countryTextField.addReqPlaceHolder(of: "country".localized + " *")
        //stateTextField.addReqPlaceHolder(of: "state".localized + " *")
        
        //defaultAddress.text = "defaultaddress".localized
       
        
        saveAddressBtn.initializeBtn(with: "save".localized)
        
//        applyColor(txtFields: [
//          //  firstNameTextField,
//            lastNameTextField,
//            companyTextField,
//            address1TextField,
//            address2TextField,
//            cityTextField,
//            zipTextField,
//            countryTextField,
//            stateTextField
//        ])
        
        locationManager = CLLocationManager()
        locationManager.requestAlwaysAuthorization()
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.delegate = self
    }
    
    fileprivate func applyColor(txtFields: [UIFloatLabelTextField]) {
        if txtFields.isEmpty { return }
        for txtField in txtFields {
            txtField.applyAlingment()
            txtField.tintColor = Colors.ACCENT_COLOR
            txtField.floatLabelActiveColor = Colors.ACCENT_COLOR
        }
    }
    
    //MARK:- @IBActions
    @IBAction func actionBack(_ sender: UIButton) {
        self.dismiss(animated: false)
    }
    
    
    
    @IBAction func gpsClick(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
     let vc = storyboard.instantiateViewController(withIdentifier: "SelectLocationViewController") as! SelectLocationViewController
 
        
        vc.delegate = self
        vc.modalPresentationStyle = .fullScreen
        self.present( vc , animated: true )
                                
      //  self.navigationController?.pushViewController(vc, animated: true)
        
        
        
//        var flag = 1
//        let manager = CLLocationManager()
//        switch manager.authorizationStatus {
//        case .notDetermined, .restricted, .denied:
//            flag = 0
//            
//            
//        case .authorizedAlways, .authorizedWhenInUse:
//            flag = 1
//            
//            
//        @unknown default:
//            break
          
       // }
        
        
        
//        if CLLocationManager.locationServicesEnabled() {
//            switch CLLocationManager.authorizationStatus() {
//            case .notDetermined, .restricted, .denied:
//                flag = 0
//            case .authorizedAlways, .authorizedWhenInUse:
//                flag = 1
//            @unknown default:
//                break
//            }
//        }
       // if flag == 1 {
//            if (CLLocationManager.locationServicesEnabled()) {
//                locationManager.startUpdatingLocation()
//            }
//        }else {
//            if viaCheckout {
//                activityIndicator.stopAnimating()
//            } else {
//                NetworkManager.sharedInstance.dismissLoader()
//            }
//            
//            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: "locationpermission".localized, preferredStyle: .alert)
//            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "open"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
//                guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
//                    return
//                }
//                
//                if UIApplication.shared.canOpenURL(settingsUrl) {
//                    if #available(iOS 10.0, *) {
//                        UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
//                            // Checking for setting is opened or not
//                            print("Setting is opened: \(success)")
//                        })
//                    } else {
//                        // Fallback on earlier versions
//                    }
//                }
//            })
//            let noBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
//            })
//            AC.addAction(okBtn)
//            AC.addAction(noBtn)
//            self.present(AC, animated: true, completion: { })
     //   }
    }
    
    @IBAction func defaultAddressSwitchAction(_ sender: UISwitch) {
        defaultAddressStr = sender.isOn
        
    }
    
    @IBAction func dismissKeyboard(_ sender: Any) {
        view.endEditing(true)
    }
    
    @IBAction func saveAddressAction(_ sender: UIButton) {
        if !firstNameTextField.isValid(name:"firstname".localized){
            firstNameTextField.becomeFirstResponder()
            return
        }else if !lastNameTextField.isValid(name:"lastname".localized){
            lastNameTextField.becomeFirstResponder()
            return
        }else if !address1TextField.isValid(name:"street1".localized){
            address1TextField.becomeFirstResponder()
            return
        }
        else if !cityTextField.isValid(name:"city".localized){
            cityTextField.becomeFirstResponder()
            return
        }else if !zipTextField.isValid(name:"zip".localized){
            zipTextField.becomeFirstResponder()
            return
        }else if !countryTextField.isValid(name:"country".localized){
            return
        }else if !stateTextField.isValid(name:"state".localized){
            return
        }
        
        whichApiToProcess = "saveaddress"
        callingHttppApi()
    }
    
    @IBAction func selectCountryClick(_ sender: UIFloatLabelTextField) {
        let thePicker = UIPickerView()
        thePicker.tag = 1000
        countryTextField.inputView = thePicker
        thePicker.delegate = self
        
        if self.addNewAddressViewModel.getCountryData.count > 0{
            thePicker.selectRow(defaultCountryIndex, inComponent: 0, animated: false)
            self.pickerView(thePicker, didSelectRow: defaultCountryIndex, inComponent: 0)
        }
    }
    
    @IBAction func selectStateClick(_ sender: UIFloatLabelTextField) {
        let thePicker = UIPickerView()
        thePicker.tag = 2000
        stateTextField.inputView = thePicker
        thePicker.delegate = self
    }
    
    //MARK: API Call
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        if self.viaCheckout {
         //   self.activityIndicator.startAnimating()
            NetworkManager.sharedInstance.showLoader(lotti: false )
        } else {
            NetworkManager.sharedInstance.showLoader(lotti: false )
        }
        let sessionId = self.defaults.object(forKey:"wk_token")
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId
        
        if  whichApiToProcess == "saveaddress"{
            
            if !addNewAddress{
                requstParams["address_id"] = receivedAddressId
            }
            requstParams["customer_id"]  = defaults.object(forKey: "customer_id") as! String
            requstParams["firstname"] = firstNameTextField.text
            requstParams["lastname"] = lastNameTextField.text
            requstParams["company"] = companyTextField.text
            requstParams["address_1"] = address1TextField.text
            requstParams["address_2"] = address2TextField.text
            requstParams["city"] = cityTextField.text
            requstParams["zone_id"] = zoneId
            requstParams["postcode"] = zipTextField.text
            requstParams["country_id"] = countryId
            requstParams["default"] = defaultAddressStr ? "1" : "0"
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/addAddress", cuurentView: self){success,responseObject in
                //"topAddressKey"
                UserDefaults.standard.setValue( "" , forKey: "topAddressKey")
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
              
                        if dict.object(forKey: "error") as! Int == 0{
                            let AC = UIAlertController(title: "", message:dict.object(forKey: "message") as? String, preferredStyle: .alert)
                            let okBtn = UIAlertAction(title: "ok".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                                if let delegate = self.newAddressDelegate{
                                    delegate.newAddAddreressSuccess(data:true)
                                }
                                self.navigationController?.popViewController(animated: true)
                            })
                            AC.addAction(okBtn)
                            self.parent?.present(AC, animated: true, completion: nil)
                        }
                    }
                }else if success == 2{
                    
                    NetworkManager.sharedInstance.dismissLoader()
                   
                    self.callingHttppApi()
                }
            }
        }else{
            if !addNewAddress{
                requstParams["address_id"] = receivedAddressId
            }
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/getAddress", cuurentView: self){success,responseObject in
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
                        if self.viaCheckout {
                         //   self.activityIndicator.stopAnimating()
                            NetworkManager.sharedInstance.dismissLoader()
                        } else {
                            NetworkManager.sharedInstance.dismissLoader()
                        }
                        self.addNewAddressViewModel = AddNewAddressViewModel(data: JSON(responseObject as! NSDictionary))
                        self.doFurtheProcessingWithResult()
                    }
                }else if success == 2{
                    if self.viaCheckout {
                       // self.activityIndicator.stopAnimating()
                        NetworkManager.sharedInstance.dismissLoader()
                    } else {
                        NetworkManager.sharedInstance.dismissLoader()
                    }
                    self.callingHttppApi()
                }
            }
        }
    }
    
    func doFurtheProcessingWithResult(){
        firstNameTextField.text = addNewAddressViewModel.getAddressReceiveModel.firstName
        lastNameTextField.text = addNewAddressViewModel.getAddressReceiveModel.lastName
        companyTextField.text = addNewAddressViewModel.getAddressReceiveModel.company
        address1TextField.text = addNewAddressViewModel.getAddressReceiveModel.address1
        address2TextField.text = addNewAddressViewModel.getAddressReceiveModel.address2
        cityTextField.text = addNewAddressViewModel.getAddressReceiveModel.city
        zipTextField.text = addNewAddressViewModel.getAddressReceiveModel.zip
        countryTextField.text = addNewAddressViewModel.getAddressReceiveModel.country
        stateTextField.text = addNewAddressViewModel.getAddressReceiveModel.zoneVal
        countryId = addNewAddressViewModel.getAddressReceiveModel.country_Id
        zoneId = addNewAddressViewModel.getAddressReceiveModel.zone_Id
        
        if !addNewAddress{
            for i in 0..<addNewAddressViewModel.getCountryData.count{
                let ID = addNewAddressViewModel.getCountryData[i].countryId
                if ID == countryId{
                    stateArray = addNewAddressViewModel.getCountryData[i].zone
                    defaultCountryIndex = i
                    break
                }
            }
        } else {
            if addNewAddressViewModel.getCountryData.count > 0{
                countryId = addNewAddressViewModel.addrerssReceiveModel.defaultCountryCode
                
                for i in 0..<addNewAddressViewModel.getCountryData.count{
                    
                    if addNewAddressViewModel.getCountryData[i].countryId == countryId{
                        defaultCountryIndex = i
                        countryTextField.text = addNewAddressViewModel.getCountryData[i].countryName
                        countryId = addNewAddressViewModel.getCountryData[i].countryId
                        stateArray = addNewAddressViewModel.getCountryData[i].zone
                        if stateArray.count > 0 {
                            stateTextField.text = stateArray[0].name
                            zoneId = stateArray[0].zone_id
                        }
                    }
                }
            }
            firstNameTextField.text = defaults.string(forKey: "firstname")
            lastNameTextField.text = defaults.string(forKey: "lastname")
        }
        
        defaultAddressStr = addNewAddressViewModel.getAddressReceiveModel.defaultAddString == 1
        defaultAddressSwitch.isOn = defaultAddressStr
    }
}

//MARK:- CLLocation Manager Methods
extension AddNewAddress: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let _ = addNewAddressViewModel else { return }
        let locationArray = locations as NSArray
        let locationObj = locationArray.lastObject as! CLLocation
        //var coordinator = locationObj.coordinate
        let geocoder = CLGeocoder()
        
        geocoder.reverseGeocodeLocation(locationObj, completionHandler: {(placemarks, error)->Void in
            var placemark:CLPlacemark!
            
            if error == nil && (placemarks?.count)! > 0 {
                placemark = placemarks?[0]
                self.cityTextField.text = placemark.locality
                self.address1TextField.text = placemark.subLocality
                self.stateTextField.text = placemark.administrativeArea
                self.zipTextField.text = placemark.postalCode
                self.countryTextField.text = placemark.country
                
                let countryName = placemark.country
                
                for i in 0..<self.addNewAddressViewModel.getCountryData.count{
                    if  countryName ==  self.addNewAddressViewModel.getCountryData[i].countryName{
                        self.countryId = self.addNewAddressViewModel.getCountryData[i].countryId
                        self.stateArray = self.addNewAddressViewModel.getCountryData[i].zone
                        break;
                    }
                }
                
                for state in self.stateArray {
                    if self.stateTextField.text == state.name {
                        self.zoneId = state.zone_id
                        break
                    } else {
                        self.stateTextField.text = ""
                        self.zoneId = ""
                    }
                }
            }
        })
        
        locationManager.stopUpdatingLocation()
    }
}

//MARK:- UIPickerView Methods
extension AddNewAddress: UIPickerViewDelegate, UIPickerViewDataSource{
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if(pickerView.tag == 1000){
            return self.addNewAddressViewModel.getCountryData.count;
        }
        if(pickerView.tag == 2000){
            return stateArray.count;
        }else{
            return 0
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 1000{
            return addNewAddressViewModel.getCountryData[row].countryName
        }else if pickerView.tag == 2000{
            return stateArray[row].name
        }else{
            return ""
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        switch pickerView.tag {
        case 1000:
            guard row < addNewAddressViewModel.getCountryData.count else {
                print("Country row out of bounds")
                return
            }
            
            let selectedCountry = addNewAddressViewModel.getCountryData[row]
            countryTextField.text = selectedCountry.countryName
            countryId = selectedCountry.countryId
            
            stateArray = selectedCountry.zone  // Safely unwrap zone array
            defaultCountryIndex = row
            
            if let firstState = stateArray.first {
                stateTextField.text = firstState.name
                zoneId = firstState.zone_id
            } 
            else {
                stateTextField.text = nil  // Clear state field if no zones available
            }
            
        case 2000:
            guard row < stateArray.count else {
                print("State row out of bounds")
                return
            }
            
            let selectedState = stateArray[row]
            stateTextField.text = selectedState.name
            zoneId = selectedState.zone_id
            
        default:
            print("Unknown picker tag: \(pickerView.tag)")
        }
    }

}

//MARK:- TextField Methods
extension AddNewAddress: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return false
    }
}
