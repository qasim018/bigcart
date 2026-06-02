//
//  SpecialAddEditViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 15/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class SpecialAddEditViewController: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet var superViewSpecial: UIView!
    @IBOutlet weak var customerGroupTitle: UILabel!
    @IBOutlet weak var customerGroupVal: UITextField!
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
    var specialDataModel : SpecialDataModel!
    var index : Int = 0
    var isEdit : Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "special".localised
        
        setNavigationLayoutItems()
        setLayoutForView()
        
        if isEdit   {
            customerGroupVal.text = specialDataModel.getCustomerGroupNameFromId(customerGroupId: specialDataModel.product_special[index].customer_group_id)
            priorityVal.text = specialDataModel.product_special[index].priority
            priceVal.text = specialDataModel.product_special[index].price
            startDateVal.text = specialDataModel.product_special[index].date_start
            endDateVal.text = specialDataModel.product_special[index].date_end
        }
        
        
        customerGroupVal.tintColor = Colors.ACCENT_COLOR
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
    
    //MARK:- setLayoutForView
    func setLayoutForView() {
        superViewSpecial.layer.borderWidth = 1.0
        superViewSpecial.layer.borderColor = UIColor.lightGray.cgColor
        superViewSpecial.layer.cornerRadius = 5.0
        
        customerGroupTitle.text = "customergroup".localised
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
    
    private func setPickerView(tag: Int, textField : UITextField)    {
        let thePicker = UIPickerView()
        thePicker.tag = tag
        textField.inputView = thePicker
        if self.specialDataModel.customer_groups.count > 0 {
            setCustomerGroupData(index: 0)
            thePicker.delegate = self
        }
    }
    
    private func setDatePickerView(tag: Int, textField : UITextField)    {
        let datePickerView = UIDatePicker()
        datePickerView.datePickerMode = .date
        if #available(iOS 13.4, *) {
            datePickerView.preferredDatePickerStyle = .wheels
        }
        datePickerView.tag = tag
        textField.inputView = datePickerView
        datePickerView.addTarget(self, action: #selector(handleDatePicker(_:)), for: .valueChanged)
    }
    
    //TODO:- TextField Change Editing
    @objc func handleDatePicker(_ sender: UIDatePicker) {
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        if sender.tag == 105    {
            specialDataModel.product_special[index].date_start = dateFormatter.string(from: sender.date)
            startDateVal.text = dateFormatter.string(from: sender.date)
        }else if sender.tag == 106    {
            specialDataModel.product_special[index].date_end = dateFormatter.string(from: sender.date)
            endDateVal.text = dateFormatter.string(from: sender.date)
        }
    }
    
    //MARK:- IBActions
    @IBAction func removeBtnClicked(_ sender: UIButton) {
        let AC = UIAlertController(title: "delete".localised, message: "areyousureyouwanttodeletethediscount".localised, preferredStyle: .alert)
        let okBtn = UIAlertAction(title: "ok".localised, style: .default, handler: {(_ action: UIAlertAction) -> Void in
            self.specialDataModel.product_special.remove(at: self.index)
            self.navigationController?.popViewController(animated: true)
        })
        let cancelBtn = UIAlertAction(title: "cancel".localised, style: .cancel, handler: nil)
        AC.addAction(cancelBtn)
        AC.addAction(okBtn)
        self.present(AC, animated: true, completion: nil)
    }
    
    @IBAction func saveBtnClicked(_ sender: UIButton)   {
        if (customerGroupVal.text!).isEmpty  {
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "customergroupempty".localised)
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
    
    private func setCustomerGroupData(index: Int){
        specialDataModel.product_special[self.index].customer_group_id = self.specialDataModel.customer_groups[index].customer_group_id
        specialDataModel.product_special[self.index].customer_group_name = self.specialDataModel.customer_groups[index].name
        self.customerGroupVal.text = self.specialDataModel.customer_groups[index].name
    }
}

//MARK:- Textfield Delegate
extension SpecialAddEditViewController : UITextFieldDelegate   {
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
        
        if textField == priorityVal    {
            specialDataModel.product_special[index].priority = textField.text!
        }else if textField == priceVal    {
            specialDataModel.product_special[index].price = textField.text!
        }
    }
}

//MARK:- Picker View
extension SpecialAddEditViewController :  UIPickerViewDelegate, UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView.tag == 101    {
            //customer group
            return self.specialDataModel.customer_groups.count
        }else{
            return 0
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 101    {
            //customer group
            return self.specialDataModel.customer_groups[row].name
        }else{
            return ""
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
        if pickerView.tag == 101    {
            //customer group
            setCustomerGroupData(index: row)
        }
    }
}

