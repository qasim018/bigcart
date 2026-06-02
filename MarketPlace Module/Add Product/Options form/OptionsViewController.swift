//
//  OptionsViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 09/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class OptionsViewController: UIViewController {
    
    @IBOutlet weak var optionTblView: UITableView!
    @IBOutlet weak var saveNContinueBtn: UIButton!
    @IBOutlet weak var addBtn: UIBarButtonItem!
  
    var productId : String = ""
    var apiname : ApiName = .getOptionsForm
    var defaults = UserDefaults.standard
    var optionsDataModel : OptionsDataModel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "option".localised
        
        if #available(iOS 13.0, *) {
        } else {
            addBtn.image = UIImage(named: "ic_addproduct")
        }
        
        saveNContinueBtn.setTitle("saveandcontinue".localised, for: .normal)
        saveNContinueBtn.applyCorner()
        
        optionTblView.rowHeight = UITableView.automaticDimension
        optionTblView.estimatedRowHeight = 200
        
        optionTblView.register(OptionListTableViewCell.nib, forCellReuseIdentifier: OptionListTableViewCell.identifier)
        
        apiname = .getOptionsForm
        callingHttppApi()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.optionTblView.reloadData()
    }
    
    func getProductOptionsData() -> String  {
        
        var product_option = [Any]()
        for val in optionsDataModel.product_options {
            var productOptionData = [String:Any]()
            productOptionData["product_option_id"] = val.product_option_id
            productOptionData["name"] = val.name
            productOptionData["option_id"] = val.option_id
            productOptionData["type"] = val.type
            productOptionData["required"] = val.required
            
            if val.type == "date" ||
                val.type == "datetime" ||
                val.type == "time" ||
                val.type == "text" ||
                val.type == "textarea" ||
                val.type == "file" {
                productOptionData["option_value"] = val.option_value
            } else {
                var product_option_value_arr = [Any]()
                for productOptionValue in val.product_option_value  {
                    var product_option_value = [String: Any]()
                    product_option_value["option_value_id"] = productOptionValue.option_value_id
                    product_option_value["product_option_value_id"] = productOptionValue.product_option_value_id
                    product_option_value["quantity"] = productOptionValue.quantity
                    product_option_value["subtract"] = productOptionValue.subtract
                    product_option_value["price_prefix"] = productOptionValue.price_prefix
                    product_option_value["price"] = productOptionValue.price
                    product_option_value["points_prefix"] = productOptionValue.points_prefix
                    product_option_value["points"] = productOptionValue.points
                    product_option_value["weight_prefix"] = productOptionValue.weight_prefix
                    product_option_value["weight"] = productOptionValue.weight
                    product_option_value_arr.append(product_option_value)
                }
                productOptionData["product_option_value"] = product_option_value_arr
            }
            product_option.append(productOptionData)
        }
        do {
            let jsonSortData =  try JSONSerialization.data(withJSONObject: product_option, options: .prettyPrinted)
            let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
            return jsonSortString
        }
        catch {
            print(error.localizedDescription)
        }
        
        return ""
    }
    
    //MARK:- @IBAction
    @IBAction func addOption(_ sender: UIButton){
        
//        let optionValuesData = OptionValuesData()
//        optionsDataModel.option_values.append(optionValuesData)
//
//        let productOptionsData = ProductOptionsData()
//        optionsDataModel.product_options.append(productOptionsData)
        
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SearchOptionsViewController") as! SearchOptionsViewController
        vc.optionsDataModel = optionsDataModel
        vc.delegate = self
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func saveBtnClicked(_ sender: UIButton){
        apiname = .setOptionsForm
        callingHttppApi()
    }
    
    @IBAction func removeBtnClicked(_ sender: UIButton){
        optionsDataModel?.product_options.remove(at: sender.tag)
        self.optionTblView.reloadData()
    }
    
}

//MARK:- API Call
extension OptionsViewController {
    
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
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self){val,responseObject in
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
    
    func callingHttppApi(){
        self.view.endEditing(true)
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader(lotti: false)
        
        switch apiname {
        case .setOptionsForm :
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "options"
            requstParams["product_option"] = getProductOptionsData()
            requstParams["product_id"] = productId
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/setProductData", cuurentView: self){success,responseObject in
                if success == 1 {
                    self.view.isUserInteractionEnabled = true
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool
                        
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    }else{
                        let resultDict : JSON = JSON(responseObject!)
                        if resultDict["error"].number == 1{
                            NetworkManager.sharedInstance.dismissLoader()
                            NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                        }else{
                            NetworkManager.sharedInstance.dismissLoader()
                            self.navigationController?.popViewController(animated: true)
                        }
                    }
                }else if success == 2{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        case .getOptionsForm:
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "options"
            requstParams["product_id"] = productId
            
            NetworkManager.sharedInstance.callingHttpRequest(params: requstParams,
                                                             apiname: "marketplace/getProductData",
                                                             cuurentView: self)
            { success, responseObject in
                if success == 1 {
                    self.view.isUserInteractionEnabled = true
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    }else{
                        let resultDict : JSON = JSON(responseObject!)
                        if resultDict["error"].number == 1{
                            NetworkManager.sharedInstance.dismissLoader()
                            NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                        }else{
                            NetworkManager.sharedInstance.dismissLoader()
                            self.optionsDataModel = OptionsDataModel(data:resultDict)
                            self.optionTblView.reloadData()
                        }
                    }
                }else if success == 2{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        default:
            print("")
        }
    }
}

extension OptionsViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if optionsDataModel != nil{
            return optionsDataModel.product_options.count
        }else{
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: OptionListTableViewCell.identifier, for: indexPath) as! OptionListTableViewCell
        
        cell.name.text = optionsDataModel.product_options[indexPath.row].name
        cell.removeBtn.tag = indexPath.row
        cell.removeBtn.addTarget(self, action: #selector(removeBtnClicked(_:)), for: .touchUpInside)
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        var type : optionType!
        switch optionsDataModel.product_options[indexPath.row].type {
        case "select":
            type = .select
        case "checkbox":
            type = .checkbox
        case "radio":
            type = .radio
        case "date":
            type = .date
        case "datetime":
            type = .datetime
        case "time":
            type = .time
        case "text":
            type = .text
        case "textarea":
            type = .textarea
        case "file":
            type = .file
        default:
            print("wrong type")
        }
        
        if type != nil  {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddOptionsDataViewController") as! AddOptionsDataViewController
            vc.type = type
            vc.index = indexPath.row
            vc.optionsDataModel = optionsDataModel
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

extension OptionsViewController : AddOptionData {
    func add(type : optionType) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddOptionsDataViewController") as! AddOptionsDataViewController
        vc.type = type
        vc.index = optionsDataModel.product_options.count - 1
        vc.optionsDataModel = optionsDataModel
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
