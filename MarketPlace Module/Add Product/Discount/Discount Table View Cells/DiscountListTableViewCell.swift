//
//  DiscountListTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 04/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class DiscountListTableViewCell: UITableViewCell {

    @IBOutlet weak var superViewDiscount: UIView!
    @IBOutlet weak var customerGroupTitle : UILabel!
    @IBOutlet weak var customerGroupVal : UILabel!
    @IBOutlet weak var priceTitle : UILabel!
    @IBOutlet weak var priceVal : UILabel!
    @IBOutlet weak var qtyTitle : UILabel!
    @IBOutlet weak var qtyVal : UILabel!
    @IBOutlet weak var priorityTitle : UILabel!
    @IBOutlet weak var priorityVal : UILabel!
    @IBOutlet weak var startDateTitle : UILabel!
    @IBOutlet weak var startDateVal : UILabel!
    @IBOutlet weak var endDateTitle : UILabel!
    @IBOutlet weak var endDateval : UILabel!
    
    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib: UINib   {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    var discountDataModel : DiscountDataModel?  {
        didSet  {
            customerGroupVal.text = discountDataModel?.getCustomerGroupNameFromId(customerGroupId: (discountDataModel?.product_discounts[customerGroupVal.tag].customer_group_id)!)
            priceVal.text = discountDataModel?.product_discounts[customerGroupVal.tag].price
            qtyVal.text = discountDataModel?.product_discounts[customerGroupVal.tag].quantity
            priorityVal.text = discountDataModel?.product_discounts[customerGroupVal.tag].priority
            startDateVal.text = discountDataModel?.product_discounts[customerGroupVal.tag].date_start
            endDateval.text = discountDataModel?.product_discounts[customerGroupVal.tag].date_end
        }
    }
    
    var specialDataModel : SpecialDataModel?  {
        didSet  {
            customerGroupVal.text = specialDataModel?.getCustomerGroupNameFromId(customerGroupId: (specialDataModel?.product_special[customerGroupVal.tag].customer_group_id)!)
            priceVal.text = specialDataModel?.product_special[customerGroupVal.tag].price
            priorityVal.text = specialDataModel?.product_special[customerGroupVal.tag].priority
            startDateVal.text = specialDataModel?.product_special[customerGroupVal.tag].date_start
            endDateval.text = specialDataModel?.product_special[customerGroupVal.tag].date_end
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        superViewDiscount.shadowBorder()
        superViewDiscount.layer.borderWidth = 1.0
        superViewDiscount.layer.cornerRadius = 5.0
        
        customerGroupTitle.text = "customergroup".localised
        priceTitle.text = "price".localised
        qtyTitle.text = "quantity".localised
        priorityTitle.text = "priority".localised
        startDateTitle.text = "startdate".localised
        endDateTitle.text = "enddate".localised
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        superViewDiscount.shadowBorder()
    }
}
