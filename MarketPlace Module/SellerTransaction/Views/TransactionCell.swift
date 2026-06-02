//
//  TransactionCell.swift
//  MobikulOpencartMp
//
//  Created by kunal on 26/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit

class TransactionCell: UITableViewCell {
   
    @IBOutlet weak var idLabel: UILabel!
    @IBOutlet weak var amountLabel: UILabel!
    @IBOutlet weak var amountData: UILabel!
    @IBOutlet weak var detailsLabel: UILabel!
    @IBOutlet weak var detailsData: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var mainView: UIView!
    
    var model:SellerTransaction?{
        didSet{
            idLabel.text = "#"+(model?.id ?? "")
            amountData.text = model?.amount
            detailsData.text = model?.details
            dateLabel.text = model?.date
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        amountLabel.text = "transactionamount".localised;
        detailsLabel.text = "details".localised
        mainView.shadowBorderWithCorner()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.shadowBorderWithCorner()
    }
}
