//
//  LinksCategoryCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 09/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class LinksCategoryCell: UITableViewCell {

    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var sideBtn: UIButton!
    
    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib : UINib  {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    var item : Int?   {
        didSet{
            if item == 0    {
                sideBtn.layer.borderWidth = 1.0
                sideBtn.layer.borderColor = UIColor.lightGray.cgColor
                sideBtn.setImage(nil, for: .normal)
            }else{
                sideBtn.layer.borderWidth = 0.0
                sideBtn.setImage(UIImage(named: "ic_arrow"), for: .normal)
            }
        }
    }
    
    var selectionVal : (Bool,Int)?    {
        didSet{
            if selectionVal?.1 == 0  {
                if selectionVal?.0 == true {
                    sideBtn.layer.borderWidth = 1.0
                    sideBtn.layer.borderColor = UIColor.lightGray.cgColor
                    sideBtn.setImage(UIImage(named: "check_grey"), for: .normal)
                }else{
                    sideBtn.layer.borderWidth = 1.0
                    sideBtn.layer.borderColor = UIColor.lightGray.cgColor
                    sideBtn.setImage(nil, for: .normal)
                }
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
    
}
