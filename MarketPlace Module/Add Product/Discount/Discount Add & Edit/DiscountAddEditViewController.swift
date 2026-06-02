//
//  DiscountAddEditViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 04/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class DiscountAddEditViewController: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet var superViewDiscount: UIView!
    @IBOutlet weak var customerGroupTitle: UILabel!
    @IBOutlet weak var customerGroupVal: UITextField!
    @IBOutlet weak var qtyTitle: UILabel!
    @IBOutlet weak var qtyVal: UITextField!
    @IBOutlet weak var priorityTitle: UILabel!
    @IBOutlet weak var priorityVal: UITextField!
    @IBOutlet weak var priceTitle: UILabel!
    @IBOutlet weak var priceVal: UITextField!
    @IBOutlet weak var startDateTitle: UILabel!
    @IBOutlet weak var startDateVal: UITextField!
    @IBOutlet weak var endDateTitle: UILabel!
    @IBOutlet weak var endDateVal: UITextField!
    @IBOutlet weak var removeBtn: UIButton!
    
    //MARK:- Properties
    var discountDataModel : DiscountDataModel!
    var index : Int = 0
    var isEdit : Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "discount".localised
        
        setNavigationLayoutItems()
        setLayoutForView()
        
        if isEdit   {
            customerGroupVal.text = discountDataModel.getCustomerGroupNameFromId(customerGroupId: discountDataModel.product_discounts[index].customer_group_id)
            qtyVal.text = discountDataModel.product_discounts[index].quantity
            priorityVal.text = discountDataModel.product_discounts[index].priority
            priceVal.text = discountDataModel.product_discounts[index].price
            startDateVal.text = discountDataModel.product_discounts[index].date_start
            endDateVal.text = discountDataModel.product_discounts[index].date_end
        }
        
        customerGroupVal.tintColor = Colors.ACCENT_COLOR
        qtyVal.tintColor = Colors.ACCENT_COLOR
        priorityVal.tintColor = Colors.ACCENT_COLOR
        priceVal.tintColor = Colors.ACCENT_COLOR
        startDateVal.tintColor = Colors.ACCENT_COLOR
        endDateVal.tintColor = Colors.ACCENT_COLOR
        
    }
    
    
    //MARK:- setNavigationLayoutItems
    func setNavigationLayoutItems() {
        let save = UIButton.init(type: .custom)
        save.setImage(#imageLiteral(resourceName: "ic_check"), for: UIControl.State.normal)
        save.addTarget(self, action:#selector(saveBtnClicked(_:)), for:.touchUpInside)
        save.frame = CGRect.init(x: 0, y: 0, width: 30, height: 30) //CGRectMake(0, 0, 30, 30)
        let barButton = UIBarButtonItem.init(customView: save)
        
        self.navigationItem.rightBarButtonItems = [barButton]
    }
    
    //TODO:- setLayoutForView
    func setLayoutForView() {
        superViewDiscount.layer.borderWidth = 1.0
        superViewDiscount.layer.borderColor = UIColor.lightGray.cgColor
        superViewDiscount.layer.cornerRadius = 5.0
        
        customerGroupTitle.text = "customergroup".localised
        qtyTitle.text = "quantity".localised
        priorityTitle.text = "priority".localised
        priceTitle.text = "price".localised
        startDateTitle.text = "startdate".localised
        endDateTitle.text = "enddate".localised
        removeBtn.setTitle("remove".localised, for: .normal)
        removeBtn.applyCorner()
        removeBtn.setTitleColor(.systemRed, for: .normal)
        
        customerGroupVal.rightViewMode = .always
        customerGroupVal.rightView = UIImageView(image: #imageLiteral(resourceName: "drop-down"))
        startDateVal.rightViewMode = .always
        startDateVal.rightView = UIImageView(image: #imageLiteral(resourceName: "ic_calendar"))
        endDateVal.rightViewMode = .always
        endDateVal.rightView = UIImageView(image: #imageLiteral(resourceName: "ic_calendar"))
    }
    
    func setPickerView(tag: Int, textField : UITextField)    {
        
        if textField.text == "" {
            //customer group
            discountDataModel.product_discounts[index].customer_group_id = self.discountDataModel.customer_groups[0].customer_group_id
            discountDataModel.product_discounts[index].customer_group_name = self.discountDataModel.customer_groups[0].name
            self.customerGroupVal.text = self.discountDataModel.customer_groups[0].name
        }
        
        let thePicker = UIPickerView()
        thePicker.tag = tag
        textField.inputView = thePicker
        thePicker.delegate = self
    }
    
    func setDatePickerView(tag: Int, textField : UITextField)    {
        let datePickerView = UIDatePicker()
        datePickerView.datePickerMode = .date
        if #available(iOS 13.4, *) {
            datePickerView.preferredDatePickerStyle = .wheels
        }
        datePickerView.tag = tag
        textField.inputView = datePickerView
        datePickerView.addTarget(self, action: #selector(handleDatePicker(_:)), for: .valueChanged)
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        if textField == startDateVal && textField.text == ""{
             textField.text = dateFormatter.string(from: datePickerView.date)
             discountDataModel.product_discounts[index].date_start = textField.text!
        }else if textField == endDateVal  && textField.text == ""{
             textField.text = dateFormatter.string(from: datePickerView.date)
             discountDataModel.product_discounts[index].date_end = textField.text!
        }
        
    }
    
    //TODO:- TextField Change Editing
    @objc func handleDatePicker(_ sender: UIDatePicker) {
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        if sender.tag == 105    {
            discountDataModel.product_discounts[index].date_start = dateFormatter.string(from: sender.date)
            startDateVal.text = dateFormatter.string(from: sender.date)
        }else if sender.tag == 106    {
            discountDataModel.product_discounts[index].date_end = dateFormatter.string(from: sender.date)
            endDateVal.text = dateFormatter.string(from: sender.date)
        }
    }
    
    //MARK:- Save
    @IBAction func saveBtnClicked(_ sender: UIButton)   {
        
        if (customerGroupVal.text!).isEmpty  {
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "customergroupempty".localised)
            return
        }
        
        if (qtyVal.text!).isEmpty  {
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "qtyempty".localised)
            return
        }
        
        if (priorityVal.text!).isEmpty  {
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "priorityempty".localised)
            return
        }
        
        if (priceVal.text!).isEmpty  {
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "priceempty".localised)
            return
        }
        
        if (startDateVal.text!).isEmpty  {
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "sdateempty".localised)
            return
        }
        
        if (endDateVal.text!).isEmpty  {
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "edateempty".localised)
            return
        }
        
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func removeBtnClicked(_ sender: UIButton) {
        
        let AC = UIAlertController(title: "delete".localised, message: "areyousureyouwanttodeletethediscount".localised, preferredStyle: .alert)
        let okBtn = UIAlertAction(title: "ok".localised, style: .default, handler: {(_ action: UIAlertAction) -> Void in
            self.discountDataModel.product_discounts.remove(at: self.index)
            self.navigationController?.popViewController(animated: true)
        })
        let cancelBtn = UIAlertAction(title: "cancel".localised, style: .cancel, handler: nil)
        AC.addAction(cancelBtn)
        AC.addAction(okBtn)
        self.present(AC, animated: true, completion: nil)
    }
}

//MARK:- Textfield Delegate
extension DiscountAddEditViewController : UITextFieldDelegate   {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == customerGroupVal    {
            setPickerView(tag: 101, textField: customerGroupVal)
        }else if textField == startDateVal    {
            setDatePickerView(tag: 105, textField: startDateVal)
        }else if textField == endDateVal    {
            setDatePickerView(tag: 106, textField: endDateVal)
        }
        
        return true
    }
    
    @IBAction func textDidChange(_ textField: UITextField)  {
        
        if textField == qtyVal    {
            discountDataModel.product_discounts[index].quantity = textField.text!
        }else if textField == priorityVal    {
            discountDataModel.product_discounts[index].priority = textField.text!
        }else if textField == priceVal    {
            discountDataModel.product_discounts[index].price = textField.text!
        }
    }
}

//MARK:- Picker View
extension DiscountAddEditViewController :  UIPickerViewDelegate, UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView.tag == 101    {
            //customer group
            return self.discountDataModel.customer_groups.count
        }else{
            return 0
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 101    {
            //customer group
            return self.discountDataModel.customer_groups[row].name
        }else{
            return ""
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
        if pickerView.tag == 101    {
            //customer group
            discountDataModel.product_discounts[index].customer_group_id = self.discountDataModel.customer_groups[row].customer_group_id
            discountDataModel.product_discounts[index].customer_group_name = self.discountDataModel.customer_groups[row].name
            self.customerGroupVal.text = self.discountDataModel.customer_groups[row].name
        }
    }
}
