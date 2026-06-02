//
//  RadioCell.swift
//  Vitrinsho
//
//  Created by himanshu on 25/04/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class RadioCell: UITableViewCell {
    
    @IBOutlet weak var title: UILabel!
    
    @IBOutlet weak var yesBtn: UIButton!
    @IBOutlet weak var noBtn: UIButton!
    
    var dataFormModel : DataFormModel? {
        didSet {
            //required shipping
            if dataFormModel?.shipping == "" || dataFormModel?.shipping == "0" {
                noBtn.isSelected = true
            }else{
                yesBtn.isSelected = true
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    static var nib:UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    static var identifier: String {
        return String(describing: self)
    }
    
    //MARK:- @IBAction
    @IBAction func yesBtnClick(_ sender: UIButton)  {
        
        if sender.isSelected    {
        }else{
            noBtn.isSelected = false
            yesBtn.isSelected = true
            //required shipping
            dataFormModel?.shipping = yesBtn.isSelected ? "1" : "0"
            
        }
    }
    
    @IBAction func noBtnClick(_ sender: UIButton)  {
        if sender.isSelected    {
        }else{
            yesBtn.isSelected = false
            noBtn.isSelected = true
            //required shipping
            dataFormModel?.shipping = yesBtn.isSelected ? "1" : "0"
            
        }
    }
}
