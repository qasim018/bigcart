//
//  MyOrderTableViewCell.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 18/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

class MyOrderTableViewCell: UITableViewCell {
    
    @IBOutlet weak var orderLabel: UILabel!
    @IBOutlet weak var orderId: UILabel!
    @IBOutlet weak var imageData: UIImageView!
    @IBOutlet weak var statusMessage: UILabel!
    @IBOutlet weak var placedonLabel: UILabel!
    @IBOutlet weak var placedOnDate: UILabel!
    @IBOutlet weak var orderDetails: UILabel!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var viewOrderButton: UIButton!
    @IBOutlet weak var shipToLabel: UILabel!
    @IBOutlet weak var shipToValue: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        orderLabel.text = "orderid :".localized
        placedonLabel.text = "placeon :".localized
        shipToLabel.text = "shipto :".localized

        viewOrderButton.setTitle("vieworder".localized, for: .normal)
      
        viewOrderButton.layer.cornerRadius = 10
        mainView.layer.addBasicShadow(cornerRadius: 10)
    }
}
