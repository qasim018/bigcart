//
//  SellerDashBoardMapCell.swift
//  OpenCartMpV3
//
//  Created by kunal on 11/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SellerDashBoardMapCell: UITableViewCell ,UIPickerViewDelegate,UIPickerViewDataSource{
    
    @IBOutlet weak var topHeaderButton: UIButton!
    @IBOutlet weak var ordersDataLabel: UILabel!
    @IBOutlet weak var ordersChartView: FSLineChart!
    @IBOutlet weak var customerDataLabel: UILabel!
    @IBOutlet weak var customerChartView: FSLineChart!
    
    var dateList = [String]()
    var dateCallBack: ((Int) -> Void)?
    var action: (() -> Void)?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        ordersDataLabel.text = "Orders Data".localized
        customerDataLabel.text = "Customer Data".localized
        self.topHeaderButton.layer.addBasicShadow(cornerRadius: 12)
        self.topHeaderButton.imagePadding(spacing: 5)
    }
    
    @IBAction func topHeaderClick(_ sender: UIButton) {
       self.showStorePickerInActionSheet()
        
    }
    
    
    
    func presentPopUp () {
    
    }
    
    
    
    func showStorePickerInActionSheet() {
        let message = "\n\n\n\n\n\n"
        let alert = UIAlertController(title: NetworkManager.sharedInstance.language(key: "selectanalyticsdata"), message: message, preferredStyle: UIAlertController.Style.alert)
        alert.isModalInPopover = true
        
        //Create a frame (placeholder/wrapper) for the picker and then create the picker
        let pickerFrame = UIPickerView(frame: CGRect(x: 0, y: 20, width: 270, height: 140)) // CGRectMake(left, top, width, height) - left and top are like margins
        //let picker: UIPickerView = UIPickerView(frame: pickerFrame)
        //pickerFrame.backgroundColor = UIColor(red:0.29, green:0.45, blue:0.74, alpha:1.0)
        
        //set the pickers datasource and delegate
        pickerFrame.delegate = self
        
        //Add the picker to the alert controller
        alert.view.addSubview(pickerFrame)
        
        let cancelAction = UIAlertAction(title: "cancel".localized, style: .destructive, handler: nil)
        alert.addAction(cancelAction)
        
        let okAction = UIAlertAction(title: "ok".localized, style: .default, handler: {
            (alert: UIAlertAction!) -> Void in
            self.selectData(value: (pickerFrame.selectedRow(inComponent: 0)))
        })
        alert.addAction(okAction)
        viewContainingController()?.present(alert, animated: true, completion: nil)
    }
    
    
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return dateList.count;
    }
    
//    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
//        return dateList[row]
//    }
    
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        var pickerLabel: UILabel? = (view as? UILabel)
        if pickerLabel == nil {
            pickerLabel = UILabel()
            pickerLabel?.font = UIFont(name: "URWDINArabic-Regular" , size: 16 )
            pickerLabel?.textAlignment = .center
        }
        pickerLabel?.text = dateList[row]
        pickerLabel?.textColor = UIColor.black

        return pickerLabel!
    }
    
    
    
    func selectData(value: Int) {
        dateCallBack?(value)
    }
}
