//
//  DownloadTableViewCell.swift
//  OpenCartApplication
//
//  Created by Kunal Parsad on 04/09/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class DownloadTableViewCell: UITableViewCell {
    
    @IBOutlet weak var orderID: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var nameValue: UILabel!
    @IBOutlet weak var sizeLabel: UILabel!
    @IBOutlet weak var sizeValue: UILabel!
    @IBOutlet weak var dateValue: UILabel!
    @IBOutlet weak var downloadButton: UIButton!
    @IBOutlet weak var dateLabel1: UILabel!
    @IBOutlet weak var containerView: UIView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    override func layoutSubviews() {
        nameLabel.text = "name".localized
        sizeLabel.text = "size".localized
        dateLabel1.text = "date".localized
        downloadButton.setTitle("downloads".localized, for: .normal)
        containerView.layer.cornerRadius = 2
        containerView.layer.shadowOffset = CGSize(width: 0, height: 0)
        containerView.layer.shadowRadius = 3
        containerView.layer.shadowOpacity = 1
        containerView.layer.shadowColor = UIColor.darkGray.cgColor
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        containerView.layer.shadowColor = UIColor.darkGray.cgColor
    }
    
}
