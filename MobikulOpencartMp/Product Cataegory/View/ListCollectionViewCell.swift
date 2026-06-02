//
//  ListCollectionViewCell.swift
//  Magento2MobikulNew
//
//  Created by Kunal Parsad on 09/08/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

class ListCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var descriptionData: UILabel!
    @IBOutlet weak var price: UILabel!
    @IBOutlet weak var quickView: UIButton!
    @IBOutlet weak var specialPriceLabel: UILabel!
    @IBOutlet weak var ratingLbl: UILabel!
    @IBOutlet weak var ratingView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        ratingView.isHidden = true
        ratingView.applyGradientToTopView(colours: Colors.STARGRADIENT, locations: nil)
        quickView.layer.applySketchShadow()
        quickView.contentVerticalAlignment = .fill
        quickView.contentHorizontalAlignment = .fill
        
        
        specialPriceLabel.isHidden = true
        self.backView.layer.addBasicShadow(cornerRadius: 10)
        self.imageView.layer.cornerRadius = 15
        
    }
}
