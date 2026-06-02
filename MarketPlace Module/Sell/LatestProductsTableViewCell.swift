//
//  LatestProductsTableViewCell.swift
//  OpenCartApplication
//
//  Created by shobhit on 30/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class LatestProductsTableViewCell: UITableViewCell {
    @IBOutlet weak var sellerBackView: UIView!
    @IBOutlet weak var productNameLbl: UILabel!
    @IBOutlet weak var priceLbl: UILabel!
    @IBOutlet weak var taxLbl: UILabel!
    @IBOutlet weak var sellerNameLbl: UILabel!
    @IBOutlet weak var countryLbl: UILabel!
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var sellerImgView: UIImageView!
    @IBOutlet weak var productImgView: UIImageView!

    @IBOutlet weak var topBackView: UIView!
    @IBOutlet var specialPrice: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        
        sellerImgView.layer.cornerRadius = 5
     
        backView.layer.addBasicShadow(cornerRadius: 12)
        specialPrice.textColor = .systemRed
        self.sellerBackView.layer.cornerRadius = 12
        self.topBackView.layer.addBasicShadow(cornerRadius: 12)
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        backView.layer.shadowColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black).cgColor
    }
}
