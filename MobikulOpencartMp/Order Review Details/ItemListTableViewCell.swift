//
//  ItemListTableViewCell.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 28/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

class ItemListTableViewCell: UITableViewCell {
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var priceValue: UILabel!
    @IBOutlet weak var qtyValue: UILabel!
    @IBOutlet weak var subTotalValue: UILabel!
    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var productImage: UIImageView!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var qtyLabel: UILabel!
    @IBOutlet weak var subTotalLabel: UILabel!
    @IBOutlet var optionDataLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
     
        mainView.layer.addBasicShadow(cornerRadius: 10)
        priceLabel.text = "price".localized + ":"
        qtyLabel.text = "qty".localized
        subTotalLabel.text = "subtotal".localized + " :"
        optionDataLabel.text = ""
        
    }
}
