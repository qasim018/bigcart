//
//  SearchOptionAddTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 15/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class SearchOptionAddTableViewCell: UITableViewCell {

    @IBOutlet weak var superView: UIView!
    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var addBtn: UIButton!
    
    static var nib:UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    static var identifier: String {
        return String(describing: self)
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        superView.layer.masksToBounds = false
        superView.layer.shadowColor = UIColor.black.cgColor
        superView.layer.shadowOpacity = 0.1
        superView.layer.shadowOffset = CGSize(width: 1, height: 1)
        superView.layer.shadowRadius = 0.5
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
}
