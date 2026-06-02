//
//  bothSideArrow.swift
//  bigcart
//
//  Created by Reham Ayman on 29/10/2023.
//

import UIKit




class bothSideArrow : UIImageView {
    
   
    
    // MARK: - override -
    override func awakeFromNib() {
        super.awakeFromNib()
        
        
        if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
            if languageCode == "ar"{
                
                self.transform = CGAffineTransformMakeScale(-1.0, 1.0)
            }
            
            
        }}
    
  
}

class backButtonArrow : UIButton {
    
   
    
    // MARK: - override -
    override func awakeFromNib() {
        super.awakeFromNib()
        
        
        if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
            if languageCode == "en"{
                
                self.transform = CGAffineTransformMakeScale(-1.0, 1.0)
            }
            
            
        }}
    
  
}
