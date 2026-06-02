//
//  ChooseTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 09/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

protocol RefreshTableView {
    func refreshTableView()
}

class ChooseTableViewCell: UITableViewCell {
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var optionValueLbl : UILabel!
    @IBOutlet weak var optionValSelection : UITextField!
    
    @IBOutlet weak var qtyLbl : UILabel!
    @IBOutlet weak var qtyVal : UITextField!
    
    @IBOutlet weak var subtractStockLbl : UILabel!
    @IBOutlet weak var subtractStockVal : UITextField!
    
    @IBOutlet weak var priceLbl : UILabel!
    @IBOutlet weak var priceSign : UITextField!
    @IBOutlet weak var priceVal : UITextField!
    
    @IBOutlet weak var pointsLbl : UILabel!
    @IBOutlet weak var pointsSign : UITextField!
    @IBOutlet weak var pointsVal : UITextField!
    
    @IBOutlet weak var weightLbl : UILabel!
    @IBOutlet weak var weightSign : UITextField!
    @IBOutlet weak var weightVal : UITextField!
    
    @IBOutlet weak var removeBtn : UIButton!
    
    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib : UINib  {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    var optionsDataModel : OptionsDataModel?    {
        didSet{
            optionValSelection.text = optionsDataModel?.getOptionName(option_id: optionsDataModel?.product_options[index].option_id ?? "0", option_value_id: optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].option_value_id ?? "0")
            qtyVal.text = optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].quantity
            
            if optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].subtract == true   {
                subtractStockVal.text = "Yes"
            }else{
                subtractStockVal.text = "No"
            }
            
            priceSign.text = optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].price_prefix
            priceVal.text = optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].price
            pointsSign.text = optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].points_prefix
            pointsVal.text = optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].points
            weightSign.text = optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].weight_prefix
            weightVal.text = optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].weight
        }
    }
    var index : Int!
    var subtractArr : [String] = ["Yes", "No"]
    var signArr : [String] = ["+", "-"]
    var delegate : RefreshTableView?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        mainView.shadowBorder()
        
        optionValueLbl.text = "optionvalue".localised
        qtyLbl.text = "quantity".localised
        subtractStockLbl.text = "subtractstock".localised
        priceLbl.text = "priceadd".localised
        pointsLbl.text = "points".localised
        weightLbl.text = "weight".localised
        removeBtn.setTitle("removeadd".localised, for: .normal)
        
        optionValSelection.tintColor = Colors.ACCENT_COLOR
        qtyVal.tintColor = Colors.ACCENT_COLOR
        subtractStockVal.tintColor = Colors.ACCENT_COLOR
        priceSign.tintColor = Colors.ACCENT_COLOR
        priceVal.tintColor = Colors.ACCENT_COLOR
        pointsSign.tintColor = Colors.ACCENT_COLOR
        pointsVal.tintColor = Colors.ACCENT_COLOR
        weightSign.tintColor = Colors.ACCENT_COLOR
        weightVal.tintColor = Colors.ACCENT_COLOR
        
        optionValSelection.layer.borderWidth = 0.4
        optionValSelection.layer.borderColor = UIColor.lightGray.cgColor
        qtyVal.layer.borderWidth = 0.4
        qtyVal.layer.borderColor = UIColor.lightGray.cgColor
        subtractStockVal.layer.borderWidth = 0.4
        subtractStockVal.layer.borderColor = UIColor.lightGray.cgColor
        priceSign.layer.borderWidth = 0.4
        priceSign.layer.borderColor = UIColor.lightGray.cgColor
        priceVal.layer.borderWidth = 0.4
        priceVal.layer.borderColor = UIColor.lightGray.cgColor
        pointsSign.layer.borderWidth = 0.4
        pointsSign.layer.borderColor = UIColor.lightGray.cgColor
        pointsVal.layer.borderWidth = 0.4
        pointsVal.layer.borderColor = UIColor.lightGray.cgColor
        weightSign.layer.borderWidth = 0.4
        weightSign.layer.borderColor = UIColor.lightGray.cgColor
        weightVal.layer.borderWidth = 0.4
        weightVal.layer.borderColor = UIColor.lightGray.cgColor
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.shadowBorder()
        optionValSelection.layer.borderColor = UIColor.lightGray.cgColor
        qtyVal.layer.borderColor = UIColor.lightGray.cgColor
        subtractStockVal.layer.borderColor = UIColor.lightGray.cgColor
        priceSign.layer.borderColor = UIColor.lightGray.cgColor
        priceVal.layer.borderColor = UIColor.lightGray.cgColor
        pointsSign.layer.borderColor = UIColor.lightGray.cgColor
        pointsVal.layer.borderColor = UIColor.lightGray.cgColor
        weightSign.layer.borderColor = UIColor.lightGray.cgColor
        weightVal.layer.borderColor = UIColor.lightGray.cgColor
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    //MARK:- @IBAction    
    @IBAction func qtyTxtFieldVal(_ sender: UITextField){
        optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].quantity = sender.text!
    }
    
    @IBAction func priceTxtFieldVal(_ sender: UITextField){
        optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].price = sender.text!
    }
    
    @IBAction func pointsTxtFieldVal(_ sender: UITextField){
        optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].points = sender.text!
    }
    
    @IBAction func weightTxtFieldVal(_ sender: UITextField){
        optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].weight = sender.text!
    }
    
    @IBAction func removeBtnClicked(_ sender: UIButton) {
        optionsDataModel?.product_options[index].product_option_value.remove(at: sender.tag)
        delegate?.refreshTableView()
    }
}

//MARK:- UITextField Delegate
extension ChooseTableViewCell: UITextFieldDelegate  {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        if textField == optionValSelection  {
            let pickerView = UIPickerView()
            pickerView.tag = 1000
            textField.inputView = pickerView
            pickerView.delegate = self
            
            if textField.text == ""{
                optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].option_value_id = optionsDataModel?.getOptionValues(option_id: optionsDataModel?.product_options[index].option_id ?? "0")[0].option_value_id ?? "0"
                optionValSelection.text = optionsDataModel?.getOptionValues(option_id: optionsDataModel?.product_options[index].option_id ?? "0")[0].name
            }
            
        }else if textField == subtractStockVal{
            let pickerView = UIPickerView()
            pickerView.tag = 3000
            textField.inputView = pickerView
            pickerView.delegate = self
            if textField.text == ""{
                if subtractArr.count > 0{
                    subtractStockVal.text = subtractArr[0]
                    optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].subtract = true
                }
            }
            
        }else if textField == priceSign  {
            
            let pickerView = UIPickerView()
            pickerView.tag = 4000
            textField.inputView = pickerView
            pickerView.delegate = self
            if textField.text == ""{
                if signArr.count > 0{
                    priceSign.text = signArr[0]
                    optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].price_prefix = "+"
                }
            }
            
        }else if textField == pointsSign  {
            
            let pickerView = UIPickerView()
            pickerView.tag = 6000
            textField.inputView = pickerView
            pickerView.delegate = self
            if textField.text == ""{
                if signArr.count > 0{
                    pointsSign.text = signArr[0]
                    optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].points_prefix = "+"
                }
            }
            
        }else if textField == weightSign  {
            
            let pickerView = UIPickerView()
            pickerView.tag = 8000
            textField.inputView = pickerView
            pickerView.delegate = self
            if textField.text == ""{
                if signArr.count > 0{
                    weightSign.text = signArr[0]
                    optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].weight_prefix = "+"
                }
            }
        }
    }
}

//MARK:- UIPickerView
extension ChooseTableViewCell : UIPickerViewDelegate, UIPickerViewDataSource  {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if(pickerView.tag == 1000){
            return optionsDataModel?.getOptionValues(option_id: optionsDataModel?.product_options[index].option_id ?? "0").count ?? 0
        }else if(pickerView.tag == 3000 || pickerView.tag == 4000 || pickerView.tag == 6000 || pickerView.tag == 8000){
            return 2
        }else{
            return 0
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 1000{
            return optionsDataModel?.getOptionValues(option_id: optionsDataModel?.product_options[index].option_id ?? "0")[row].name
        }else if pickerView.tag == 3000{
            return subtractArr[row]
        }else if pickerView.tag == 4000 || pickerView.tag == 6000 || pickerView.tag == 8000{
            return signArr[row]
        }else{
            return ""
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
        if pickerView.tag == 1000{
            optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].option_value_id = optionsDataModel?.getOptionValues(option_id: optionsDataModel?.product_options[index].option_id ?? "0")[row].option_value_id ?? "0"
            optionValSelection.text = optionsDataModel?.getOptionValues(option_id: optionsDataModel?.product_options[index].option_id ?? "0")[row].name
        }else if pickerView.tag == 3000{
            subtractStockVal.text = subtractArr[row]
            if row == 0 {
                optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].subtract = true
            }else{
                optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].subtract = false
            }
            
        }else if pickerView.tag == 4000{
            priceSign.text = signArr[row]
            if row == 0 {
                optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].price_prefix = "+"
            }else{
                optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].price_prefix = "-"
            }
        }else if pickerView.tag == 6000{
            pointsSign.text = signArr[row]
            if row == 0 {
                optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].points_prefix = "+"
            }else{
                optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].points_prefix = "-"
            }
        }else if pickerView.tag == 8000{
            weightSign.text = signArr[row]
            if row == 0 {
                optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].weight_prefix = "+"
            }else{
                optionsDataModel?.product_options[index].product_option_value[optionValSelection.tag].weight_prefix = "-"
            }
        }else{
        }
    }
}
