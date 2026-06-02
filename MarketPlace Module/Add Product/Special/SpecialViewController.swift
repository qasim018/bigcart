//
//  SpecialViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 15/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class SpecialViewController: UIViewController {
    
    @IBOutlet weak var specialTblView: UITableView!
    @IBOutlet weak var saveBtn: UIButton!
    @IBOutlet weak var addBtn: UIBarButtonItem!
    
    var productId : String = ""
    var apiname : ApiName = .getSpecialForm
    var defaults = UserDefaults.standard
    var specialViewModel = SpecialViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.title = "special".localised
        
        if #available(iOS 13.0, *) {
        } else {
            addBtn.image = UIImage(named: "ic_addproduct")
        }
        
        saveBtn.setTitle("saveandcontinue".localised, for: .normal)
        saveBtn.applyCorner()
        
        specialTblView.register(DiscountListTableViewCell.nib, forCellReuseIdentifier: DiscountListTableViewCell.identifier)
        
        specialTblView.rowHeight = UITableView.automaticDimension
        specialTblView.estimatedRowHeight = 200
        
        specialTblView.delegate = specialViewModel
        specialTblView.dataSource = specialViewModel
        specialViewModel.delegate = self
        
        apiname = .getSpecialForm
        callingHttppApi()
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.specialTblView.reloadData()
    }
    
    //TODO:- getProductSpecialData
    func getProductSpecialData() -> String {
        var product_special = [AnyObject]()
        
        for values in specialViewModel.specialDataModel.product_special    {
            var data = [String: String]()
            data["customer_group_id"] = values.customer_group_id
            data["date_end"] = values.date_end
            data["date_start"] = values.date_start
            data["price"] = values.price
            data["priority"] = values.priority
            
            product_special.append(data as AnyObject)
        }
        
        do {
            let jsonSortData =  try JSONSerialization.data(withJSONObject: product_special, options: .prettyPrinted)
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
        let productSpecialData = ProductSpecialData()
        specialViewModel.specialDataModel.product_special.append(productSpecialData)
        
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SpecialAddEditViewController") as! SpecialAddEditViewController
        vc.specialDataModel = specialViewModel.specialDataModel
        vc.index = specialViewModel.specialDataModel.product_special.count - 1
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func saveBtnClicked(_ sender: UIButton)   {
        apiname = .setSpecialForm
        callingHttppApi()
    }
}

//MARK:- API Call
extension SpecialViewController {
    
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
        NetworkManager.sharedInstance.showLoader()
        
        switch apiname {
        case .setSpecialForm :
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "special"
            requstParams["product_special"] = getProductSpecialData()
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
        case .getSpecialForm:
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "special"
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
                            
                            self.specialViewModel.getValue(jsondata: resultDict, completion: { [weak self] (data: Bool) in
                                if data {
                                    self?.specialTblView.reloadData()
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
extension SpecialViewController: MoveController {
    
    func moveController(id: String, name: String, dict: [String : Any], jsonData: JSON, index: Int, controller: AllControllers) {
        
        if controller == .specialAddEditViewController {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "SpecialAddEditViewController") as! SpecialAddEditViewController
            vc.specialDataModel = specialViewModel.specialDataModel
            vc.index = index
            vc.isEdit = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

