//
/**
 MobikulOpencartMp
 @Category Webkul
 @author Webkul <support@webkul.com>
 FileName: PasswordTextFieldCell.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license   https://store.webkul.com/license.html
 */

import UIKit
import MaterialComponents

class PasswordTextFieldCell: UITableViewCell,UITextFieldDelegate {
    
    @IBOutlet var textFieldNormal: MDCOutlinedTextField!
  //  var usernameTextFieldController: MDCTextInputControllerOutlined!
    var delegate:FormFieldTextValueHandler!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        textFieldNormal.clearButtonMode = .unlessEditing
        textFieldNormal.delegate = self
        textFieldNormal.applyAlingment()
        textFieldNormal.clearButtonMode = .never
     
    //    usernameTextFieldController = MDCTextInputControllerOutlined(textInput: textFieldNormal)
        
        let button = UIButton(type: .custom)
        button.setImage( UIImage(named: "ic_eye_closed"), for: .normal)
        button.frame = CGRect(x: CGFloat(0), y: CGFloat(0), width: CGFloat(50), height: CGFloat(50))
        textFieldNormal.rightView = button
        textFieldNormal.rightViewMode = .always
        button.addTarget(self, action: #selector(hideunHidePassword(sender:)), for: .touchUpInside)
        
      //  applyColor()
    }
    
    
    @objc
    func hideunHidePassword(sender: UIButton){
        if textFieldNormal.isSecureTextEntry{
            textFieldNormal.isSecureTextEntry = false
            sender.setImage(UIImage(named: "ic_eye_open")!, for: .normal)
        }else{
            textFieldNormal.isSecureTextEntry = true
            sender.setImage(UIImage(named: "ic_eye_closed")!, for: .normal)
        }
        
    }
    
//    fileprivate func applyColor() {
//        textFieldNormal.textColor = traitCollection.userInterfaceStyle == .dark ? .white : .black
//        
//        usernameTextFieldController.activeColor = Colors.ACCENT_COLOR
//        usernameTextFieldController.floatingPlaceholderActiveColor = Colors.ACCENT_COLOR
//        
//        usernameTextFieldController.floatingPlaceholderNormalColor = .lightGray
//        usernameTextFieldController.inlinePlaceholderColor = .lightGray
//        
//        usernameTextFieldController.textInputClearButtonTintColor = Colors.ACCENT_COLOR
//    }
    
//    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
//        applyColor()
//    }
//    
    @IBAction func valueChanged(_ sender: MDCOutlinedTextField) {
        
        delegate.getFormFieldValue(val: sender.text!, type: sender.accessibilityLabel ?? "")
    }
    
}
