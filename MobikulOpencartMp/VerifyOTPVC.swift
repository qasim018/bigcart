//
//  VerifyOTPVC.swift
//  bigcart
//
//  Created by Muhammad Qasim on 28/12/2024.
//

import UIKit
import MaterialComponents
import TransitionButton
import FirebaseAnalytics


enum verifyOTPFor {
    case verifynumberRegister
    case verifyemailLogin
    case verifyEmailRegister
}

class VerifyOTPVC: UIViewController, UITextFieldDelegate {

    // Outlets
    @IBOutlet weak var textField1: MDCOutlinedTextField!
    @IBOutlet weak var textField2: MDCOutlinedTextField!
    @IBOutlet weak var textField3: MDCOutlinedTextField!
    @IBOutlet weak var textField4: MDCOutlinedTextField!
    @IBOutlet weak var textField5: MDCOutlinedTextField!
    @IBOutlet weak var textField6: MDCOutlinedTextField!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var submitButton: TransitionButton!

    // Properties
    var timer: Timer?
    var remainingTime = 120 // Timer starts at 2 minutes
    var otpVerificationCase : verifyOTPFor?
    var inputContent : String = ""
    let defaults = UserDefaults.standard
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Set delegates for text fields
        [textField1, textField2, textField3, textField4, textField5, textField6].forEach {
            $0?.delegate = self
            $0?.keyboardType = .numberPad
            $0?.textAlignment = .center
            $0?.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        }
        
        
        //submitButton.setTitle("login".localized, for: .normal)
        submitButton.setTitleColor(.white, for: .normal)
        submitButton.spinnerColor = Colors.PRIMARY_COLOR
        submitButton.layer.cornerRadius = 10
        submitButton.backgroundColor = Colors.ACCENT_COLOR
        
        

        startTimer()
        updateSubmitButtonState()
    }

    // Timer Logic
    func startTimer() {
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateTimerLabel), userInfo: nil, repeats: true)
    }
    
    
    @IBAction func ActionSubmit(_ sender: UIButton) {
        callingHttppApi()
    }

    @objc func updateTimerLabel() {
        if remainingTime > 0 {
            remainingTime -= 1
            timerLabel.text = formatTime(remainingTime)
        } else {
            timer?.invalidate()
            timerLabel.text = "00:00"
        }
    }

    func formatTime(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let seconds = seconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }


    // UITextFieldDelegate Methods
    @objc func textFieldDidChange(_ textField: UITextField) {
        guard let text = textField.text, text.count == 1 else {
            updateSubmitButtonState()
            return
        }

        switch textField {
        case textField1: textField2.becomeFirstResponder()
        case textField2: textField3.becomeFirstResponder()
        case textField3: textField4.becomeFirstResponder()
        case textField4: textField5.becomeFirstResponder()
        case textField5: textField6.becomeFirstResponder()
        case textField6:
            textField.resignFirstResponder()
        default: break
        }

        updateSubmitButtonState()
    }

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if string.isEmpty { // Handle backspace
            textField.text = "" // Clear the current field's content
            switch textField {
            case textField6: textField5.becomeFirstResponder()
            case textField5: textField4.becomeFirstResponder()
            case textField4: textField3.becomeFirstResponder()
            case textField3: textField2.becomeFirstResponder()
            case textField2: textField1.becomeFirstResponder()
            default: break
            }
        }

        updateSubmitButtonState()
        return true
    }

    // Enable/Disable Submit Button
    func updateSubmitButtonState() {
        let otpFields = [textField1, textField2, textField3, textField4, textField5, textField6]
        let isFilled = otpFields.allSatisfy { $0?.text?.count == 1 }
        submitButton.isEnabled = isFilled
        submitButton.backgroundColor = isFilled ? .black : .lightGray
    }
}
//MARK: Api calling
extension VerifyOTPVC {
    
    func callingHttppApi(){
        
        DispatchQueue.main.async{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader()
            
            let OTP = [
                self.textField1.text ?? "",
                self.textField2.text ?? "",
                self.textField3.text ?? "",
                self.textField4.text ?? "",
                self.textField5.text ?? "",
                self.textField6.text ?? ""
            ].joined()
            
            var requstParams = [String:Any]();
            var apiName = ""
            
            requstParams["input"] = self.inputContent
            
            if self.otpVerificationCase == .verifynumberRegister {
                
                apiName = "verify_registration_otp"
                requstParams["type"] = "otp_register_phone"
                requstParams["phone_otp"] = OTP
                
            } else if self.otpVerificationCase == .verifyemailLogin {
                
                apiName = "validate_otp_login"
                requstParams["otp"] = OTP
                
            } else if self.otpVerificationCase == .verifyEmailRegister {
                
                apiName = "verify_registration_otp"
                requstParams["type"] = "otp_register_email"
                requstParams["email_otp"] = OTP
            }
                        
            NetworkManager.sharedInstance.callingHttpRequestNew(params:requstParams, apiname:apiName, cuurentView: self){success,responseObject in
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
                        

                        if resultDict["success"].boolValue == false{
                            NetworkManager.sharedInstance.showErrorSnackBar(msg: resultDict["message"].stringValue)
                        } else {
                            
                            //TODO: VERIFY EMAIL LOGIN
                            
                            if self.otpVerificationCase == .verifyemailLogin || self.otpVerificationCase == .verifynumberRegister {
                                let dict = responseObject as! NSDictionary;
                                self.doFurtherProcessingWithResult(data: dict)
                            }
                            
//                            self.defaults.set(resultDict["data"]["customer_id"].stringValue, forKey: "customer_id")
//                            self.defaults.set(resultDict["data"]["partner_approve_required"].boolValue, forKey: "partner_approve_required")
//                            self.defaults.set(resultDict["data"]["approve_required"].boolValue, forKey: "approve_required")
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
        }
    }
    
    func doFurtherProcessingWithResult(data:AnyObject){
        self.view.isUserInteractionEnabled = true
        let resultDict = data as! NSDictionary
        let resultJson : JSON = JSON(resultDict)
        if resultJson["success"].boolValue == false {
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: resultJson["message"].stringValue, preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
//                self.loginButton.stopAnimation(animationStyle: .shake, completion:nil)
            })
            AC.addAction(okBtn)
            self.present(AC, animated: true, completion: nil)
        }else{
            NotificationCenter.default.post(name: Notification.Name(rawValue: "removewishlistdata"), object: self)
            NetworkManager.sharedInstance.dismissLoader()
            defaults.set(resultJson["data"]["customer_id"].stringValue, forKey: "customer_id")
            defaults.set(resultJson["data"]["email"].stringValue, forKey: "email")
            defaults.set(resultJson["data"]["firstname"].stringValue, forKey: "firstname")
            defaults.set(resultJson["data"]["image"].stringValue, forKey: "image")
            defaults.set(resultJson["data"]["lastname"].stringValue, forKey: "lastname")
            defaults.set(resultJson["data"]["phone"].stringValue, forKey: "phone")
            defaults.set(resultJson["data"]["wallet_balance"].stringValue, forKey: "wallet_balance")
            defaults.set(resultJson["data"]["image"].stringValue, forKey: "profileImage")
            defaults.synchronize()
            let welcomMsg = NetworkManager.sharedInstance.language(key: "welcome")+"  "+(resultJson["data"]["firstname"].stringValue)+" "+(resultJson["data"]["lastname"].stringValue)
            NetworkManager.sharedInstance.showSuccessSnackBar(msg:welcomMsg)
            
            if resultJson["data"]["partner"].intValue  == 1{
                defaults.set("true", forKey: "partner")
            }else{
                defaults.set("false", forKey: "partner")
            }
            
            if resultJson["data"]["partner_approve_required"].intValue  == 0{
                defaults.set("true", forKey: "partnerapprove")
            }else{
                defaults.set("false", forKey: "partnerapprove")
            }
            
            if resultJson["data"]["cart_total"].intValue > 0{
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
            
            self.tabBarController?.selectedIndex = 0
            self.tabBarController?.tabBar.isHidden = false
            self.navigationController?.popToRootViewController(animated: true)
            
        }
    }
    
}
