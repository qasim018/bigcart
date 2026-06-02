//
//  FieldCell.swift
//  Vitrinsho
//
//  Created by himanshu on 25/04/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit
import MaterialComponents

class FieldCell: UITableViewCell {
    
    //MARK:- Outlets
    
    @IBOutlet weak var value: MDCOutlinedTextField!
    
    //MARK:- Properties
    var dataFormModel : DataFormModel!
    var fromVC : String = ""
    var apiname: ApiName = .getAttributes
    var searchtext : String = ""
    var pickerView = UIPickerView()
    var searchResultsArr = [Any]()
    var defaults = UserDefaults.standard
    var productAttributesDataModel : ProductAttributesDataModel?    {
        didSet  {
            value.text = productAttributesDataModel?.name
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        if fromVC == "attribute" {
            //attribute tab
            value.delegate = self
        }
       
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    static var nib:UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    static var identifier: String {
        return String(describing: self)
    }
    
    @IBAction func textValueChanged(_ textField: UITextField)  {
        
        if fromVC == "attribute" {
            //attribute tab
            productAttributesDataModel?.name = textField.text!
        } else {
            //data tab
            switch textField.tag {
            case 0:
                dataFormModel.model = textField.text!
            case 1:
                dataFormModel.sku = textField.text!
            case 2:
                dataFormModel.upc = textField.text!
            case 3:
                dataFormModel.ean = textField.text!
            case 4:
                dataFormModel.jan = textField.text!
            case 5:
                dataFormModel.isbn = textField.text!
            case 6:
                dataFormModel.mpn = textField.text!
            case 7:
                dataFormModel.location = textField.text!
            case 8:
                dataFormModel.price = textField.text!
            case 10:
                dataFormModel.quantity = textField.text!
            case 11:
                dataFormModel.minimum = textField.text!
            case 19:
                dataFormModel.weight = textField.text!
            case 21:
                dataFormModel.sort_order = textField.text!
            default:
                print("")
            }
        }
    }
}

//MARK:- UITextFieldDelegate
extension FieldCell : UITextFieldDelegate {
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if fromVC == "attribute" {
            //attribute tab
            pickerView = UIPickerView()
            pickerView.tag = 1000
            self.value.inputView = pickerView
            pickerView.delegate = self
            apiname = .getAttributes
            callingHttppApi()
        }
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        
        if fromVC == "attribute" {
            //attribute tab
            if let text = textField.text,
                let textRange = Range(range, in: text) {
                let updatedText = text.replacingCharacters(in: textRange, with: string)
                searchtext = updatedText
            }
            apiname = .getAttributes
            callingHttppApi()
        }
        return true
    }
}

//MARK:- UIPickerView
extension FieldCell : UIPickerViewDelegate, UIPickerViewDataSource    {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if(pickerView.tag == 1000){
            return searchResultsArr.count
        }
        return 0
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 1000{
            return (searchResultsArr[row] as! [String : String])["name"]
        }
        return ""
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
        if(pickerView.tag == 1000){
            productAttributesDataModel?.attribute_id = (searchResultsArr[row] as! [String : String])["attribute_id"]!
            productAttributesDataModel?.name = (searchResultsArr[row] as! [String : String])["name"]!
            value.text = productAttributesDataModel?.name
        }
    }
}

//MARK:- Call API for attributes
extension FieldCell {
    func callingHttppApi() {
        var requstParams = [String:Any]()
        
        requstParams["wk_token"] = UserDefaults.standard.object(forKey: "wk_token")!
        requstParams["filter_name"] = searchtext
        if apiname == .getAttributes {
            requstParams["function"] = "attribute"
        }
        NetworkManager.sharedInstance.callingHttpRequest(params: requstParams,
                                                         apiname: "marketplace/autocomplete",
                                                         cuurentView: UIViewController())
        { success, responseObject in
            if success == 1 {
                let dict = responseObject as! NSDictionary
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool
                    if fault == true{
                        self.loginRequest()
                    }
                }else{
                    let resultDict : JSON = JSON(responseObject!)
                    if resultDict["error"].intValue == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        let data = JSON(responseObject as! NSDictionary)
                        if let array = data["result"].arrayObject {
                            self.searchResultsArr = array.map({
                                $0
                            })
                        }
                        self.pickerView.reloadAllComponents()
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
    }
    
    func loginRequest(){
          var loginRequest = [String:String]();
          loginRequest["apiKey"] = API_USER_NAME;
          loginRequest["apiPassword"] = API_KEY.md5;
          if self.defaults.object(forKey: "language") != nil{
              loginRequest["language"] = self.defaults.object(forKey: "language") as? String;
          }
          if self.defaults.object(forKey: "currency") != nil{
              loginRequest["currency"] = self.defaults.object(forKey: "currency") as? String;
          }
          if self.defaults.object(forKey: "customer_id") != nil{
              loginRequest["customer_id"] = self.defaults.object(forKey: "customer_id") as? String;
          }
          NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: UIViewController()){val,responseObject in
              if val == 1{
                  let dict = responseObject as! NSDictionary
                  self.defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                  self.defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                  self.defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                  self.defaults.synchronize();
                  self.callingHttppApi()
              }else if val == 2{
                  NetworkManager.sharedInstance.dismissLoader()
                  self.loginRequest()
              }
          }
      }
}
