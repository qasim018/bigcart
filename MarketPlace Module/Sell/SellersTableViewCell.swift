//
//  SellersTableViewCell.swift
//  OpenCartApplication
//
//  Created by shobhit on 30/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class SellersTableViewCell: UITableViewCell {

    @IBOutlet weak var nameLbl: UILabel!
    @IBOutlet weak var countryLbl: UILabel!
    @IBOutlet weak var totalProductsLbl: UILabel!
    @IBOutlet weak var sellerImgView: UIImageView!
    @IBOutlet weak var backView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        sellerImgView.layer.cornerRadius = 20
        sellerImgView.clipsToBounds = true
        backView.layer.addBasicShadow(cornerRadius: 10 )
       
        
        
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        backView.layer.shadowColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black).cgColor
    }
}
