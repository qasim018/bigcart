//
//  CustomerInfoCell.swift
//  MobikulOpencartMp
//
//  Created by kunal on 08/06/18.
//  Copyright © 2018 yogesh. All rights reserved.
//

import UIKit

class CustomerInfoCell: UITableViewCell {
    
    @IBOutlet var firstNameField: UIFloatLabelTextField!
    @IBOutlet var lastNameField: UIFloatLabelTextField!
    @IBOutlet var emailField: UIFloatLabelTextField!
    @IBOutlet var telephoneField: UIFloatLabelTextField!
    @IBOutlet var orderIdField: UIFloatLabelTextField!
    @IBOutlet var dateField: UIFloatLabelTextField!
    
    var productReturnViewModel:ProductReturnViewModel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.firstNameField.placeholder = "firstname".localized + " *"
        self.lastNameField.placeholder = "lastname".localized + " *"
        self.emailField.placeholder = "email".localized + " *"
        self.telephoneField.placeholder = "telephoneno".localized + " *"
        self.orderIdField.placeholder = "orderid".localized + " *"
        self.dateField.placeholder = "date".localized + " *"
        
        applyColor(txtFields: [
            firstNameField,
            lastNameField,
            emailField,
            telephoneField,
            orderIdField,
            dateField
        ])
    }
    
    fileprivate func applyColor(txtFields: [UIFloatLabelTextField]) {
        if txtFields.isEmpty { return }
        for txtField in txtFields {
            txtField.tintColor = Colors.ACCENT_COLOR
            txtField.floatLabelActiveColor = Colors.ACCENT_COLOR
        }
    }
    
    @IBAction func firstNameClick(_ sender: UIFloatLabelTextField) {
        productReturnViewModel.productReturnModel.firstname = sender.text!
    }
    
    @IBAction func lastNameClick(_ sender: UIFloatLabelTextField) {
        productReturnViewModel.productReturnModel.lastname = sender.text!
    }
    
    @IBAction func emailClick(_ sender: UIFloatLabelTextField) {
        productReturnViewModel.productReturnModel.email = sender.text!
    }
    
    @IBAction func TelephoneClick(_ sender: UIFloatLabelTextField) {
        productReturnViewModel.productReturnModel.telephone = sender.text!
    }
    
    @IBAction func orderIdClick(_ sender: UIFloatLabelTextField) {
        productReturnViewModel.productReturnModel.order_id = sender.text!
    }
    
    @IBAction func orderDateClick(_ sender: UIFloatLabelTextField) {
        let datePickerView:UIDatePicker = UIDatePicker()
        datePickerView.datePickerMode = UIDatePicker.Mode.date
        sender.inputView = datePickerView
        datePickerView.addTarget(self, action: #selector(CustomerInfoCell.datePickerFromValueChanged), for: UIControl.Event.valueChanged)
    }
    
    @objc
    func datePickerFromValueChanged(sender:UIDatePicker) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateField.text = dateFormatter.string(from: sender.date)
        productReturnViewModel.productReturnModel.date_ordered = dateFormatter.string(from: sender.date)
    }
}
