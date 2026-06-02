//
/**
 DondoloMarket
 @Category Webkul
 @author Webkul <support@webkul.com>
 FileName: CollectionFilterCell.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license   https://store.webkul.com/license.html
 */

import UIKit

class CollectionFilterCell: UITableViewCell {
    @IBOutlet var mainView: UIView!
    @IBOutlet var currentCategoryButton: UIButton!
    @IBOutlet var name: UILabel!
    @IBOutlet var childrenButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        currentCategoryButton.layer.cornerRadius = 15;
        currentCategoryButton.layer.masksToBounds = true
        currentCategoryButton.layer.borderWidth = 0.5
        currentCategoryButton.layer.borderColor = UIColor.lightGray.cgColor
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        currentCategoryButton.layer.borderColor = UIColor.darkGray.cgColor
    }
}
