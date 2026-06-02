//
//  addedOffersCell.swift
//  bigcart
//
//  Created by Reham Ayman on 01/11/2023.
//

import UIKit

class addedOffersCell: UITableViewCell {
    @IBOutlet weak var oldPrice: UILabel!
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var selllerImage: UIImageView!
   
    @IBOutlet weak var addToCart: UIButton!
    
    @IBOutlet weak var price: UILabel!
    
    @IBOutlet weak var sellerName: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        selllerImage.layer.addBasicShadow(cornerRadius: 8)
        addToCart.layer.addBasicShadow(cornerRadius: 8)
        mainView.layer.addBasicShadow(cornerRadius: 10 )
        self.selectionStyle = .none
        
        
        let attributeString = NSMutableAttributedString(string: "")
        attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
        self.oldPrice.attributedText = attributeString
        
        
    }



}
