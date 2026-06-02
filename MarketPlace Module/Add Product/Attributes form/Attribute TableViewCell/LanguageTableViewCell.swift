//
//  LanguageTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 03/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class LanguageTableViewCell: UITableViewCell {
    
    @IBOutlet weak var countryImg : UIImageView!
    @IBOutlet weak var langTxt : UITextField!
    
    var attributeDataModel : AttributeModel?    {
        didSet  {
            self.countryImg.loadImageFrom(url:(attributeDataModel?.languages[langTxt.tag].image)! , dominantColor: "000000")
            
            langTxt.text = attributeDataModel?.product_attributes[(langTxt.superview?.tag)!].product_attribute_description[langTxt.tag].text
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        langTxt.text = "text".localised
        langTxt.tintColor = Colors.ACCENT_COLOR
    }
    
    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib: UINib   {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    @IBAction func textValueChanges(_ textField: UITextField)   {
        
        attributeDataModel?.product_attributes[(textField.superview?.tag)!].product_attribute_description[textField.tag].text = textField.text!
    }
}
