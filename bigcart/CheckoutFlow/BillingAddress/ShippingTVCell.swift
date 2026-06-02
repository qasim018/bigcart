//
//  ShippingTVCell.swift
//  bigcart
//
//  Created by Muhammad Qasim on 25/12/2024.
//

import UIKit

class ShippingTVCell: UITableViewCell {

    @IBOutlet weak var tableview: UITableView!
    @IBOutlet weak var labelShipment: UILabel!
    @IBOutlet weak var labelErrorMessage: UILabel!
    @IBOutlet weak var buttonContinue: UIButton!
    @IBOutlet weak var tableViewHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var viewBack: UIView!
    
    var shipmentMethodViewModel:ShipmentMethodViewModel?
    var continueTapped : ((ShipmentMethodViewModel?)->())?
    var clearNextCotent : (()->())?
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        viewBack.layer.addBasicShadow(cornerRadius: 10)

    }
    
    func setupView(shippingmethod: ShipmentMethodViewModel?) {
        
        
        shipmentMethodViewModel = shippingmethod
        
        
        if shipmentMethodViewModel?.errorMessage != "" {
            labelErrorMessage.text = shipmentMethodViewModel?.errorMessage ?? ""
        }
        else {
            labelErrorMessage.text = ""
        }
        
        
        tableview.delegate = self
        tableview.dataSource = self
        tableview.register(UINib(nibName: "PaymentTableViewCell", bundle: nil),
                           forCellReuseIdentifier: "PaymentTableViewCell")
        tableview.register(UINib(nibName: "CommentCell", bundle: nil),
                           forCellReuseIdentifier: "CommentCell")
        tableview.rowHeight = UITableView.automaticDimension
        tableview.estimatedRowHeight = 170
        tableview.separatorColor = UIColor.clear
        tableview.reloadData()
        adjustTableViewHeight()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
    @objc
    func writeComment(textField: UITextField) {
        shipmentMethodViewModel?.commentMessage = textField.text!
    }
    
    func adjustTableViewHeight() {
        // Adjust the table view height constraint to match its content size
        tableview.layoutIfNeeded()
        tableViewHeightConstraint.constant = tableview.contentSize.height
    }
    
    @IBAction func buttonContinue(_ sender: UIButton) {
        continueTapped?(shipmentMethodViewModel)
    }
    
}

extension ShippingTVCell: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0{
            return shipmentMethodViewModel?.getShipmentMethod.count ?? 0
        }else{
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell:PaymentTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PaymentTableViewCell") as! PaymentTableViewCell

            let costText = shipmentMethodViewModel?.getShipmentMethod[indexPath.row].shipmentCost ?? ""
            let productName = shipmentMethodViewModel?.getShipmentMethod[indexPath.row].shipNewTitle ?? ""
            let productTitle =  shipmentMethodViewModel?.getShipmentMethod[indexPath.row].shipmentTitle.stripOutHtml() ?? ""
            let mainText =  productName + "\n" +  productTitle  +  "\n" + costText
            let range = (mainText as NSString).range(of: costText )
            let titleRange = (mainText as NSString).range(of: productName )
            let shipentTypeRange =  (mainText as NSString).range(of: productTitle )
            let mutableAttributedString = NSMutableAttributedString.init(string: mainText)
            mutableAttributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.systemGreen, range: range)

            mutableAttributedString.addAttribute(NSAttributedString.Key.font, value: UIFont(name: "URWDINArabic-Bold", size: 12 )!  , range: titleRange)
            mutableAttributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.darkGray, range: titleRange)
            mutableAttributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.darkGray, range: shipentTypeRange)
            
            cell.methodDescription.attributedText = mutableAttributedString
            
            cell.paymentIconWidth.constant = 0
            

            if self.shipmentMethodViewModel?.errorMessage == ""  {
                
                
                if shipmentMethodViewModel?.getShipmentMethod[indexPath.row].selected ?? false  == false {
                    cell.roundImageView.backgroundColor = .white
                } else {
                    cell.roundImageView.backgroundColor = UIColor(named: "MainColor")
                }
                
//                cell.roundImageView.backgroundColor =  ((shipmentMethodViewModel?.getShipmentMethod[indexPath.row].selected) != nil) ?  UIColor(named: "MainColor") :   .white
            } else {
                cell.roundImageView.backgroundColor = .white
            }
               

            return cell
        } else {
            
            let cell:CommentCell = tableView.dequeueReusableCell(withIdentifier: "CommentCell") as! CommentCell
            cell.commentField.addTarget(self, action: #selector(self.writeComment), for: UIControl.Event.editingChanged)
            cell.commentField.text = self.shipmentMethodViewModel?.commentMessage
            return cell
        }
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        
        if self.shipmentMethodViewModel?.errorMessage == "" {
            
            self.clearNextCotent?()
            
            ///1. ONLY WHEN INITALLY NOT SELECTED
            if !(shipmentMethodViewModel?.getShipmentMethod[indexPath.row].selected ?? false) {
                
                
                
                ///2. select the selected index
                shipmentMethodViewModel?.getShipmentMethod[indexPath.row].selected = true
                
                ///3. check if similar sellerid with different index have selected then un select that
                let Id = shipmentMethodViewModel?.getShipmentMethod[indexPath.row].shipSeellerId
                
                if let shipmentMethod = shipmentMethodViewModel?.getShipmentMethod {
                    
                    for (indexx, shipment) in shipmentMethod.enumerated() {
                        
                        if shipment.selected && Id == shipment.shipSeellerId ?? "" && indexx != indexPath.row {
                            shipmentMethodViewModel?.getShipmentMethod[indexx].selected = false
                        }
                    }
                }
            } else {
                shipmentMethodViewModel?.getShipmentMethod[indexPath.row].selected = false
            }
            
            ///3. CHECK IF FROM SIMILAR SELLER IDs, SELECT ONLY ONE AND FOR OTHERS SELECT ALL
            
            let state = checkShipmentSelection(models: shipmentMethodViewModel!.getShipmentMethod)
            if state {
                self.buttonContinue.backgroundColor = UIColor.black
                self.buttonContinue.isEnabled = true
                
            }else {
                self.buttonContinue.isEnabled = false
                self.buttonContinue.backgroundColor = UIColor.lightGray
            }
        }
        self.tableview.reloadData()
    }
    
    
    func checkShipmentSelection(models: [ShipmentMethodModel]) -> Bool {
        // Check if all objects have selected = true
        let allSelected = models.allSatisfy { $0.selected }
        if allSelected {
            return true
        }

        // Group by shipSeellerId and ensure at least one object in each group is selected
        let groupedBySellerId = Dictionary(grouping: models, by: { $0.shipSeellerId })
        
        for (_, group) in groupedBySellerId {
            if !group.allSatisfy({ !$0.selected }) {
                continue
            } else {
                return false
            }
        }

        // If all grouped conditions are satisfied, return true
        return true
    }
}
