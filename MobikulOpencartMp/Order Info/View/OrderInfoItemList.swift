//
//  OrderInfoItemList.swift
//  OpenCartMpV3
//
//  Created by kunal on 05/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class OrderInfoItemList: UITableViewCell {
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var productName: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var priceValue: UILabel!
    @IBOutlet weak var qtyLabel: UILabel!
    @IBOutlet weak var qtyValue: UILabel!
    @IBOutlet weak var subtaotalLabel: UILabel!
    @IBOutlet weak var subtotalValue: UILabel!
    @IBOutlet var returnButton: UIButton!
    @IBOutlet var optionLabel: UILabel!
    @IBOutlet var cartButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.addBasicShadow(cornerRadius: 10)
        priceLabel.text = "price".localized + ":"
        qtyLabel.text = "qty".localized
        subtaotalLabel.text = "subtotal".localized + " :"
        optionLabel.textColor = UIColor.lightGray
        cartButton.isHidden = true
        
        if #available(iOS 13.0, *) {
        } else {
            returnButton.setImage(UIImage(named: "ic_return_pro"), for: .normal)
            cartButton.setImage(UIImage(named: "ic_cart"), for: .normal)
        }
    }
}
