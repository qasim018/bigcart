//
//  LoginWithNumberVC.swift
//  bigcart
//
//  Created by Muhammad Qasim on 28/12/2024.
//

import UIKit
import CountryPickerView
import MaterialComponents
import TransitionButton


class LoginWithNumberVC: UIViewController, CountryPickerViewDelegate, CountryPickerViewDataSource {
    
    @IBOutlet var textfieldNumber: MDCOutlinedTextField!
    @IBOutlet var labelCountryCode: UILabel!
    @IBOutlet var flagImageView: UIImageView!
    @IBOutlet var loginButton: TransitionButton!
    
    let countryPickerView = CountryPickerView()
    var signupUserFlow = false
    var number = ""
    var countryCode = ""
    var inputCaseContent = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Setup Country Picker
        countryPickerView.delegate = self
        countryPickerView.dataSource = self
        navigationController?.isNavigationBarHidden = false
        self.title  = "Login Using OTP"
        
        if signupUserFlow {
            self.title  = "Register Using OTP"
            loginButton.setTitle("Register", for: .normal)
        } else {
            self.title  = "Login Using OTP"
            loginButton.setTitle("login".localized, for: .normal)
        }
        
        
        // Set default country to Saudi Arabia
        if let saudiCountry = countryPickerView.getCountryByCode("SA") {
            updateUIWithCountry(saudiCountry)
        }
        
        loginButton.setTitle("login".localized, for: .normal)
        loginButton.setTitleColor(.white, for: .normal)
        loginButton.spinnerColor = Colors.PRIMARY_COLOR
        loginButton.layer.cornerRadius = 10
        loginButton.backgroundColor = Colors.ACCENT_COLOR
        
    }
    
    // Update the UI with the selected country
        private func updateUIWithCountry(_ country: Country) {
            flagImageView.image = country.flag
            labelCountryCode.text = country.phoneCode
            countryCode = "\(country.phoneCode)"
            //countryNameLabel.text = country.name
        }
    
    
    @IBAction func actionPickCountry(_ sender: UIButton) {
        countryPickerView.showCountriesList(from: self)
    }
    
    @IBAction func ActionLoginOTP(_ sender: UIButton) {
        
        let result = textfieldNumber.text?.isValidateMobileNumber
        
        if result?.isValid ?? false {
            callingHttppApi()
        } else {
            NetworkManager.sharedInstance.showErrorSnackBar(msg: result?.message ?? "")
        }
    }

    // CountryPickerView Delegate Method
    func countryPickerView(_ countryPickerView: CountryPickerView, didSelectCountry country: Country) {
        print("Selected Country: \(country.name), Code: \(country.phoneCode), Flag: \(country.flag)")
        updateUIWithCountry(country)
    }
    
    // Optional: Customize the appearance or order of countries
    func preferredCountries(in countryPickerView: CountryPickerView) -> [Country] {
        return [countryPickerView.getCountryByCode("SA")!]
    }

    func showOnlyPreferredSection(in countryPickerView: CountryPickerView) -> Bool {
        return false
    }

    func sectionTitleForPreferredCountries(in countryPickerView: CountryPickerView) -> String? {
        return "Preferred Countries"
    }
    
    func verifyRegisterationOTP() {
        
        let OTPVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "VerifyOTPVC") as! VerifyOTPVC
        OTPVC.modalPresentationStyle = .overCurrentContext
        OTPVC.otpVerificationCase = .verifynumberRegister
        OTPVC.inputContent = inputCaseContent
        self.navigationController?.pushViewController(OTPVC, animated: true)
        
    }

}

//MARK: Api calling
extension LoginWithNumberVC {
    
    func callingHttppApi(){
        
        DispatchQueue.main.async{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader()
            
            let phoneNumber = (self.countryCode) + (self.textfieldNumber.text ?? "")
            
            var requstParams = [String:Any]();
            requstParams["type"] = "otp_register_phone"
            requstParams["telephone"] = phoneNumber
            self.inputCaseContent = phoneNumber
            NetworkManager.sharedInstance.callingHttpRequestNew(params:requstParams, apiname:"request_otp_register", cuurentView: self){success,responseObject in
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
                            //                                self.defaults.set(resultDict["customer_id"].stringValue, forKey: "customer_id")
                            
                            
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg:resultDict["message"].stringValue)
                            self.verifyRegisterationOTP()
                            
//                            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "success"), message: resultDict["message"].stringValue, preferredStyle: .alert)
//                            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
//                                self.verifyRegisterationOTP()
//                            })
//                            AC.addAction(okBtn)
//                            self.present(AC, animated: true, completion: nil)
                        }
                    }
                } else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
        }
    }
    
}
