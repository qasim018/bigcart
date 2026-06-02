/*
 @Category Webkul
 @author Webkul
 Created by: kunal on 16/07/18
 FileName: ContactUSController.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license https://store.webkul.com/license.html
 */


import UIKit
import MaterialComponents

class ContactUSController: UIViewController {
    
    @IBOutlet weak var enqueryField: MDCOutlinedTextField!
    

    

    
    @IBOutlet weak var goToStore: UIButton!
    @IBOutlet weak var submitBtn: UIButton!
    
    @IBOutlet var nameField: MDCOutlinedTextField!
    @IBOutlet var emailField: MDCOutlinedTextField!
  
    
    @IBOutlet weak var goToStoreHeight: NSLayoutConstraint!
    
    let defaults = UserDefaults.standard
    var model: ContactUsModel?
    var whichCall: String = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "contactus".localized
        enqueryField.preferredContainerHeight = 120
        self.goToStore.imagePadding(spacing: 5)
        callingHttppApi()
        
        nameField.applyAlingment()
        emailField.applyAlingment()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
      
        
      
      
        
        submitBtn.setTitle( "submit".localized , for: .normal)
        submitBtn.layer.addBasicShadow(cornerRadius: 10 )
        goToStore.setTitle("See Our Location".localized, for: .normal)
        goToStore.layer.addBasicShadow(cornerRadius: 10)
        
        
        
        nameField.text = UserDefaults.standard.object(forKey: "firstname") as? String
        emailField.text = UserDefaults.standard.object(forKey: "email") as? String
        nameField.label.text = "Your Name *".localized
        emailField.label.text = "Email Address *".localized
        enqueryField.label.text = "Enquiry *".localized
        
      
    }
    
   
    
  

    //MARK:- IBActions
    @IBAction func submitForm(_ sender: Any) {
        var errorMessage = NetworkManager.sharedInstance.language(key: "pleasefill")+" "
        var isValid:Int = 1
        
        if nameField.text == ""{
            errorMessage+=NetworkManager.sharedInstance.language(key: "name")
            nameField.becomeFirstResponder()
            isValid = 0
        }else if emailField.text == ""{
            errorMessage+=NetworkManager.sharedInstance.language(key: "email")
            emailField.becomeFirstResponder()
            isValid = 0
        }
        
        if isValid == 0{
            NetworkManager.sharedInstance.showWarningSnackBar(msg: errorMessage)
            return
        }

        whichCall = "contactUS"
        callingHttppApi()    
    }
    
    @IBAction func jumpToOurLocation(_ sender: Any) {
        let vc = storyboard?.instantiateViewController(withIdentifier: "OurLocationController") as? OurLocationController
        vc?.data = self.model
        navigationController?.pushViewController(vc!, animated: true)
    }
    
    //MARK:- Network Calls
    func callingHttppApi() {
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader( )
        
        let sessionId = self.defaults.object(forKey:"wk_token")
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId
        
        if whichCall != "" {
            requstParams["name"] = nameField.text!
            requstParams["email"] = emailField.text!
            requstParams["enquiry"] = enqueryField.text!
        }
        
        NetworkManager.sharedInstance.callingHttpRequest(
            params: requstParams,
            apiname: whichCall == "" ? "customer/getStoreLocation" : "customer/contactUs",
            cuurentView: self )
        { success, responseObject in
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
                    let resultDict : JSON = JSON(responseObject!)
                    
                    if resultDict["error"].number == 1{
                        let AC = UIAlertController(title: "warning".localized, message: resultDict["message"].stringValue, preferredStyle: .alert)
                        let okBtn = UIAlertAction(title: "ok".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                            
                        })
                        AC.addAction(okBtn)
                        self.present(AC, animated: true, completion:nil)
                    } else {
                        if self.whichCall != "" {
                            self.navigationController?.popViewController(animated: true)
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: resultDict["message"].stringValue)
                        } else {
                            self.model = ContactUsModel(data: resultDict)
                            if self.model?.geolocation == "" &&
                                self.model?.address == "" &&
                                self.model?.image == "" &&
                                self.model?.open == "" &&
                                self.model?.fax == "" &&
                                self.model?.telephone == "" &&
                                self.model?.comment == "" {
                                self.goToStoreHeight.constant = 0
                            }
                        }
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
    }
}
