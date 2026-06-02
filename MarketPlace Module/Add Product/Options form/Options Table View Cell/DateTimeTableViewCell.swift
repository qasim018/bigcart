//
//  DateTimeTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 11/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class DateTimeTableViewCell: UITableViewCell {
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var optionField: UITextField!
    var index : Int!
    var type : optionType! {
        didSet {
            let pickerView = UIDatePicker()
            if #available(iOS 13.4, *) {
                pickerView.preferredDatePickerStyle = .wheels
            }
            if type == .date    {
                pickerView.datePickerMode = .date
            }else if type == .datetime  {
                pickerView.datePickerMode = .dateAndTime
            }else if type == .time  {
                pickerView.datePickerMode = .time
            }
            pickerView.addTarget(self, action: #selector(handleDatePicker(_:)), for: .valueChanged)
            optionField.inputView = pickerView
        }
    }
    
    var optionsDataModel : OptionsDataModel? {
        didSet{
            optionField.text = optionsDataModel?.product_options[index].option_value
        }
    }
    
    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib : UINib  {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.shadowBorder()
        optionField.tintColor = Colors.ACCENT_COLOR
        optionField.rightViewMode = .always
        optionField.rightView = UIImageView(image: #imageLiteral(resourceName: "drop-down"))
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.shadowBorder()
    }
    
    @objc func handleDatePicker(_ sender: UIDatePicker){
        let dateFormatter = DateFormatter()
        if type == .date    {
            dateFormatter.dateFormat = "yyyy-MM-dd"
        }else if type == .datetime  {
            dateFormatter.dateFormat = "yyyy-MM-dd HH-mm"
        }else if type == .time  {
            dateFormatter.dateFormat = "HH-mm"
        }
        optionField.text = dateFormatter.string(from: sender.date)
        optionsDataModel?.product_options[index].option_value = optionField.text!
    }
}
