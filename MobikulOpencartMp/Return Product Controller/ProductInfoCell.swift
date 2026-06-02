//
//  ProductInfoCell.swift
//  MobikulOpencartMp
//
//  Created by kunal on 08/06/18.
//  Copyright © 2018 yogesh. All rights reserved.
//

import UIKit

class ProductInfoCell: UITableViewCell {
    
    @IBOutlet var productNameField: UIFloatLabelTextField!
    @IBOutlet var productCodeField: UIFloatLabelTextField!
    @IBOutlet var quantityField: UIFloatLabelTextField!
    @IBOutlet var productopenedLAbel: UILabel!
    @IBOutlet var faultsLabel: UILabel!
    @IBOutlet var faultField: UITextField!
    @IBOutlet var switchButton: UISwitch!
    
    var productReturnViewModel:ProductReturnViewModel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        productNameField.placeholder = "productname".localized + " *"
        productCodeField.placeholder = "productcode".localized + " *"
        quantityField.placeholder = "qty".localized + " *"
        productopenedLAbel.text = "productisopened".localized
        faultsLabel.text = "faults".localized
        
        faultField.tintColor = Colors.ACCENT_COLOR
        applyColor(txtFields: [
            productNameField,
            productCodeField,
            quantityField
        ])
    }
    
    fileprivate func applyColor(txtFields: [UIFloatLabelTextField]) {
        if txtFields.isEmpty { return }
        for txtField in txtFields {
            txtField.tintColor = Colors.ACCENT_COLOR
            txtField.floatLabelActiveColor = Colors.ACCENT_COLOR
        }
    }
    
    @IBAction func switchClick(_ sender: UISwitch) {
        productReturnViewModel.productReturnModel.isOpened = sender.isOn
    }
    
    @IBAction func productNameClick(_ sender: UIFloatLabelTextField) {
        productReturnViewModel.productReturnModel.product = sender.text!
    }
    
    @IBAction func productcodeFieldClick(_ sender: UIFloatLabelTextField) {
        productReturnViewModel.productReturnModel.model = sender.text!
    }
    
    @IBAction func quantFieldClick(_ sender: UIFloatLabelTextField) {
        productReturnViewModel.productReturnModel.qty = sender.text!
    }
    
    @IBAction func faultFieldClick(_ sender: UITextField) {
        productReturnViewModel.productReturnModel.faultMessage = sender.text!
    }
}
