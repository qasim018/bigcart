//
//  CategoryCellTableViewCell.swift
//  BroPhone
//
//  Created by kunal on 18/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class CategoryCellTableViewCell: UITableViewCell {
    
    @IBOutlet weak var opacityview: UIView!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var image1: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        image1.layer.cornerRadius = 15
       
        image1.layer.masksToBounds = true
        mainView.layer.addBasicShadow(cornerRadius: 1)
        opacityview.layer.cornerRadius = 10 
        //let color = [UIColor.white,UIColor.black]
        //childView.applyGradient(colours:color )
        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
