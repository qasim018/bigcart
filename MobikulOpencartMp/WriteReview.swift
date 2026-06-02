//
//  WriteReview.swift
//  Sa-atar
//
//  Created by Kunal Parsad on 04/10/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit
import MaterialComponents

class WriteReview: UIViewController {
    
    @IBOutlet weak var addedComment: MDCOutlinedTextField!
    @IBOutlet weak var nameTextField: MDCOutlinedTextField!
    @IBOutlet weak var ratingsLabel: UILabel!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var reviewheader: UILabel!
    @IBOutlet weak var productName: UILabel!
    
    var productNameValue:String = ""
    var ratingValue:CGFloat = 0;
    let defaults = UserDefaults.standard;
    var productID:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.nameTextField.label.text = "name".localized
        self.addedComment.label.text = "your comment".localized
        self.addedComment.preferredContainerHeight = 120.0
        self.submitButton.layer.addBasicShadow(cornerRadius: 10)
        
        
        
        self.navigationItem.title = "writereview".localized
        nameTextField.placeholder = "name".localized
      
        ratingsLabel.text = "rating".localized
        productName.text = productNameValue
        reviewheader.text = "reviewing".localized
        nameTextField.applyAlingment()
        
        if let name = defaults.string(forKey: "firstname"){
            nameTextField.text = name
        }
        //applyColor(txtFields: [nameTextField])
       
    }
    
    fileprivate func applyColor(txtFields: [UIFloatLabelTextField]) {
        if txtFields.isEmpty { return }
        for txtField in txtFields {
            txtField.applyAlingment()
            txtField.tintColor = Colors.ACCENT_COLOR
            txtField.floatLabelActiveColor = Colors.ACCENT_COLOR

        }
    }
    
    @IBAction func dismissKeyBoard(_ sender: Any) {
        view.endEditing(true)
    }
    
    @IBAction func submitClick(_ sender: Any) {
        var errorMessage = NetworkManager.sharedInstance.language(key: "pleasefill")+" ";
        var isValid = 1;
        
        if nameTextField.text == "" || ((nameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty) == nil){
            isValid = 0
            errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "name");
            nameTextField.becomeFirstResponder()
        }
        else if addedComment.text == "" || ((addedComment.text?.trimmingCharacters(in: .whitespaces).isEmpty) != nil){
            isValid = 0
            errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "comment");
            addedComment.becomeFirstResponder()
        }else if ratingValue == 0{
            isValid  = 0;
            errorMessage = errorMessage+NetworkManager.sharedInstance.language(key: "rating")
        }
        if isValid == 0{
            NetworkManager.sharedInstance.showWarningSnackBar(msg: errorMessage)
        }else{
            callingHttppApi()
        }
    }
    
    @IBAction func ratingsValue(_ sender: HCSStarRatingView) {
        ratingValue = sender.value
    }
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["name"] = nameTextField.text
        requstParams["text"] = addedComment.text
        requstParams["rating"] = ratingValue
        requstParams["product_id"] = productID
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/writeProductReview", cuurentView: self){success,responseObject in
            if success == 1 {
                self.view.isUserInteractionEnabled = true
                NetworkManager.sharedInstance.dismissLoader()
                let dict = JSON(responseObject as! NSDictionary)
                if dict["fault"].intValue == 1{
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                }else{
                    if dict["error"].intValue == 0{
                        NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                        self.navigationController?.popViewController(animated: true)
                    }else{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:dict["message"].stringValue)
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
    }
}
