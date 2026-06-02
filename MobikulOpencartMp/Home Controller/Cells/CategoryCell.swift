//
//  CategoryCell.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 01/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

class CategoryCell: UICollectionViewCell {
    
    @IBOutlet weak var imageView: UIImageView!
    @IBOutlet weak var labelName: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        imageView?.clipsToBounds = true
       
    }
}
