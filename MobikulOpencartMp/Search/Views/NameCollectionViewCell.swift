//
//  NameCollectionViewCell.swift
//  Opencart
//
//  Created by kunal on 30/07/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class NameCollectionViewCell: UICollectionViewCell {
   
    @IBOutlet var labelName: UILabel!
    @IBOutlet var mainView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.cornerRadius = 5
        labelName.textColor = UIColor.white
        mainView.backgroundColor = UIColor.black
        mainView.layer.applySketchShadow(alpha: 5)
        //mainView.layer.borderWidth = 0.5
       // mainView.layer.borderColor = Colors.ACCENT_COLOR.cgColor
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
      //  mainView.layer.borderColor = Colors.ACCENT_COLOR.cgColor
    }
}
