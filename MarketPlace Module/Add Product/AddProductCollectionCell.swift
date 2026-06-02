//
//  AddProductCollectionCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 17/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class AddProductCollectionCell: UICollectionViewCell {

    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var requiredView: UIView!
    
    var isRequried: Bool! {
        willSet {
            requiredView.isHidden = !newValue
            if newValue {
                requiredView.backgroundColor = .systemRed
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.mainView.layer.addBasicShadow(cornerRadius: 8)
        requiredView.layer.cornerRadius = requiredView.bounds.height / 2
        title.textColor = UIColor.white
    }

    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib: UINib   {
        return UINib(nibName: identifier, bundle: nil)
    }
}
