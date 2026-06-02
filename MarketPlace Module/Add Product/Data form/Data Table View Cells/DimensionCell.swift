//
//  DimensionCell.swift
//  Vitrinsho
//
//  Created by himanshu on 25/04/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit
import MaterialComponents

class DimensionCell: UITableViewCell {

    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var lengthValue: MDCOutlinedTextField!
    @IBOutlet weak var widthValue: MDCOutlinedTextField!
    @IBOutlet weak var heightValue: MDCOutlinedTextField!
    
    var dataFormModel : DataFormModel!

    var item:DataFormModel?  {
        didSet  {
            lengthValue.text = item?.length
            widthValue.text = item?.width
            heightValue.text = item?.height
            heightValue.isHidden = !dataFormModel.is_height
            lengthValue.isHidden = !dataFormModel.is_length
            widthValue.isHidden =  !dataFormModel.is_width
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        //set border
      
        lengthValue.placeholder = "length".localized
        widthValue.placeholder = "width".localized
        heightValue.placeholder = "height".localized
        lengthValue.keyboardType = .numberPad
        widthValue.keyboardType = .numberPad
        heightValue.keyboardType = .numberPad
    }
    


   
    
    static var nib:UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    static var identifier: String {
        return String(describing: self)
    }
    
    //MARK:- Textfield change
    @IBAction func lengthValChanged(_ sender: UITextField) {
        dataFormModel.length = sender.text!
    }
    
    @IBAction func widthValChanged(_ sender: UITextField) {
        dataFormModel.width = sender.text!
    }
    
    @IBAction func heightValChanged(_ sender: UITextField) {
        dataFormModel.height = sender.text!
    }
}
