//
//  EditingUpperCell.swift
//  MobikulOpencartMp
//
//  Created by kunal on 25/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit
import Alamofire


class EditingUpperCell: UITableViewCell,UITextViewDelegate{

    @IBOutlet weak var customerName: UILabel!
    @IBOutlet weak var customerNameField: SearchTextField!
    @IBOutlet weak var descriotionLabel: UILabel!
    @IBOutlet weak var descriptionField: UITextView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var statusValue: UILabel!
    @IBOutlet weak var statusSwitch: UISwitch!
    @IBOutlet weak var mainView: UIView!
    
    var filterCustomerName:String = ""
    var model:ReviewEditingViewModel?{
        didSet{
            customerNameField.text = model?.customer_name
            descriptionField.text = model?.text
            statusSwitch.isOn = model?.status ?? false
            statusValue.text = (model?.status ?? false) == true ? "enabled".localized : "disabled".localized
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        customerName.halfTextColorChange(fullText: "customer".localized + " *",
                                         changeText: "*",
                                         changeColor: .systemRed)
        descriotionLabel.halfTextColorChange(fullText: "text".localized + " *",
                                         changeText: "*",
                                         changeColor: .systemRed)
        statusLabel.text = "status".localized
        customerNameField.tintColor = Colors.ACCENT_COLOR
        customerNameField.startVisible = true
        customerNameField.forceNoFiltering = true
        descriptionField.delegate = self
        mainView.shadowBorderWithCorner()
        customerNameField.theme = traitCollection.userInterfaceStyle == .dark ? .darkTheme() : .lightTheme()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.shadowBorderWithCorner()
        customerNameField.theme = traitCollection.userInterfaceStyle == .dark ? .darkTheme() : .lightTheme()
    }
    
    @IBAction func statusClick(_ sender: UISwitch) {
        model?.status = sender.isOn
        statusValue.text = (model?.status ?? false) == true ? "enabled".localized : "disabled".localized
    }
    
    @IBAction func customerFieldClick(_ sender: SearchTextField) {
        self.filterCustomerName = sender.text ?? ""
        self.callingHttppApi()
    }
}

extension EditingUpperCell{
    
    func callingHttppApi(){
        customerNameField.showLoadingIndicator()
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
                self.customerNameField.stopLoadingIndicator()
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
        customerNameField.startVisible = true
        customerNameField.stopLoadingIndicator()
        customerNameField.filterStrings(name)
        customerNameField.itemSelectionHandler = { filteredResults, itemPosition in
            let item = filteredResults[itemPosition]
            self.customerNameField.text = item.title
            self.model?.customer_id  = id[itemPosition]
            self.model?.customer_name = item.title
        }
        
    }
}

//MARK:- Description Data
extension EditingUpperCell{
    
    func textViewDidChange(_ textView: UITextView){
        model?.text = textView.text
    }
}
