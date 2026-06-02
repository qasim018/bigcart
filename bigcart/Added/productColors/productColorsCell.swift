//
//  productColorsCell.swift
//  bigcart
//
//  Created by Reham Ayman on 03/11/2023.
//

import UIKit

class productColorsCell: UICollectionViewCell {
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var productImage: UIImageView!
    
    var isSelectedd : Bool = false
    var action: (() -> Void)?
    
    var UnSelect: (() -> Void)?
    
   
    @IBAction func cellAction(_ sender: UIButton) {
      //  if isSelectedd {
        //    self.UnSelect?()
       // } else {
            self.action?()
     //   }
        
    }
    
    
    
    
    
}
