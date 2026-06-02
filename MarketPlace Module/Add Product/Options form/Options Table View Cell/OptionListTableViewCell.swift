//
//  OptionListTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 11/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class OptionListTableViewCell: UITableViewCell {

    @IBOutlet weak var superView: UIView!
    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var removeBtn: UIButton!
    
    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib : UINib  {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    var item: String?   {
        didSet  {
            
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        superView.shadowBorder()
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        superView.shadowBorder()
    }
    
    @IBAction func removeBtnClicked(_ sender: UIButton) {
        
    }
}
