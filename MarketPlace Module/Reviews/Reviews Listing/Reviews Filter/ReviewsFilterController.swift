//
//  ReviewsFilterController.swift
//  MobikulOpencartMp
//
//  Created by kunal on 20/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit
import Alamofire

class ReviewsFilterController: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet weak var customerName: UILabel!
    @IBOutlet weak var customerField: SearchTextField!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var statusField: UITextField!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var dateField: UITextField!
    @IBOutlet weak var filterButton: UIButton!
    @IBOutlet weak var clearButton: UIButton!
    
    //MARK:- Properties
    var filterCustomerName:String = ""
    var statusData = ["Enable","Disable"]
    var statusDataValue = ["1","0"]
    var rewardFilterData = RewardFilterData()
    var filterData:((_ data:RewardFilterData)->Void)?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        customerField.theme = traitCollection.userInterfaceStyle == .dark ? .darkTheme() : .lightTheme()
        customerField.tintColor = Colors.ACCENT_COLOR
        customerName.text = "customer".localized
        statusLabel.text = "status".localized
        dateLabel.text = "date".localized
        filterButton.applyCorner()
        clearButton.applyCorner()
        filterButton.setTitle("filter".localized, for: .normal)
        clearButton.setTitle("clear".localized, for: .normal)
        
        self.navigationItem.title = "filter".localized
        
        customerField.startVisible = true
        customerField.forceNoFiltering = true
        self.callingHttppApi()
        
        let datePickerView:UIDatePicker = UIDatePicker()
        datePickerView.datePickerMode = UIDatePicker.Mode.date
        if #available(iOS 13.4, *) {
            datePickerView.preferredDatePickerStyle = .wheels
        }
        dateField.inputView = datePickerView
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        if rewardFilterData.date.isEmpty {
            dateField.text = dateFormatter.string(from: datePickerView.date)
            self.rewardFilterData.date = dateFormatter.string(from: datePickerView.date)
        }
        datePickerView.addTarget(self, action: #selector(self.datePickerFromValueChanged), for: UIControl.Event.valueChanged)
        
        customerField.text = rewardFilterData.customerName
        statusField.text = rewardFilterData.statusName
        dateField.text = rewardFilterData.date
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        customerField.theme = traitCollection.userInterfaceStyle == .dark ? .darkTheme() : .lightTheme()
    }
    
    @IBAction func cancelClick(_ sender: UIBarButtonItem) {
        self.dismiss(animated: true, completion: nil)
    }
    
    
    @IBAction func customerFieldTyping(_ sender: SearchTextField) {
        filterCustomerName = sender.text ?? ""
        self.rewardFilterData.customerID = ""
        self.rewardFilterData.customerName = sender.text ?? ""
        self.callingHttppApi()
    }
    
    @IBAction func statusClick(_ sender: UIButton) {
        let alert = UIAlertController(title: NetworkManager.sharedInstance.language(key: "status"), message: nil, preferredStyle: .actionSheet)
        for i in 0..<statusData.count {
            let str : String = statusData[i]
            let action = UIAlertAction(title: str, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                self.statusField.text = self.statusData[i]
                self.rewardFilterData.status = self.statusDataValue[i]
                self.rewardFilterData.statusName = self.statusData[i]
                
            })
            alert.addAction(action)
        }
        
        let cancel = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
        })
        alert.addAction(cancel)
        // Support display in iPad
        alert.popoverPresentationController?.sourceView = self.view
        alert.popoverPresentationController?.sourceRect = CGRect(x:self.view.bounds.size.width / 2.0, y: self.view.bounds.size.height / 2.0, width : 1.0, height : 1.0)
        self.present(alert, animated: true, completion: nil)
        
    }
    
    
    @IBAction func filterClick(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
        self.filterData?(rewardFilterData)
    }
    
    
    @IBAction func clearClick(_ sender: UIButton) {
        self.rewardFilterData.customerName = ""
        self.rewardFilterData.customerID = ""
        self.rewardFilterData.statusName = ""
        self.rewardFilterData.status = ""
        self.rewardFilterData.date = ""
        self.customerField.text = ""
        self.statusField.text = ""
        self.dateField.text = ""
    }
    
    
    
    @objc func datePickerFromValueChanged(sender:UIDatePicker) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        dateField.text = dateFormatter.string(from: sender.date)
        self.rewardFilterData.date = dateFormatter.string(from: sender.date)
    }
    
}

extension ReviewsFilterController{
    
    func callingHttppApi(){
        customerField.showLoadingIndicator()
        let sessionId = defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["filter_customer"] = filterCustomerName;
        self.callingGETHttpRequest(params:requstParams, apiname:"account/customerpartner/review/autocomplete"){success,responseObject in
            if success == 1 {
                let dict = JSON(responseObject ?? [])
                self.autoCompleteAddress(dict)
                print(dict)
                
            }else if success == 2{
                self.customerField.stopLoadingIndicator()
                self.callingHttppApi();
            }
        }
        
    }
    
    func callingGETHttpRequest(params:Dictionary<String,Any>, apiname:String,taskCallback: @escaping (Int,
        AnyObject?) -> Void)  {
        
        let urlString  = BASE_DOMAIN + apiname
        print("url",urlString)
        print("params", params)
        Alamofire.request(urlString,method: .get,parameters:params).validate().responseJSON { response in
            switch response.result {
            case .success(let resultData):
                taskCallback(1,resultData as AnyObject)
                break
            case .failure( _):
                taskCallback(2,"" as AnyObject)
                break
            }
        }
        
    }
    
    func autoCompleteAddress(_ data:JSON) {
        var name = [String]()
        var id = [String]()
        for i in 0..<data.count {
            name.append(data[i]["name"].stringValue)
            id.append(data[i]["customer_id"].stringValue)
        }
        customerField.startVisible = true
        customerField.stopLoadingIndicator()
        customerField.filterStrings(name)
        customerField.itemSelectionHandler = { filteredResults, itemPosition in
            let item = filteredResults[itemPosition]
            self.customerField.text = item.title
            self.rewardFilterData.customerID = id[itemPosition]
            self.rewardFilterData.customerName = item.title
        }
        
    }
    
    struct RewardFilterData{
        var customerID:String = ""
        var customerName:String = ""
        var status:String = ""
        var date:String = ""
        var statusName:String = ""
    }
}
