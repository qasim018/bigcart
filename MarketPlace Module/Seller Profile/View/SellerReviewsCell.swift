//
//  SellerReviewsCell.swift
//  OpenCartMpV3
//
//  Created by kunal on 08/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SellerReviewsCell: UITableViewCell {
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var review1View: UIView!
    @IBOutlet weak var valueLabel: UILabel!
    @IBOutlet weak var valueRating: UILabel!
    @IBOutlet weak var review2View: UIView!
    @IBOutlet weak var priceRating: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var review3View: UIView!
    @IBOutlet weak var qualityRating: UILabel!
    @IBOutlet weak var qualityLabel: UILabel!
    @IBOutlet weak var heading: UILabel!
    @IBOutlet weak var message: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        review1View.applyGradientToTopView(colours: Colors.STARGRADIENT, locations: nil)
        review2View.applyGradientToTopView(colours: Colors.STARGRADIENT, locations: nil)
        review3View.applyGradientToTopView(colours: Colors.STARGRADIENT, locations: nil)
        valueLabel.text = "value".localized
        priceLabel.text = "price".localized
        qualityLabel.text = "quality".localized
        mainView.layer.cornerRadius = 5
        mainView.layer.borderWidth = 1.0
        mainView.layer.borderColor = UIColor(userInterfaceStyleDarkColor: .lightGray, defaultColor: .darkGray).cgColor
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.layer.borderColor = UIColor(userInterfaceStyleDarkColor: .lightGray, defaultColor: .darkGray).cgColor
    }
}
