//
//  LoginOTPVC.swift
//  bigcart
//
//  Created by Muhammad Qasim on 28/12/2024.
//

import UIKit
import MaterialComponents
import TransitionButton


class LoginOTPVC: UIViewController {

    
    @IBOutlet var emailTextField: MDCOutlinedTextField!
    @IBOutlet var loginButton: TransitionButton!
    
    var inputCaseContent = ""
    var RegisterEmail = false
    
    override func viewDidLoad() {
        super.viewDidLoad()

        navigationController?.isNavigationBarHidden = false
        
        emailTextField.label.text = "email".localized
        
        if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
            if languageCode == "ar" {
                emailTextField.textAlignment = .right
            }else {
                emailTextField.textAlignment = .left
            }
        }
        
        if RegisterEmail {
            loginButton.setTitle("REGISTER", for: .normal)
        }
        else {
            loginButton.setTitle("login".localized, for: .normal)
        }
        loginButton.setTitleColor(.white, for: .normal)
        loginButton.spinnerColor = Colors.PRIMARY_COLOR
        loginButton.layer.cornerRadius = 10
        loginButton.backgroundColor = Colors.ACCENT_COLOR
                
    }
    
    @IBAction func ActionLoginOTP(_ sender: UIButton) {
        
        if emailTextField.text?.isValidEmail() ?? false {
            callingHttppApi()
        } else {
            NetworkManager.sharedInstance.showSuccessSnackBar(msg: "Please enter valid email")
        }
    }
    
    
    func verifyEmailOTP() {
        
        let OTPVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "VerifyOTPVC") as! VerifyOTPVC
        OTPVC.modalPresentationStyle = .overCurrentContext
        OTPVC.otpVerificationCase = RegisterEmail ? .verifyEmailRegister : .verifyemailLogin
        OTPVC.inputContent = inputCaseContent
        self.navigationController?.pushViewController(OTPVC, animated: true)
    }

}

//MARK: Api calling
extension LoginOTPVC {
    
    func callingHttppApi(){
        
        DispatchQueue.main.async{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader()
            
            var requstParams = [String:Any]();
            var apiName = ""
            if self.RegisterEmail {
                
                requstParams["type"] = "otp_register_email"
                requstParams["email"] = self.emailTextField.text ?? ""
                apiName = "request_otp_register"
            } else {
                
                requstParams["otp_type"] = "otp_login_email"
                requstParams["email"] = self.emailTextField.text ?? ""
                apiName = "request_otp_login"
            }
            
            self.inputCaseContent = self.emailTextField.text ?? ""
            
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
                        
                        if resultDict["success"].boolValue == false {
                            NetworkManager.sharedInstance.showErrorSnackBar(msg: resultDict["validation_error"]["phoneemail"].stringValue)
                        }else{
                            //self.defaults.set(resultDict["customer_id"].stringValue, forKey: "customer_id")
                            
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg:resultDict["message"].stringValue)
                            self.verifyEmailOTP()
//                            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "success"), message: resultDict["message"].stringValue, preferredStyle: .alert)
//                            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
//                                self.verifyEmailOTP()
//                            })
//                            AC.addAction(okBtn)
//                            self.present(AC, animated: true, completion: nil)
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
        }
    }
    
}
