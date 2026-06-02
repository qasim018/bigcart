//
//  AttributesFormViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 03/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class AttributesFormViewController: UIViewController {
    
    @IBOutlet weak var attributeTblView: UITableView!
    @IBOutlet weak var saveBtn: UIButton!
    @IBOutlet weak var addBtn: UIBarButtonItem!
    
    var productId : String = ""
    var apiname = ApiName.getDataForm
    let defaults = UserDefaults.standard
    var attributeListViewModel = AttributeListViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "attributes".localised
        
        if #available(iOS 13.0, *) {
        } else {
            addBtn.image = UIImage(named: "ic_addproduct")
        }
        
        saveBtn.setTitle("saveandcontinue".localized, for: .normal)
        saveBtn.applyCorner()
        
        attributeTblView.rowHeight = UITableView.automaticDimension
        attributeTblView.estimatedRowHeight = 200
        
        attributeTblView.delegate = attributeListViewModel
        attributeTblView.dataSource = attributeListViewModel
        
        attributeListViewModel.delegate = self
        
        attributeTblView.register(AttributeListTableViewCell.nib, forCellReuseIdentifier: AttributeListTableViewCell.identifier)
        
        apiname = .getAttributeForm
        callingHttppApi()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.attributeTblView.reloadData()
    }
    
    //TODO:- getProductAttributeData
    func getProductAttributeData() -> String  {
        
        var product_attribute = [Any]()
        
        for i in 0..<attributeListViewModel.attributeListData.product_attributes.count   {
            
            var indexData = [String: Any]()
            indexData["name"] = attributeListViewModel.attributeListData.product_attributes[i].name
            indexData["attribute_id"] = attributeListViewModel.attributeListData.product_attributes[i].attribute_id
            
            var product_attribute_description = [Any]()
            for j in attributeListViewModel.attributeListData.product_attributes[i].product_attribute_description {
                var indexDescriptionData = [String: Any]()
                indexDescriptionData["text"] = j.text
                indexDescriptionData["language_id"] = j.language_id
                
                product_attribute_description.append(indexDescriptionData)
            }
            
            indexData["product_attribute_description"] = product_attribute_description
            
            product_attribute.append(indexData)
        }
        
        do {
            let jsonSortData =  try JSONSerialization.data(withJSONObject: product_attribute, options: .prettyPrinted)
            let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
            return jsonSortString
        }
        catch {
            print(error.localizedDescription)
        }
        
        return ""
    }
    
    //MARK:- Actions
    @IBAction func addAttribute(_ sender: AnyObject) {
        
        //new blank object has been created
        let productAttributesDataModel = ProductAttributesDataModel()
        for i in 0..<attributeListViewModel.attributeListData.languages.count   {
            let product_attribute_description = ProductAttributeDescription()
            productAttributesDataModel.product_attribute_description.append(product_attribute_description)
            productAttributesDataModel.product_attribute_description[i].language_id = attributeListViewModel.attributeListData.languages[i].language_id
        }
        attributeListViewModel.attributeListData.product_attributes.append(productAttributesDataModel)
        
        
        
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddEditAttributeViewController") as! AddEditAttributeViewController
        vc.attributeDataModel = attributeListViewModel.attributeListData
        vc.index = attributeListViewModel.attributeListData.product_attributes.count - 1
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func saveNContinueBtnClicked(_ sender: UIButton)  {
        self.apiname = ApiName.setAttributeForm
        callingHttppApi()
    }
}



//MARK:- API Call
extension AttributesFormViewController {
    
    func callingHttppApi() {
        self.view.endEditing(true)
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader( )
        
        switch apiname {
        case .setAttributeForm :
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "attribute"
            requstParams["product_attribute"] = getProductAttributeData()
            if productId != ""  {
                requstParams["product_id"] = productId
            }
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams,
                                                             apiname:"marketplace/setProductData",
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
                    } else {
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
        case .getAttributeForm:
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "attribute"
            requstParams["product_id"] = productId
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams,
                                                             apiname:"marketplace/getProductData",
                                                             cuurentView: self)
            { success, responseObject in
                if success == 1 {
                    self.view.isUserInteractionEnabled = true
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil {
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
                            self.attributeListViewModel.getData(jsonData: resultDict, completion: { [weak self] (data: Bool) in
                                if data {
                                    self?.attributeTblView.reloadData()
                                }
                            })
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
    
    func loginRequest() {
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
}

//MARK:- Custom Delegates
extension AttributesFormViewController: MoveController, HitAPI {
    func callAPI(apiName: ApiName) {
        if apiName == .setAttributeForm   {
        }
    }
    
    func moveController(id: String, name: String, dict: [String : Any], jsonData: JSON, index: Int, controller: AllControllers) {
        if controller == .addEditAttributeViewController    {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddEditAttributeViewController") as! AddEditAttributeViewController
            vc.attributeDataModel = attributeListViewModel.attributeListData
            vc.index = index
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}
