//
//  NewandFeatureProductCollectionViewCell.swift
//  Magento2MobikulNew
//
//  Created by Kunal Parsad on 01/08/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

class NewandFeatureProductCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var productName: UILabel!
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var addToCartButton: UIButton!
    @IBOutlet weak var wishList: UIImageView!
    @IBOutlet weak var specialPriceLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()

        addToCartButton.setTitle("addtocart".localized, for: .normal)
        addToCartButton.layer.cornerRadius = 5
        addToCartButton.backgroundColor = Colors.ACCENT_COLOR
        addToCartButton.setTitleColor(Colors.BACKGROUND, for: .normal)
        specialPriceLabel.isHidden = true
    
        layer.borderWidth = 0.5
        layer.borderColor = UIColor(userInterfaceStyleDarkColor: .lightGray, defaultColor: .darkGray).cgColor
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        layer.borderColor = UIColor(userInterfaceStyleDarkColor: .lightGray, defaultColor: .darkGray).cgColor
    }
}
