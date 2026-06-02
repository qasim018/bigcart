//
//  GeneralFormViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 30/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class GeneralFormViewController: UIViewController {

    @IBOutlet weak var menuCollectionView: UICollectionView!
    @IBOutlet weak var generalDataTblView : UITableView!
    
    fileprivate var generalViewModelObj = GeneralViewModel()
    var indexCollection: AddProductViewModel.IndexCollection?
    var productId : String = ""
    let defaults = UserDefaults.standard
    var isEdit : Bool = false
    var apiName = ApiName.getGeneral
    var index = -1
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.title = "general".localised
        
        menuCollectionView.register(GeneralCollectionViewCell.nib, forCellWithReuseIdentifier: GeneralCollectionViewCell.identifier)
        
        generalDataTblView.register(GeneralFieldTableCell.nib, forCellReuseIdentifier: GeneralFieldTableCell.identifier)
        generalDataTblView.register(ButtonTableViewCell.nib, forCellReuseIdentifier: ButtonTableViewCell.identifier)
        
        menuCollectionView.delegate = generalViewModelObj
        menuCollectionView.dataSource = generalViewModelObj
        
        generalDataTblView.delegate = generalViewModelObj
        generalDataTblView.dataSource = generalViewModelObj
        
        generalViewModelObj.generalDelegate = self
        generalViewModelObj.saveDataDelegate = self
        
        generalDataTblView.rowHeight = UITableView.automaticDimension
        generalDataTblView.estimatedRowHeight = 200
        
        generalViewModelObj.generalVC = self
        generalViewModelObj.isEdit = isEdit
        
        apiName = ApiName.getGeneral
        callingHttppApi()
        
        // Do any additional setup after loading the view.
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    //TODO:- getProductGeneralData
    func getProductGeneralData() -> String   {
        var product_description = [Any]()
        for i in 0..<generalViewModelObj.generalDataModel.product_description.count {
            var indexData = [String: String]()
            
            indexData["name"] = generalViewModelObj.generalDataModel.product_description[i].name
            indexData["description"] = generalViewModelObj.generalDataModel.product_description[i].description
            indexData["meta_title"] = generalViewModelObj.generalDataModel.product_description[i].meta_title
            indexData["meta_description"] = generalViewModelObj.generalDataModel.product_description[i].meta_description
            indexData["meta_keyword"] = generalViewModelObj.generalDataModel.product_description[i].meta_keyword
            indexData["tag"] = generalViewModelObj.generalDataModel.product_description[i].tag
            indexData["language_id"] = generalViewModelObj.generalDataModel.product_description[i].language_id
            
//            product_description["\(i+1)"] = indexData
            
            product_description.append(indexData)
        }
        
        do {
            let jsonSortData =  try JSONSerialization.data(withJSONObject: product_description, options: .prettyPrinted)
            let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
            return jsonSortString
        }
        catch {
            print(error.localizedDescription)
        }
        
        return ""
    }
}

//MARK:- API Call
extension GeneralFormViewController {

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
        NetworkManager.sharedInstance.showLoader(lotti: false )
        
        switch apiName {
        case .setGeneral :
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "general"
            requstParams["product_description"] = getProductGeneralData()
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
        case .getGeneral:
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "general"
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
                            
                            self.generalViewModelObj.getData(jsonData: resultDict, completion: { [weak self] (data: Bool) in
                                if data {
                                    self?.menuCollectionView.reloadData()
                                    self?.generalDataTblView.reloadData()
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
extension GeneralFormViewController: RefreshCall, MoveController, HitAPI {
    
    private func focusMissingCell(tableIndex: Int, collectionIndex: Int) {
        if let cell = self.menuCollectionView.cellForItem(at: IndexPath(row: collectionIndex, section: 0)) as? GeneralCollectionViewCell {
            cell.becomeFirstResponder()
            
            generalViewModelObj.generalDataModel.menuIndexSelection = collectionIndex
            generalViewModelObj.name = generalViewModelObj.generalDataModel.languageData[collectionIndex].name
            generalViewModelObj.generalVC.menuCollectionView.reloadData()
            generalViewModelObj.generalVC.generalDataTblView.reloadData()
            
        }
        self.generalDataTblView.reloadData()
        if let cell = generalDataTblView.cellForRow(at: IndexPath(row: tableIndex, section: 0)) as? GeneralFieldTableCell {
            cell.value.becomeFirstResponder()
        }
    }
    
    func callAPI(apiName: ApiName) {
        if apiName == .setGeneral   {
            for i in 0..<generalViewModelObj.generalDataModel.product_description.count {
                if generalViewModelObj.generalDataModel.product_description[i].name.count <= 3 || generalViewModelObj.generalDataModel.product_description[i].name.count > 255 {
                    NetworkManager.sharedInstance.showErrorSnackBar(msg: generalViewModelObj.generalDataModel.languageData[i].name+" "+"productNameError".localised)
                    focusMissingCell(tableIndex: 0, collectionIndex: i)
                    return
                }
                else if generalViewModelObj.generalDataModel.product_description[i].meta_title.count <= 3 || generalViewModelObj.generalDataModel.product_description[i].meta_title.count > 255 {
                    NetworkManager.sharedInstance.showErrorSnackBar(msg:  generalViewModelObj.generalDataModel.languageData[i].name+" "+"productMetaTitleError".localised)
                    focusMissingCell(tableIndex: 2, collectionIndex: i)
                    return
                }
            }
            
            
            self.apiName = apiName
            callingHttppApi()
        }
    }
    
    func refreshTblView() {
        self.generalDataTblView.reloadData()
    }
    
    func moveController(id: String, name: String, dict: [String : Any], jsonData: JSON, index: Int, controller: AllControllers) {
        
    }
}
