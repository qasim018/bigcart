//
//  ConfirmationTVCell.swift
//  bigcart
//
//  Created by Muhammad Qasim on 27/12/2024.
//

import UIKit

class ConfirmationTVCell: UITableViewCell {

    
    @IBOutlet weak var viewBack: UIView!
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet weak var labelpaymentMethod: UILabel!
//    @IBOutlet weak var buttonContinue: UIButton!
    @IBOutlet weak var tableViewHeightConstraint: NSLayoutConstraint!
    
    var isShipmentThere:Bool = true
    var orderReviewViewModel:OrderReviewViewModel?
    
//    var continueTapped : (()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        viewBack.layer.addBasicShadow(cornerRadius: 10)

    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
    
    func setupView(orderReviewViewModelValue: OrderReviewViewModel?, isShipmentTher : Bool) {
      
        orderReviewViewModel = orderReviewViewModelValue
        isShipmentThere = isShipmentTher
        
        tableview.delegate = self
        tableview.dataSource = self
        
        tableview.register(UINib(nibName: "ItemListTableViewCell", bundle: nil), forCellReuseIdentifier: "ItemListTableViewCell")
        tableview.register(UINib(nibName: "OrderSummaryCell", bundle: nil), forCellReuseIdentifier: "OrderSummaryCell")
        tableview.register(UINib(nibName: "AddressesTableViewCell", bundle: nil), forCellReuseIdentifier: "AddressesTableViewCell")
        tableview.register(UINib(nibName: "PriceCellTableViewCell", bundle: nil), forCellReuseIdentifier: "PriceCellTableViewCell")
        
        tableview.rowHeight = UITableView.automaticDimension
        tableview.estimatedRowHeight = 170
        tableview.separatorColor = UIColor.clear
        tableview.reloadData()
        adjustTableViewHeight()
    }
    
    func adjustTableViewHeight() {
        // Adjust the table view height constraint to match its content size
        tableview.layoutIfNeeded()
        tableViewHeightConstraint.constant = tableview.contentSize.height
    }
    
//    @IBAction func buttonContinue(_ sender: UIButton) {
//        continueTapped?()
//    }
    
}

extension ConfirmationTVCell: UITableViewDelegate, UITableViewDataSource {
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return orderReviewViewModel?.bank_instruction != "" ? 7 : 6
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if section == 0{
            return orderReviewViewModel?.getTotalProducts.count ?? 0
        }else if section == 1{
            return orderReviewViewModel?.getTotalAmount.count ?? 0
        }else if section == 3 || section == 5{
            if isShipmentThere {
                return 1
            }else{
                return 0
            }
        }
        else{
            return 1;
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.section == 0{
            let cell:ItemListTableViewCell = tableView.dequeueReusableCell(withIdentifier: "ItemListTableViewCell") as! ItemListTableViewCell
            
            if let orderReview = orderReviewViewModel?.getTotalProducts[indexPath.row] {
                
                cell.name.text = orderReview.productName
                cell.priceValue.text = orderReview.price
                cell.qtyValue.text  = orderReview.quantity
                cell.subTotalValue.text = orderReview.subTotal
                cell.productImage.loadImageFrom(url: orderReview.image , dominantColor: "fffff")
                
                var optionData:String = ""
                for data in orderReview.option {
                    optionData += data.name+" : "+data.value + "\n"
                }
                if !optionData.isEmpty {
                    optionData.removeLast(2)
                }
                cell.optionDataLabel.text = optionData
            }
            
            return cell
        }
        else if indexPath.section == 1{
            let cell:PriceCellTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PriceCellTableViewCell") as! PriceCellTableViewCell
            cell.title.text = orderReviewViewModel?.getTotalAmount[indexPath.row].title
            cell.value.text = orderReviewViewModel?.getTotalAmount[indexPath.row].text
          
        
            return cell;
            
        }else if indexPath.section == 2{
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderReviewViewModel?.getBillingAddress
            cell.title.text =  NetworkManager.sharedInstance.language(key: "billingaddress")
            return cell
        }else if indexPath.section == 3 {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderReviewViewModel?.getShippingAdress
            cell.title.text =   NetworkManager.sharedInstance.language(key: "shippingaddress")
            return cell
        }else if indexPath.section == 4 {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderReviewViewModel?.getPaymentMethodData
            cell.title.text = NetworkManager.sharedInstance.language(key: "payment")
            
            
            
            return cell
        }else if indexPath.section == 5 {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderReviewViewModel?.getShipmentMethodData
          
            return cell
        } else {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderReviewViewModel?.bank_instruction
            cell.title.text = NetworkManager.sharedInstance.language(key: "shipment")
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == 0{
            return  "" //NetworkManager.sharedInstance.language(key: "itemlist")
        }else if section == 1{
            return NetworkManager.sharedInstance.language(key: "ordersummary")
        }else if section == 2{
            return "" //NetworkManager.sharedInstance.language(key: "billingaddress")
        }else if section == 3 {
            if isShipmentThere{
                return ""  //NetworkManager.sharedInstance.language(key: "shippingaddress")
            }else{
                return ""
            }
        }else if section == 4 {
            return "" // NetworkManager.sharedInstance.language(key: "payment")
        }else if section == 6 {
            return NetworkManager.sharedInstance.language(key: "bankTransferInstruction")
        }else {
            if isShipmentThere{
                return NetworkManager.sharedInstance.language(key: "shipment")
            }else{
                return ""
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat{
        if section == 3 || section == 5 {
            if isShipmentThere{
                return 40
            }else{
                return CGFloat.leastNonzeroMagnitude
            }
        }else{
            return 40.00
        }
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return CGFloat.leastNonzeroMagnitude
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1{
            return 40
        }
        else{
            return UITableView.automaticDimension
        }
    }
}
