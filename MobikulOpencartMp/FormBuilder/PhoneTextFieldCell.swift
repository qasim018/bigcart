//
/**
 MobikulOpencartMp
 @Category Webkul
 @author Webkul <support@webkul.com>
 FileName: PhoneTextFieldCell.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license   https://store.webkul.com/license.html
 */

import UIKit
import MaterialComponents

class PhoneTextFieldCell: UITableViewCell,UITextFieldDelegate {
    
    @IBOutlet var textFieldNormal: MDCOutlinedTextField!
    
   // var usernameTextFieldController: MDCTextInputControllerOutlined!
    var delegate:FormFieldTextValueHandler!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        textFieldNormal.clearButtonMode = .unlessEditing
        textFieldNormal.delegate = self
//        usernameTextFieldController = MDCTextInputControllerOutlined(textInput: textFieldNormal)
        textFieldNormal.applyAlingment()
      //  textFieldNormal.clearButton.addTarget(self, action: #selector(clearClick(sender:)), for: .touchUpInside)
       // applyColor()
    }
    
    @objc
    func clearClick(sender: UIButton){
        delegate.getFormFieldValue(val: textFieldNormal.text!, type: textFieldNormal.accessibilityLabel ?? "")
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
    
    
    @IBAction func valueChanged(_ sender: MDCOutlinedTextField) {
        delegate.getFormFieldValue(val: sender.text!, type: sender.accessibilityLabel ?? "")
    }
    
    
}
