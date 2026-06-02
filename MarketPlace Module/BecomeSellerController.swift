//
/**
 DoKKan ONliNe
 @Category Webkul
 @author Webkul <support@webkul.com>
 FileName: BecomeSellerController.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license   https://store.webkul.com/license.html
 */

import UIKit
import MaterialComponents

class BecomeSellerController: UIViewController {
    
    @IBOutlet weak var descriptionTextField: MDCOutlinedTextField!
    
    @IBOutlet var shopUrlField: MDCOutlinedTextField!
   
    @IBOutlet var sendButton: UIButton!
    
    let defaults = UserDefaults.standard
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "becomepartner".localized
      
       // shopDescriptionLabel.text = "shopdescription".localized
        sendButton.initializeBtn(with: "submit".localized)
        descriptionTextField.label.text =  "shopdescription".localized
        shopUrlField.label.text = "shopurl".localized
        self.sendButton.layer.addBasicShadow(cornerRadius: 10)
        
       
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        
    }
    
    @IBAction func submitClick(_ sender: UIButton) {
        var isValid:Int = 0
        var errorMessage:String = NetworkManager.sharedInstance.language(key: "pleasefill")+" "
        
        if shopUrlField.text == ""{
            isValid = 1
            errorMessage = errorMessage+NetworkManager.sharedInstance.language(key:"shopurl")
        }
        
        if isValid == 1{
            NetworkManager.sharedInstance.showErrorSnackBar(msg: errorMessage)
        }else{
            callingHttppApi()
        }
    }
    
    func callingHttppApi() {
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["shoppartner"] = shopUrlField.text
        requstParams["description"] = descriptionTextField.text
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/becomeSeller", cuurentView: self){success,responseObject in
            if success == 1 {
                let dict = JSON(responseObject as! NSDictionary)
                if dict["fault"].intValue == 1{
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                } else {
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    if dict["error"].intValue == 0 {
                        if dict["partner"].intValue  == 1{
                            self.defaults.set("true", forKey: "partner")
                        }else{
                            self.defaults.set("false", forKey: "partner")
                        }
                        
                        if dict["partner_approve_required"].intValue  == 0{
                            self.defaults.set("true", forKey: "partnerapprove")
                        }else{
                            self.defaults.set("false", forKey: "partnerapprove")
                        }
                        NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                        self.defaults.synchronize()
                        self.navigationController?.popViewController(animated: true)
                    } else {
                        NetworkManager.sharedInstance.showErrorSnackBar(msg: dict["message"].stringValue)
                    }
                }
            } else if success == 2 {
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
        
    }
}
