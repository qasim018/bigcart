//
//  SellerOrderCommentCell.swift
//  OpenCartMpV3
//
//  Created by kunal on 10/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit
import MaterialComponents

class SellerOrderCommentCell: UITableViewCell {
    
    //MARK:- Outlets
    @IBOutlet weak var topHeading: UILabel!
    @IBOutlet weak var orderStatusTextField: UIFloatLabelTextField!
    @IBOutlet weak var notifyCustomerLabel: UILabel!
    @IBOutlet weak var notifyAdminLabel: UILabel!
    @IBOutlet weak var commentTextField: MDCOutlinedTextField!
    @IBOutlet weak var addHistoryButton: UIButton!
    
    //MARK:- Properties
    var commentCallBack: ((Bool, Bool, String) -> Void)?
    var sellerOrderDetailsViewModel:SellerOrderDetailsViewModel!
    var notifyCustomerstatus = false
    var notifyAdminStatus = false
    var currentStatusSequence:Int = 0
    var orderStatusId:String = ""
    var canChangeOrderStatus: Bool = false
    var filterdSequence = [SellerOrderStatusSequence]()
    var highestOrder: Int = -1 {
        didSet {
            filterdSequence = sellerOrderDetailsViewModel.sellerOrderStatusSequence.filter({ $0.order_status_id > self.highestOrder
            })
            if let firstEle = filterdSequence.first {
                
     //           if firstEle.order_status_id < sellerOrderDetailsViewModel.sellerOrderStatusSequence[currentStatusSequence].order_status_id {
                
//                    orderStatusTextField.text = sellerOrderDetailsViewModel.sellerOrderStatusSequence[currentStatusSequence].name
//                    callBack!(sellerOrderDetailsViewModel.sellerOrderStatusSequence[currentStatusSequence].order_status_id)
//                } else {
//                    orderStatusTextField.text = firstEle.name
//                    callBack!(firstEle.order_status_id)
//                }
            }else {
                orderStatusTextField.text = sellerOrderDetailsViewModel.sellerOrderStatusSequence[currentStatusSequence].name
            }
        }
    }
    var callBack: ((Int) -> Void)?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        topHeading.text = "topmessage".localized
        orderStatusTextField.placeholder = "orderstatus".localized
        notifyCustomerLabel.text = "notifycustomer".localized
        notifyAdminLabel.text = "notifyadmin".localized
        commentTextField.label.text = "comment".localized
        commentTextField.preferredContainerHeight = 110
        addHistoryButton.setTitle("addhistory".localized, for: .normal)
        addHistoryButton.layer.addBasicShadow(cornerRadius: 10)
        orderStatusTextField.delegate = self
        
        applyColor(txtFields: [
            orderStatusTextField
          
        ])
    }
    
    fileprivate func applyColor(txtFields: [UITextField]) {
        if txtFields.isEmpty { return }
        for txtField in txtFields {
            txtField.applyAlingment()
            txtField.tintColor = Colors.ACCENT_COLOR
            if let floatTxtField = txtField as? UIFloatLabelTextField {
                floatTxtField.floatLabelActiveColor = Colors.ACCENT_COLOR
                
            }
        }
    }
    
    //MARK:- IBAction
    @IBAction func notifyCustomerClick(_ sender: UISwitch) {
        notifyCustomerstatus = sender.isOn
    }
    
    @IBAction func notifyAdminClick(_ sender: UISwitch) {
        notifyAdminStatus = sender.isOn
    }
    
    @IBAction func OrderStstusClick(_ sender: UIFloatLabelTextField) {
        if canChangeOrderStatus {
            let selectPicker = UIPickerView()
            orderStatusTextField.inputView = selectPicker
            if filterdSequence.count > 0 {
                selectPicker.delegate = self
            }
        }
    }
    
    @IBAction func addHistoryClick(_ sender: UIButton) {
        commentCallBack?(notifyAdminStatus, notifyCustomerstatus, commentTextField.text!)
    }
    
}

//MARK:- UIPickerView Methods
extension SellerOrderCommentCell: UIPickerViewDelegate ,UIPickerViewDataSource {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return filterdSequence.count
        
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return filterdSequence[row].name
        
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
        if row<currentStatusSequence && highestOrder<currentStatusSequence {
            let AC = UIAlertController(
                title: "warning".localized,
                message: "notsetstatus".localized,
                preferredStyle: .alert)
            let okBtn = UIAlertAction(
                title: "ok".localized,
                style: .default,
                handler: nil)
            AC.addAction(okBtn)
            self.viewContainingController()?.present(AC, animated: true, completion: nil)
            self.addHistoryButton.backgroundColor = UIColor.gray
            self.addHistoryButton.isEnabled = false
        }else{
            self.addHistoryButton.backgroundColor = Colors.ACCENT_COLOR
            self.addHistoryButton.isEnabled = true
            orderStatusTextField.text = filterdSequence[row].name
            callBack!(filterdSequence[row].order_status_id)
        }
    }
}

//MARK:- UITextField Methods
extension SellerOrderCommentCell: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return false
    }
}
