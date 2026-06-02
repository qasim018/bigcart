//
//  BillingAddressTVCell.swift
//  bigcart
//
//  Created by Muhammad Qasim on 23/12/2024.
//

import UIKit

class BillingAddressTVCell: UITableViewCell {

    @IBOutlet weak var shippingAddress: UILabel!
    @IBOutlet weak var shippingAddressLabel: UILabel!
    @IBOutlet weak var changeAddressButton: UIButton!
    @IBOutlet weak var signInViewHeight: NSLayoutConstraint!
    @IBOutlet weak var signInView: UIView!
    
    
    var changeAddressTapped: (()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    func setupViewBillingAddress(billingAddress: String) {

        changeAddressButton.isHidden = billingAddress == ""
        
        shippingAddressLabel.text = "DELIVERY ADDRESS" //"billingaddress".localized
        changeAddressButton.setTitle("changeaddress".localized, for: .normal)
        shippingAddress.text = billingAddress
        self.signInView.layer.addBasicShadow(cornerRadius: 10)
        self.signInViewHeight.constant = (shippingAddress.text?.height(withConstrainedWidth: SCREEN_WIDTH - 40, font: UIFont.systemFont(ofSize: 15)))! + 70
        
        self.changeAddressButton.layer.addBasicShadow(cornerRadius: 15)
        self.changeAddressButton.titleEdgeInsets = UIEdgeInsets(top: 0,left: 10,bottom: 0,right: 10)
    }
    
    
    func setupViewShippingAddress(shippingaddress: String) {
        
        changeAddressButton.isHidden = shippingaddress == ""
        
        shippingAddressLabel.text = "shippingaddress".localized
        changeAddressButton.setTitle("changeaddress".localized, for: .normal)
        shippingAddress.text = shippingaddress
        self.signInView.layer.addBasicShadow(cornerRadius: 10)
        self.signInViewHeight.constant = (shippingAddress.text?.height(withConstrainedWidth: SCREEN_WIDTH - 40, font: UIFont.systemFont(ofSize: 15)))! + 70
        
        self.changeAddressButton.layer.addBasicShadow(cornerRadius: 15)
        self.changeAddressButton.titleEdgeInsets = UIEdgeInsets(top: 0,left: 10,bottom: 0,right: 10)
    }
    
    
    @IBAction func ChangeAddressClick(_ sender: UIButton) {
        changeAddressTapped?()
    }
}
