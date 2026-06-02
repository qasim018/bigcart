//
/**
YukCatering
@Category Webkul
@author Webkul <support@webkul.com>
FileName: HeadingSellCell.swift
Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
@license   https://store.webkul.com/license.html
*/

import UIKit

class HeadingSellCell: UITableViewCell {
@IBOutlet var name: UILabel!
@IBOutlet var viewAllButton: UIButton!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        viewAllButton.setTitle("viewall".localized, for: .normal)
        contentView.backgroundColor = UIColor.white
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
