//
//  SellerDashBoardTopCell.swift
//  OpenCartMpV3
//
//  Created by kunal on 10/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SellerDashBoardTopCell: UITableViewCell {
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var totalOrderLabel: UILabel!
    @IBOutlet weak var totalOrderValue: UILabel!
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var totalSales: UILabel!
    @IBOutlet weak var totalSalesValue: UILabel!
    @IBOutlet weak var view3: UIView!
    @IBOutlet weak var totalBuyersLabel: UILabel!
    @IBOutlet weak var totalBuyersValue: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        view1.layer.addBasicShadow(cornerRadius: 10)
        view2.layer.addBasicShadow(cornerRadius: 10)
        view3.layer.addBasicShadow(cornerRadius: 10)
        
    }
 
    
  
}
