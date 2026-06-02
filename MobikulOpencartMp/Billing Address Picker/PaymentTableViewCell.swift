//
//  PaymentTableViewCell.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 28/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

class PaymentTableViewCell: UITableViewCell {
    @IBOutlet weak var roundImageView: UIImageView!
    @IBOutlet weak var payIcon: UIImageView!
    @IBOutlet weak var methodDescription: UILabel!
    
    @IBOutlet weak var paymentIconWidth: NSLayoutConstraint!
    @IBOutlet weak var mqinView: UIView!
    override func awakeFromNib() {
        super.awakeFromNib()
        roundImageView.layer.cornerRadius = 10
        roundImageView.layer.masksToBounds = true
        roundImageView.layer.borderColor = Colors.ACCENT_COLOR.cgColor
        roundImageView.layer.borderWidth = 1.0
        mqinView.layer.addBasicShadow(cornerRadius: 8 )
        
        
        
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        roundImageView.layer.borderColor = Colors.ACCENT_COLOR.cgColor
    }
}
