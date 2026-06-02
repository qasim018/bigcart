//
//  DataFormViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 31/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class DataFormViewController: UIViewController {
    
    @IBOutlet weak var dataTblView: UITableView!
    @IBOutlet weak var saveBtn: UIButton!
    
    var productId : String = ""
    var apiname = ApiName.getDataForm
    let defaults = UserDefaults.standard
    var dataFormViewModelObj = DataFormViewModel()
    var indexCollection: AddProductViewModel.IndexCollection?
    var index: Int =  -1
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // Do any additional setup after loading the view.
        self.title = "data".localised
        
        dataTblView.rowHeight = UITableView.automaticDimension
        dataTblView.estimatedRowHeight = 200
        
        dataTblView.delegate = dataFormViewModelObj
        dataTblView.dataSource = dataFormViewModelObj
        
        dataFormViewModelObj.delegate = self
        dataFormViewModelObj.dataFromVC = self
        
        saveBtn.setTitle("saveandcontinue".localised, for: .normal)
        saveBtn.layer.addBasicShadow(cornerRadius: 10)
        
        dataTblView.register(FieldCell.nib, forCellReuseIdentifier: FieldCell.identifier)
        dataTblView.register(SelectionCell.nib, forCellReuseIdentifier: SelectionCell.identifier)
        dataTblView.register(RadioCell.nib, forCellReuseIdentifier: RadioCell.identifier)
        dataTblView.register(UploadImgCell.nib, forCellReuseIdentifier: UploadImgCell.identifier)
        dataTblView.register(DimensionCell.nib, forCellReuseIdentifier: DimensionCell.identifier)
        
        apiname = .getDataForm
        callingHttppApi()
    }
    
    //TODO:- getProductData
    func getProductData() -> [String: Any]   {
        
        let sessionId = self.defaults.object(forKey:"wk_token")
        var params = [String: Any]()
        params["wk_token"] = sessionId
        params["function"] = "data"
        params["model"] = dataFormViewModelObj.dataFormModel.model
        params["sku"] = dataFormViewModelObj.dataFormModel.sku
        params["upc"] = dataFormViewModelObj.dataFormModel.upc
        params["ean"] = dataFormViewModelObj.dataFormModel.ean
        params["jan"] = dataFormViewModelObj.dataFormModel.jan
        params["isbn"] = dataFormViewModelObj.dataFormModel.isbn
        params["mpn"] = dataFormViewModelObj.dataFormModel.mpn
        params["location"] = dataFormViewModelObj.dataFormModel.location
        params["prevPrice"] = "" //doubt
        params["price"] = dataFormViewModelObj.dataFormModel.price
        params["tax_class_id"] = dataFormViewModelObj.dataFormModel.tax_class_id
        params["quantity"] = dataFormViewModelObj.dataFormModel.quantity
        params["minimum"] = dataFormViewModelObj.dataFormModel.minimum
        params["subtract"] = dataFormViewModelObj.dataFormModel.subtract
        params["stock_status_id"] = dataFormViewModelObj.dataFormModel.stock_status_id
        params["shipping"] = dataFormViewModelObj.dataFormModel.shipping
        if dataFormViewModelObj.dataFormModel.thumb.contains("https:") {
            params["image"] = dataFormViewModelObj.dataFormModel.image
        }else {
            params["image"] = dataFormViewModelObj.dataFormModel.thumb
        }
        params["date_available"] = dataFormViewModelObj.dataFormModel.date_available
        params["width"] = dataFormViewModelObj.dataFormModel.width
        params["height"] = dataFormViewModelObj.dataFormModel.height
        params["length_class_id"] = dataFormViewModelObj.dataFormModel.length_class_id
        params["weight"] = dataFormViewModelObj.dataFormModel.weight
        params["weight_class_id"] = dataFormViewModelObj.dataFormModel.weight_class_id
        params["sort_order"] = dataFormViewModelObj.dataFormModel.sort_order
        params["status"] = dataFormViewModelObj.dataFormModel.status
        
        return params
    }
    
    //MARK:- @IBAction
    @IBAction func saveNContinueBtnClicked(_ sender: UIButton)  {
        self.apiname = ApiName.setDataForm
        if dataFormViewModelObj.dataFormModel.model.count < 3 {
            NetworkManager.sharedInstance.showWarningSnackBar(msg: "Model Can't be less then 3 character".localized)
            return
        }
        callingHttppApi()
    }
}

//MARK:- API Call
extension DataFormViewController {
    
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
        NetworkManager.sharedInstance.showLoader( )
        
        switch apiname {
        case .setDataForm :
            var requstParams = [String:Any]()
            requstParams = getProductData()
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
                            self.indexCollection?.addIndex = self.index
                            self.navigationController?.popViewController(animated: true)
                        }
                    }
                }else if success == 2{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        case .getDataForm:
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["width"] = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
            requstParams["function"] = "data"
            requstParams["product_id"] = productId
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/getProductData", cuurentView: self){success,responseObject in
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
                            
                            self.dataFormViewModelObj.getData(jsonData: resultDict, completion: { [weak self] (data: Bool) in
                                if data {
                                    self?.dataTblView.reloadData()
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
}

//MARK:- Custom Delegates
extension DataFormViewController:MoveController, HitAPI {
    func callAPI(apiName: ApiName) {
        if apiName == .setDataForm   {
            //            self.apiName = apiName
            //            callingHttppApi()
        }
    }
    
    func moveController(id: String, name: String, dict: [String : Any], jsonData: JSON, index: Int, controller: AllControllers) {
        
    }
}
