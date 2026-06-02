//
//  AddressesTableViewCell.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 13/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

class AddressesTableViewCell: UITableViewCell {
    @IBOutlet weak var mainView: UIView!
    
    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
       
        self.mainView.layer.addBasicShadow(cornerRadius: 10)
        
    }
    
}
