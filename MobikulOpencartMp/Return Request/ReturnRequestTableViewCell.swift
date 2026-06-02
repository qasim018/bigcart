//
//  ReturnRequestTableViewCell.swift
//  OpenCartApplication
//
//  Created by Kunal Parsad on 05/09/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class ReturnRequestTableViewCell: UITableViewCell {
    
    @IBOutlet weak var cellView: UIView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var statusLabelValue: UILabel!
    @IBOutlet weak var dateAddedLabel: UILabel!
    @IBOutlet weak var dateAddedLabelValue: UILabel!
    @IBOutlet weak var orderIdLabel: UILabel!
    @IBOutlet weak var orderIdLabelValue: UILabel!
    @IBOutlet weak var customerLabel: UILabel!
    @IBOutlet weak var customerLabelValue: UILabel!
    @IBOutlet weak var viewButton: UIButton!
    @IBOutlet var returnIdLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
      
        cellView.layer.addBasicShadow(cornerRadius: 10)
        viewButton.layer.addBasicShadow(cornerRadius: 10)
        
    }
    
    override func layoutSubviews() {
        statusLabel.text = "status".localized
        dateAddedLabel.text = "dateadd".localized
        orderIdLabel.text = "orderidd".localized
        customerLabel.text = "customer".localized
        
       // viewButton.setTitle("view".localized, for: .normal)
        
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
     //   cellView.shadowBorder()
    }
}
