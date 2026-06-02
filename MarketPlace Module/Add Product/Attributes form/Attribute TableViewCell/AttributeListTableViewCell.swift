//
//  AttributeListTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 03/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class AttributeListTableViewCell: UITableViewCell {
    
    @IBOutlet weak var attributeName: UILabel!
    @IBOutlet weak var editBtn: UIButton!
    var delegate: MoveController?
    
    override func awakeFromNib() {
        super.awakeFromNib()

    }
    
    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib: UINib   {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    @IBAction func editBtnClicked(_ sender: UIButton)   {
        delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: sender.tag, controller: AllControllers.addEditAttributeViewController)
    }
}
