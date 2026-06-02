//
//  ProfileTableViewCell.swift
//  Magento2V4Theme
//
//  Created by kunal on 10/02/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class ProfileTableViewCell: UITableViewCell {
    
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var profileName: UILabel!
    @IBOutlet weak var profileEmail: UILabel!
    @IBOutlet weak var profileBannerImage: UIImageView!
    @IBOutlet weak var visualView: UIVisualEffectView!
    @IBOutlet var editView: UIVisualEffectView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        profileImage.layer.cornerRadius = 20
        profileImage.layer.masksToBounds = true
        
        
        visualView.layer.cornerRadius = 15
        profileBannerImage.layer.cornerRadius = 15
        
        visualView.clipsToBounds = true
        profileBannerImage.clipsToBounds = true
       
        
        
        editView.layer.cornerRadius = 5;
        editView.layer.masksToBounds = true
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
