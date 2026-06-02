//
//  AddressViewCell.swift
//  OpenCartMpV3
//
//  Created by kunal on 15/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//

import UIKit

class AddressViewCell: UITableViewCell {
    
    @IBOutlet weak var addressValue: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var deleteButton: UIButton!
    @IBOutlet weak var mainView: UIView!
    
    @IBOutlet weak var defulteView: UIView!
    override func awakeFromNib() {
        super.awakeFromNib()
      
        mainView.layer.addBasicShadow(cornerRadius: 10)
        editButton.setTitle("editaddress".localized, for: .normal)
        deleteButton.setTitle("deleteaddress".localized, for: .normal)
        editButton.imagePadding(spacing: 5)
        deleteButton.imagePadding(spacing: 5)
        defulteView.layer.addBasicShadow(cornerRadius: 8)
        //editButton.setTitleColor( Colors.ACCENT_COLOR, for: .normal)
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.shadowBorder()
    }
    
}
