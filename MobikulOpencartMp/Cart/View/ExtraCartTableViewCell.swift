//
//  ExtraCartTableViewCell.swift
//  Magento2MobikulNew
//
//  Created by Kunal Parsad on 29/08/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

class ExtraCartTableViewCell: UITableViewCell {
    
    @IBOutlet weak var view55: UIView!
    @IBOutlet weak var applyVoucharCode: UIButton!
    @IBOutlet weak var updateCartButton: UIButton!
    @IBOutlet weak var applyCoupanCodeButton: UIButton!
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var view3: UIView!
    @IBOutlet var mainView: UIStackView!
    @IBOutlet weak var estimateShippingandtaxes: UILabel!
    @IBOutlet weak var shippingandTaxButton: UIButton!
    @IBOutlet weak var view4: UIView!
    @IBOutlet weak var applyrewardButton: UIButton!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        applyViewUI(view: view1)
        applyViewUI(view: view2)
        applyViewUI(view: view3)
        applyViewUI(view: view4)
        applyViewUI(view: view55)
        
        estimateShippingandtaxes.text = "estimateshippingandtax".localized
        applyVoucharCode.setTitle(NetworkManager.sharedInstance.language(key: "applyvoucharcode"), for: .normal)
        updateCartButton.setTitle(NetworkManager.sharedInstance.language(key: "updatecart"), for: .normal)
        applyCoupanCodeButton.setTitle(NetworkManager.sharedInstance.language(key: "entercoupan"), for: .normal)
        applyrewardButton.setTitle(NetworkManager.sharedInstance.language(key: "applypoints"), for: .normal)
        estimateShippingandtaxes.textColor = Colors.ACCENT_COLOR
    }
    
    fileprivate func applyViewUI(view: UIView) {
     //   view.backgroundColor = Colors.BACKGROUND_CELL
    //  view.layer.borderColor = Colors.SELECTION_COLOR.cgColor
        view.layer.addBasicShadow(cornerRadius: 10)
        
        
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        view1.layer.borderColor = Colors.SELECTION_COLOR.cgColor
        view2.layer.borderColor = Colors.SELECTION_COLOR.cgColor
        view3.layer.borderColor = Colors.SELECTION_COLOR.cgColor
        view4.layer.borderColor = Colors.SELECTION_COLOR.cgColor
    }
}
