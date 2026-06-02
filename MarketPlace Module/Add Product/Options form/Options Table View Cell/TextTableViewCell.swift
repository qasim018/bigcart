//
//  TextTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 12/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class TextTableViewCell: UITableViewCell {

    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var optionField: UITextField!
    
    var index : Int!
    var type : optionType!
    var optionsDataModel : OptionsDataModel? {
        didSet{
            optionField.text = optionsDataModel?.product_options[index].option_value
        }
    }
    
    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib : UINib  {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        optionField.tintColor = Colors.ACCENT_COLOR
        mainView.shadowBorder()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.shadowBorder()
    }
    
    @IBAction func OptionFieldValue(_ sender: UITextField) {
        optionsDataModel?.product_options[index].option_value = sender.text!
    }
    
}
