//
//  addedFilterCell.swift
//  bigcart
//
//  Created by Reham Ayman on 26/10/2023.
//

import UIKit

class addedFilterCell: UITableViewCell {
    
    
    @IBOutlet weak var chekmarkImage: UIImageView!
    
    @IBOutlet weak var filterName: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        self.chekmarkImage.isHidden = true
        
    }
    
    
    
    override func setSelected(_ selected: Bool, animated: Bool) {
           super.setSelected(selected, animated: animated)
        self.filterName.textColor = selected ?  UIColor.black : UIColor.gray
        self.contentView.backgroundColor = selected ?  UIColor(named: "select") : UIColor.white
        self.chekmarkImage.isHidden = selected ?  false   :  true
       }
    
    
    

}
