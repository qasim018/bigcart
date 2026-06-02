//
//  BannerImageCell.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 04/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

class BannerImageCell: UICollectionViewCell {
    
    @IBOutlet weak var bannerImageView: UIImageView!
   
    override func awakeFromNib() {
        super.awakeFromNib()
//        bannerImageView.layer.cornerRadius = 8
       // bannerImageView.layer.masksToBounds = true
       
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        self.layer.addBasicShadow(cornerRadius: 12 )
       // shadowBorder()
    }
}
