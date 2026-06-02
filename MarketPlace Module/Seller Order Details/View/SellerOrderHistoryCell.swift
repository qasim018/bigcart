//
//  SellerOrderHistoryCell.swift
//  OpenCartMpV3
//
//  Created by kunal on 10/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SellerOrderHistoryCell: UITableViewCell {
    
    
@IBOutlet weak var mainView: UIView!
@IBOutlet weak var dateAddedLabel: UILabel!
@IBOutlet weak var dateAddedLabelValue: UILabel!
@IBOutlet weak var orderStstusLabel: UILabel!
@IBOutlet weak var orderStstusLabelValue: UILabel!
@IBOutlet weak var commentLabel: UILabel!
@IBOutlet weak var commentLabelValue: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.cornerRadius = 2
        mainView.layer.shadowOffset = CGSize(width: 0, height: 0)
        mainView.layer.shadowRadius = 3
        mainView.layer.shadowOpacity = 0.5
        dateAddedLabel.text = NetworkManager.sharedInstance.language(key: "dateadded")
        orderStstusLabel.text = NetworkManager.sharedInstance.language(key: "orderstatus")
        commentLabel.text = NetworkManager.sharedInstance.language(key: "comment")
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
