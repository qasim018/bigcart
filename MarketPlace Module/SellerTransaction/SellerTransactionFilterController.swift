//
//  SellerTransactionFilterController.swift
//  MobikulOpencartMp
//
//  Created by kunal on 26/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit

class SellerTransactionFilterController: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet weak var idLabel: UILabel!
    @IBOutlet weak var idField: UITextField!
    @IBOutlet weak var detailsLabel: UILabel!
    @IBOutlet weak var detailsField: UITextField!
    @IBOutlet weak var transactionAmountLabel: UILabel!
    @IBOutlet weak var amountField: UITextField!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var dateField: UITextField!
    @IBOutlet weak var filterButton: UIButton!
    @IBOutlet weak var clearButton: UIButton!
    @IBOutlet weak var cancelButton: UIBarButtonItem!
    
    //MARK:- Properties
    var filterDataModel = TransactionFilterData()
    var filterData:((_ data: TransactionFilterData)->Void)?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        idLabel.text = "id".localised
        detailsLabel.text = "details".localised
        transactionAmountLabel.text = "transactionamount".localised
        dateLabel.text = "date".localised
        filterButton.applyCorner()
        clearButton.applyCorner()
        filterButton.setTitle("filter".localized, for: .normal)
        clearButton.setTitle("clear".localized, for: .normal)
        self.navigationItem.title = "filter".localized
        
        
        let datePickerView:UIDatePicker = UIDatePicker()
        datePickerView.datePickerMode = UIDatePicker.Mode.date
        if #available(iOS 13.4, *) {
            datePickerView.preferredDatePickerStyle = .wheels
        }
        dateField.inputView = datePickerView
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        if filterDataModel.date.isEmpty {
            dateField.text = dateFormatter.string(from: datePickerView.date)
            self.filterDataModel.date = dateFormatter.string(from: datePickerView.date)
        }
        datePickerView.addTarget(self, action: #selector(self.datePickerFromValueChanged), for: UIControl.Event.valueChanged)
        
        idField.text = filterDataModel.id
        detailsField.text = filterDataModel.details
        amountField.text = filterDataModel.amount
        dateField.text = filterDataModel.date
        cancelButton.title = "cancel".localised
        
        idField.tintColor = Colors.ACCENT_COLOR
        detailsField.tintColor = Colors.ACCENT_COLOR
        amountField.tintColor = Colors.ACCENT_COLOR
        dateField.tintColor = Colors.ACCENT_COLOR
        
    }
    
    @objc
    func datePickerFromValueChanged(sender:UIDatePicker) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateField.text = dateFormatter.string(from: sender.date)
        self.filterDataModel.date = dateFormatter.string(from: sender.date)
    }
    
    //MARK:- IBActions
    @IBAction func filterClick(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
        filterDataModel.id = idField.text ?? ""
        filterDataModel.details = detailsField.text ?? ""
        filterDataModel.amount =  amountField.text ?? ""
        filterDataModel.date = dateField.text ?? ""
        self.filterData?(filterDataModel)
    }
    
    
    @IBAction func clearClick(_ sender: UIButton) {
        self.idField.text = ""
        self.detailsField.text = ""
        self.amountField.text = ""
        self.dateField.text = ""
        filterDataModel.id = ""
        filterDataModel.details = ""
        filterDataModel.amount = ""
        filterDataModel.date = ""
    }
    
    
    @IBAction func cancelClick(_ sender: UIBarButtonItem) {
        self.dismiss(animated: true, completion: nil)
    }

    struct TransactionFilterData {
        var id:String = ""
        var details:String = ""
        var amount:String = ""
        var date:String = ""
    }

}
