//
//  bagEmptyView.swift
//  bigcart
//
//  Created by Reham Ayman on 24/10/2023.
//

import UIKit

class bagEmptyView: UIView {

 
    override init(frame: CGRect) {
        super.init(frame: frame)
        self.commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        self.commonInit()
    }
    
    private func commonInit(){
        Bundle.main.loadNibNamed("bagEmptyView", owner: self, options: nil)
      
    }
    
    
    

}
