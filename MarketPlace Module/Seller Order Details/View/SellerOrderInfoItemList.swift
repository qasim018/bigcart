//
//  OrderInfoItemList.swift
//  OpenCartMpV3
//
//  Created by kunal on 05/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SellerOrderInfoItemList: UITableViewCell {
    
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var productName: UILabel!
    @IBOutlet weak var priceLabel: UILabel!
    @IBOutlet weak var priceValue: UILabel!
    @IBOutlet weak var qtyLabel: UILabel!
    @IBOutlet weak var qtyValue: UILabel!
    @IBOutlet weak var subtaotalLabel: UILabel!
    @IBOutlet weak var subtotalValue: UILabel!
    @IBOutlet var optionLabel: UILabel!
    @IBOutlet weak var modelLabel: UILabel!
    @IBOutlet weak var modelValue: UILabel!
    @IBOutlet weak var transactionStatusLabel: UILabel!
    @IBOutlet weak var transactionStatusValue: UILabel!
    @IBOutlet weak var orderStatusLabel: UILabel!
    @IBOutlet weak var orderStatusValue: UILabel!
    @IBOutlet weak var trackingNoLabel: UILabel!
    @IBOutlet weak var trackingNoValue: UILabel!
    
    @IBOutlet weak var productSelection: UISwitch!
    @IBOutlet weak var printBtn: UIButton!
    
    var invoiceLink = ""
    var data: SellerOrdersProductModel? {
        didSet {
            self.productName.text = data?.name
            self.priceValue.text = data?.price
            self.qtyValue.text  = data?.quantity
            self.subtotalValue.text = data?.subTotal
            var optionData:String = ""
            for item in data?.option ?? []{
                if optionData != "" {
                 optionData += "\n"
                }
                optionData += item.name+" : "+item.value
            }
            self.optionLabel.text = optionData
            self.modelValue.text = data?.model
            self.transactionStatusValue.text = data?.paid_status
            self.orderStatusValue.text = data?.order_product_status_name
            if data?.tracking != ""{
                self.trackingNoLabel.text = "Tracking Number :".localized
                self.trackingNoValue.text = data?.tracking
            }
            
        }
    }
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.addBasicShadow(cornerRadius: 10)
        priceLabel.text = "price".localized + " :"
        qtyLabel.text = "qty".localized
        subtaotalLabel.text = "subtotal".localized + " :"
        modelLabel.text = "Model".localized + " :"
        transactionStatusLabel.text = "Transaction Status".localized + " :"
        orderStatusLabel.text = "Order Status".localized + " :"
        productSelection.isOn = false
    }
    
    @IBAction func printRecept(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        let vc = (storyBoard.instantiateViewController(withIdentifier: "PrivacyPolicy") as? PrivacyPolicy)!
        vc.urlLink = invoiceLink
        self.viewContainingController()?.navigationController?.pushViewController(vc, animated: true)
        
    }
}
