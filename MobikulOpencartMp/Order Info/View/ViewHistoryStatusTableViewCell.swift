//
//  ViewHistoryStatusTableViewCell.swift
//  ALWARAQ
//
//  Created by vishal verma on 03/10/19.
//  Copyright © 2019 Webkul. All rights reserved.
//

import UIKit

class ViewHistoryStatusTableViewCell: UITableViewCell {
    
    @IBOutlet var status: UILabel!
    @IBOutlet var comment: UILabel!
    @IBOutlet var dateAdded: UILabel!
    
    static var reuseIdentifier: String{
        return String(describing: self)
    }
    
    static var nib : UINib{
        return UINib(nibName: reuseIdentifier, bundle: nil)
    }
    
    var data: OrderHistoryInfoModel! {
        didSet {
            dateAdded.text = data.dateAdded
            status.text = data.status
            comment.text = data.comment.html2String
        }
    }
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        dateAdded.layer.borderWidth = 1.0
        comment.layer.borderWidth = 1.0
        status.layer.borderWidth = 1.0
        
        dateAdded.font = UIFont.systemFont(ofSize: 12.0, weight: .regular)
        status.font = UIFont.systemFont(ofSize: 12.0, weight: .regular)
        comment.font = UIFont.systemFont(ofSize: 12.0, weight: .regular)
        
        dateAdded.layer.borderColor = UIColor.lightGray.cgColor
        comment.layer.borderColor = UIColor.lightGray.cgColor
        status.layer.borderColor = UIColor.lightGray.cgColor
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        dateAdded.layer.borderColor = UIColor.lightGray.cgColor
        comment.layer.borderColor = UIColor.lightGray.cgColor
        status.layer.borderColor = UIColor.lightGray.cgColor
    }
}
