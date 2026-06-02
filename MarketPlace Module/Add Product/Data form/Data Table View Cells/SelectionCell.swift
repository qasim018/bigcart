//
//  SelectionCell.swift
//  Vitrinsho
//
//  Created by himanshu on 25/04/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SelectionCell: UITableViewCell {

    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var selectionButton: UIButton!
    @IBOutlet weak var superVew: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
//        selectionButton.applyCorner()
        
       
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        superVew.layer.borderColor = UIColor.lightGray.cgColor
    }
   
    static var nib:UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    static var identifier: String {
        return String(describing: self)
    }
}
