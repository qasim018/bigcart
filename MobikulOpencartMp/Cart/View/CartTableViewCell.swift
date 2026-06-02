//
//  CartTableViewCell.swift
//  Magento2MobikulNew
//
//  Created by Kunal Parsad on 29/08/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

protocol UpdateCartHandlerDelegate {
    func updateAPICall()
}



import UIKit

class CartTableViewCell: UITableViewCell {
    
    @IBOutlet weak var productName: UILabel!
    @IBOutlet weak var qtyTextField: UITextField!
    @IBOutlet weak var priceValue: UILabel!
    @IBOutlet weak var subTotalValue: UILabel!
    @IBOutlet weak var removeButton: UIButton!
    @IBOutlet weak var productImageView: UIImageView!
    @IBOutlet weak var qtyLabel: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var subtotalLabel: UILabel!
  //  @IBOutlet weak var qtyStepper: UIStepper!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet var extraLabel: UILabel!
    @IBOutlet var stockMessageLabel: UILabel!
    @IBOutlet weak var plus: UIButton!
    @IBOutlet var updateIndicator: UIActivityIndicatorView!
    @IBOutlet var arTag: UIImageView!
    @IBOutlet weak var low: UIButton!
    @IBOutlet weak var moveToWishlistBtn: UIButton!
    var delegate:UpdateCartHandlerDelegate!
    var myCartViewModel:CartViewModel!
    var stepTag : Int = 0
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.cornerRadius = 10
        mainView.shadowBorder()
       // qtyStepper.tintColor = Colors.ACCENT_COLOR
        stockMessageLabel.text = ""
        removeButton.setTitle("RemoveItem".localized, for: .normal)
        moveToWishlistBtn.setTitle("AddToWishlist".localized, for: .normal)
        stockMessageLabel.textColor = UIColor.systemRed
        arTag.isHidden = true
        moveToWishlistBtn.imagePadding(spacing: 8)
        removeButton.imagePadding(spacing: 8)
        qtyLabel.text = "qty".localized
        
        
        if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
            if languageCode == "ar" {
                productName.textAlignment = .right
                extraLabel.textAlignment = .right
            }else {
                productName.textAlignment = .left
                extraLabel.textAlignment = .left
            }
        }
     }
    
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.layer.addBasicShadow(cornerRadius: 10)
    }
    
    override func layoutSubviews() {
        priceLabel.text = "price".localized
      
        subtotalLabel.text = "subtotal".localized
    }
    
    
    
    
    @IBAction func qtyStepAction(_ sender: UIButton) {
        
        let value =   Int(qtyTextField.text ?? "1" )
        switch sender.tag {
        case 0 :
            print("test step tag ")
            print(stepTag)
          
            qtyTextField.text = "\((value ?? 0) + 1 )"
            myCartViewModel.setDataToCartModel(data: "\((value ?? 0) + 1 )", pos: stepTag)
            updateIndicator.startAnimating()
            delegate.updateAPICall()
            
        case 1 :
            
            print("test step tag ")
            print(stepTag)
            qtyTextField.text = "\((value ?? 0)  - 1  )"
            myCartViewModel.setDataToCartModel(data: "\((value ?? 0) - 1 )", pos:  stepTag )
            updateIndicator.startAnimating()
            delegate.updateAPICall()
        default:
            break
        }
    }
    
    
    
//    @IBAction func stepperClick(_ sender: UIStepper) {
//        let value =   String(format:"%d",Int(sender.value))
//        
//        print("🛐🛐🛐🛐")
//        print(value)
//        print(sender.tag)
//        
//        
//        
//        qtyTextField.text = value
//        myCartViewModel.setDataToCartModel(data: value, pos: sender.tag)
//        updateIndicator.startAnimating()
//        delegate.updateAPICall()
//    }
//    
//    
    
    
    
}
