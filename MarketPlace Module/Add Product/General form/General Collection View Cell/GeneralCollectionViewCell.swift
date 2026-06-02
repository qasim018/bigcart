//
//  GeneralCollectionViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 30/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class GeneralCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var langName: UILabel!
   
    @IBOutlet weak var mainView: UIView!
    
    var selectedIndex : Int?    {
        didSet{
            if selectedIndex == langName.tag    {
                
                self.mainView.backgroundColor = UIColor(named: "select")
                
            }else{
              
                self.mainView.backgroundColor = UIColor.systemGray4
                
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        mainView.layer.addBasicShadow(cornerRadius: 10)
        langName.text = ""
    }
    
    static var identifier : String  {
        return String(describing: self)
    }
    
    static var nib: UINib   {
        return UINib(nibName: identifier, bundle: nil)
    }
}
