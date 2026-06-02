//
//  ProductListTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 11/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class ProductListTableViewCell: UITableViewCell {
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var productImg : UIImageView!
    @IBOutlet weak var productName : UILabel!
    
    @IBOutlet weak var qtyTitle : UILabel!
    @IBOutlet weak var qtyVal : UILabel!
    
    @IBOutlet weak var soldTitle : UILabel!
    @IBOutlet weak var soldVal : UILabel!
    
    @IBOutlet weak var earnedTitle : UILabel!
    @IBOutlet weak var earnedVal : UILabel!
    
    @IBOutlet weak var priceTitle : UILabel!
    @IBOutlet weak var priceVal : UILabel!
    
    @IBOutlet weak var modelTitle : UILabel!
    @IBOutlet weak var modelVal : UILabel!
    
    @IBOutlet weak var statusTitle : UILabel!
    @IBOutlet weak var statusVal : UILabel!
    
    @IBOutlet weak var editBtn: UIButton!
    @IBOutlet weak var deleteBtn: UIButton!
    
    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib : UINib  {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    var productListDataModel : ProductListDataModel?    {
        didSet  {
            
            productImg.image = #imageLiteral(resourceName: "image")
            
            productImg.loadImageFrom(url:productListDataModel?.thumb ?? "" , dominantColor: "000000")
            
            productName.text = productListDataModel?.name == "" ? " " : productListDataModel?.name
            qtyVal.text = productListDataModel?.quantity == "" ? " " : productListDataModel?.quantity
            soldVal.text = productListDataModel?.sold == "" ? " " : productListDataModel?.sold
            earnedVal.text = productListDataModel?.totalearn == "" ? " " : productListDataModel?.totalearn
            priceVal.text = productListDataModel?.price == "" ? " " : productListDataModel?.price
            modelVal.text = productListDataModel?.model == "" ? " " : productListDataModel?.model
            
            if productListDataModel?.status == true{
                statusVal.text = "enabled".localised
            }else{
                statusVal.text = "disabled".localised
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        qtyTitle.text = "quantity".localised
        soldTitle.text = "sold".localised
        earnedTitle.text = "earned".localised
        priceTitle.text = "priceadd".localised
        modelTitle.text = "model".localised
        statusTitle.text = "statusadd".localised
        editBtn.setTitle("edit".localised, for: .normal)
        deleteBtn.setTitle("delete".localised, for: .normal)
        
        deleteBtn.layer.addBasicShadow(cornerRadius: 8)
        editBtn.layer.addBasicShadow(cornerRadius: 8)
        mainView.layer.addBasicShadow(cornerRadius: 10)
    }
    
 
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
}
