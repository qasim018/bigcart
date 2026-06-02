//
//  GeneralFieldTableCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 31/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit
import MaterialComponents



class GeneralFieldTableCell: UITableViewCell {
    
    //@IBOutlet weak var title: UILabel!
    @IBOutlet weak var value : MDCOutlinedTextField!
    
    var generalProductDescription : GeneralProductDescription?   {
        didSet  {
            switch self.value.tag {
            case 0:
                self.value.text = generalProductDescription?.name
            case 1:
                self.value.text = generalProductDescription?.description
            case 2:
                self.value.text = generalProductDescription?.meta_title
            case 3:
                self.value.text = generalProductDescription?.meta_description
            case 4:
                self.value.text = generalProductDescription?.meta_keyword
            case 5:
                self.value.text = generalProductDescription?.tag
            default:
                print("")
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        //value.tintColor = Colors.ACCENT_COLOR
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    static var identifier : String  {
        return String(describing: self)
    }
    
    static var nib: UINib   {
        return UINib(nibName: identifier, bundle: nil)
    }
}

//MARK:-
extension GeneralFieldTableCell: UITextFieldDelegate    {
    
    @IBAction func valueChanged(_ textfield: UITextField)   {
        switch self.value.tag {
        case 0:
            generalProductDescription?.name = textfield.text!.trimSpace()
        case 1:
            generalProductDescription?.description = textfield.text!.trimSpace()
        case 2:
            generalProductDescription?.meta_title = textfield.text!.trimSpace()
        case 3:
            generalProductDescription?.meta_description = textfield.text!.trimSpace()
        case 4:
            generalProductDescription?.meta_keyword = textfield.text!.trimSpace()
        case 5:
            generalProductDescription?.tag = textfield.text!.trimSpace()
        default:
            print("")
        }
    }
}
