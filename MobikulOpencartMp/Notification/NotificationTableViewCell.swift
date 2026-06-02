//
//  NotificationTableViewCell.swift
//  Magento2MobikulNew
//
//  Created by Kunal Parsad on 04/08/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

class NotificationTableViewCell: UITableViewCell {
    
    
    @IBOutlet weak var titleText: UILabel!
    @IBOutlet weak var contentsText: UILabel!
    @IBOutlet var notificationImage: UIImageView!
    @IBOutlet var mainView: UIView!
    @IBOutlet var imageHeight: NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.addBasicShadow(cornerRadius: 15 )
        imageHeight.constant = SCREEN_WIDTH/2
        notificationImage.layer.cornerRadius = 10
        notificationImage.layer.masksToBounds = true 
    }
}
