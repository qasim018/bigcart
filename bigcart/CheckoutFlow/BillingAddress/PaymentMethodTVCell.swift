//
//  PaymentMethodTVCell.swift
//  bigcart
//
//  Created by Muhammad Qasim on 26/12/2024.
//

import UIKit

class PaymentMethodTVCell: UITableViewCell {
    
    @IBOutlet weak var viewBack: UIView!
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet weak var labelpaymentMethod: UILabel!
//    @IBOutlet weak var buttonContinue: UIButton!
    @IBOutlet weak var tableViewHeightConstraint: NSLayoutConstraint!
    
    var paymentMethodViewModel :PaymentMethodViewModel?
    
    var isTabbyAvailable = true
    var tabbyMessageKey : String = ""
    var paymentId:String = ""
    var isAgree:Bool = true
    var continueTapped : ((String, Bool) -> ())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        viewBack.layer.addBasicShadow(cornerRadius: 10)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
    func setupView(paymentMethodViewModels:PaymentMethodViewModel?,  TabbyAvailable: Bool, tabbymessageKey:String = "") {
        
        isTabbyAvailable = TabbyAvailable
        tabbyMessageKey = tabbymessageKey
        paymentMethodViewModel = paymentMethodViewModels
        tableview.delegate = self
        tableview.dataSource = self
        
        tableview.register(UINib(nibName: "PaymentTableViewCell", bundle: nil), forCellReuseIdentifier: "PaymentTableViewCell")
        tableview.register(UINib(nibName: "CommentCell", bundle: nil), forCellReuseIdentifier: "CommentCell")
        tableview.register(UINib(nibName: "PrivacyTableViewCell", bundle: nil), forCellReuseIdentifier: "PrivacyTableViewCell")
        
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
    
    
    @objc func showPrivacyMessage(sender: UIButton){
//        self.performSegue(withIdentifier: "privacy", sender: self)
    }
    
    @objc func switchClick(sender: UISwitch){
        if sender.isOn{
            isAgree = true
        }else{
            isAgree = false
        }
    }
    
    @objc func writeComment(textField: UITextField) {
        paymentMethodViewModel?.commentMessage = textField.text ?? ""
    }
    
//    @IBAction func buttonContinue(_ sender: UIButton) {
//        
//    }
    
}

// MARK:- Table View Methods
extension PaymentMethodTVCell: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if section == 0{
            return paymentMethodViewModel?.getPaymentMethod.count ?? 0
        }else{
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0{
            let cell:PaymentTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PaymentTableViewCell") as! PaymentTableViewCell
           
            cell.methodDescription.text = paymentMethodViewModel?.getPaymentMethod[indexPath.row].paymentTitle ?? ""
            let paymentCode = paymentMethodViewModel?.getPaymentMethod[indexPath.row].paymentCode ?? ""
            if paymentCode == "tabby_installments" {
                cell.payIcon.image = UIImage(named: "tabby")
                
                if self.isTabbyAvailable == false {
                //    cell.mqinView.backgroundColor = .lightGray.withAlphaComponent(0.2)
                  //  cell.methodDescription.textColor = .red
                    if tabbyMessageKey ==  "under_limit" { //  "order_amount_too_low" {
                        
                        cell.methodDescription.text = "The purchase amount is below the minimum amount required to use Tabby, try adding more items or use another payment method".localized
                        
                    } else if  tabbyMessageKey ==   "not_enough_limit"   {   //"order_amount_too_high" {
                        cell.methodDescription.text = "This purchase is above your current spending limit with Tabby, try a smaller cart or use another payment method".localized
                        
                    } else {
                        
                        cell.methodDescription.text =  "Sorry, Tabby is unable to approve this purchase. Please use an alternative payment method for your order.".localized
                    }
                }
                                
                
            } else if  paymentCode ==  "paytabs_creditcard" {
                cell.payIcon.image = UIImage(named: "visa")
            } else if paymentCode == "paytabs_mada" {
                cell.payIcon.image = UIImage(named: "Mada_Logo 1")
            } else if paymentCode == "paytabs_applepay" {
                cell.payIcon.image = UIImage(named: "Apple_Pay_Mark_RGB_041619 1")
            } else if paymentCode == "paytabs_stcpay" {
                cell.payIcon.image = UIImage(named: "Stc_pay 1")
            } else if paymentCode == "tamarapay" {
                cell.payIcon.image = UIImage(named: "tamara")
            }
            
            if paymentId == paymentMethodViewModel?.getPaymentMethod[indexPath.row].paymentCode ?? "" {
                cell.roundImageView.backgroundColor = UIColor(named: "MainColor")
            }else{
                cell.roundImageView.backgroundColor = .white
            }
            return cell
        }else if indexPath.section == 1{
            let cell:CommentCell = tableView.dequeueReusableCell(withIdentifier: "CommentCell") as! CommentCell
            cell.commentField.addTarget(self, action: #selector(self.writeComment), for: UIControl.Event.editingChanged)
            cell.commentField.text = self.paymentMethodViewModel?.commentMessage ?? ""
            return cell
        } else {
            let cell:PrivacyTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PrivacyTableViewCell") as! PrivacyTableViewCell
            cell.privacyMessage.addTarget(self, action: #selector(showPrivacyMessage(sender:)), for: .touchUpInside)
            cell.switchButton.addTarget(self, action: #selector(switchClick(sender:)), for: .valueChanged)
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if indexPath.section != 0 { return }
        
        if let item = paymentMethodViewModel?.getPaymentMethod[indexPath.row] {
            if (item.paymentCode == "tabby_installments" && self.isTabbyAvailable == false){
                /// Make Alert
                ///
                return
            }
            paymentId = item.paymentCode
            continueTapped?(paymentId, isAgree)
        }
        self.tableview.reloadData()
    }
}
