//
//  SubMenuCell.swift
//  GlobDeals
//
//  Created by kunal on 22/10/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SubMenuCell: UICollectionViewCell {
    
    
    @IBOutlet weak var opacityView: UIView!
    @IBOutlet var imageData: UIImageView!
    @IBOutlet var titleValue: UILabel!
    @IBOutlet weak var mainView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.addBasicShadow(cornerRadius: 1)
        imageData.layer.cornerRadius = 8
        imageData.layer.masksToBounds = true
        self.opacityView.layer.cornerRadius = 10 
        
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
    }
}
