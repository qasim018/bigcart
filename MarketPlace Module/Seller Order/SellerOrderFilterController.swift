//
//  SellerOrderFilterController.swift
//  OpenCartMpV3
//
//  Created by kunal on 09/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit
import MaterialComponents

class SellerOrderFilterController: UIViewController {
    
    @IBOutlet weak var orderIdTextField: MDCOutlinedTextField!
    @IBOutlet weak var dateAddedTextField: MDCOutlinedTextField!
    @IBOutlet weak var orderStatusTextField: MDCOutlinedTextField!
    @IBOutlet weak var customertextField: MDCOutlinedTextField!
    @IBOutlet weak var submitButton: UIButton!
    
    var sellerOrdersViewModel:SellerOrdersViewModel!
    var delegate: SellerOrderFilterHandlerDelegate!
    var filterOrder_id = ""
    var filterOrder_date = ""
    var filter_Status = ""
    var filter_customer = ""
   
    lazy var dateFormatter: DateFormatter = {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter
    }()
    lazy var datePickerView:UIDatePicker = {
        let datePickerView = UIDatePicker()
        datePickerView.datePickerMode = UIDatePicker.Mode.date
        if #available(iOS 13.4, *) {
            datePickerView.preferredDatePickerStyle = .wheels
        }
        return datePickerView
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.isNavigationBarHidden = false
        title = "filter".localized
        
        orderIdTextField.label.text = "orderid".localized
        dateAddedTextField.label.text = "dateadded".localized
        orderStatusTextField.label.text  = "orderstatus".localized
        customertextField.label.text = "customer".localized
      
        submitButton.setTitle("submit".localized, for: .normal)
        submitButton.layer.addBasicShadow(cornerRadius: 10)
        
        orderIdTextField.text = filterOrder_id
        dateAddedTextField.text = filterOrder_date
        orderStatusTextField.text = filter_Status
        customertextField.text = filter_customer
        
        dateAddedTextField.inputView = datePickerView
        dateAddedTextField.tintColor = UIColor.clear
        datePickerView.addTarget(self, action: #selector(SellerOrderFilterController.datePickerFromValueChanged), for: UIControl.Event.valueChanged)
       
        dateAddedTextField.delegate = self
        orderStatusTextField.delegate = self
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
    
    //MARK:- @IBActions
    @IBAction func dateClick(_ sender: UIFloatLabelTextField) {
        if sender.text == ""{
            sender.text = dateFormatter.string(from: datePickerView.date)
        }
    }
    
    @IBAction func orderStatusClick(_ sender: UIFloatLabelTextField) {
        let selectPicker = UIPickerView()
        orderStatusTextField.inputView = selectPicker
        selectPicker.delegate = self
    }
    
    @IBAction func clearClick(_ sender: UIButton) {
        dateAddedTextField.text = ""
    }
    
    @IBAction func submitClick(_ sender: UIButton) {
        delegate.filterData(filterOrder: orderIdTextField.text!, filterDate: dateAddedTextField.text!, filterName: customertextField.text!, filterStatus: orderStatusTextField.text!)
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc
    func datePickerFromValueChanged(sender:UIDatePicker) {
        dateAddedTextField.text = dateFormatter.string(from: sender.date)
    }
    
}

//MARK:- TextField Methods
extension SellerOrderFilterController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return false
    }
}

//MARK:- PickerView Methods
extension SellerOrderFilterController: UIPickerViewDelegate, UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return sellerOrdersViewModel.sellerOrderStatus.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return sellerOrdersViewModel.sellerOrderStatus[row].name
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
        orderStatusTextField.text = sellerOrdersViewModel.sellerOrderStatus[row].name
    }
}
