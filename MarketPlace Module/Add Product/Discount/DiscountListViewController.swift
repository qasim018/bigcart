//
//  DiscountListViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 04/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class DiscountListViewController: UIViewController {
    
    @IBOutlet weak var discountTblView: UITableView!
    @IBOutlet weak var saveBtn: UIButton!
    @IBOutlet weak var addBtn: UIBarButtonItem!
    
    var productId : String = ""
    var apiname : ApiName = .getDiscountForm
    var defaults = UserDefaults.standard
    var discountListViewModel = DisocuntListViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "discount".localised
        
        if #available(iOS 13.0, *) {
        } else {
            addBtn.image = UIImage(named: "ic_addproduct")
        }
        
        saveBtn.setTitle("saveandcontinue".localised, for: .normal)
        saveBtn.applyCorner()
        
        discountTblView.register(DiscountListTableViewCell.nib, forCellReuseIdentifier: DiscountListTableViewCell.identifier)
        
        discountTblView.rowHeight = UITableView.automaticDimension
        discountTblView.estimatedRowHeight = 200
        
        discountTblView.delegate = discountListViewModel
        discountTblView.dataSource = discountListViewModel
        discountListViewModel.delegate = self
        
        apiname = .getDiscountForm
        callingHttppApi()
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.discountTblView.reloadData()
    }
    
    //MARK:- getProductDiscountData
    func getProductDiscountData() -> String {
        var product_discount = [AnyObject]()
        
        for i in 0..<discountListViewModel.discountDataModel.product_discounts.count    {
            var data = [String: String]()
            data["customer_group_id"] = discountListViewModel.discountDataModel.product_discounts[i].customer_group_id
            data["date_end"] = discountListViewModel.discountDataModel.product_discounts[i].date_end
            data["date_start"] = discountListViewModel.discountDataModel.product_discounts[i].date_start
            data["price"] = discountListViewModel.discountDataModel.product_discounts[i].price
            data["priority"] = discountListViewModel.discountDataModel.product_discounts[i].priority
            data["quantity"] = discountListViewModel.discountDataModel.product_discounts[i].quantity
            product_discount.append(data as AnyObject)
        }
        
        do {
            let jsonSortData =  try JSONSerialization.data(withJSONObject: product_discount, options: .prettyPrinted)
            let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
            return jsonSortString
        }
        catch {
            print(error.localizedDescription)
        }
        
        return ""
    }
    
    //MARK:- IBActions
    @IBAction func addAttribute(_ sender: AnyObject) {
        let productDiscountsData = ProductDiscountsData()
        discountListViewModel.discountDataModel.product_discounts.append(productDiscountsData)
        
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "DiscountAddEditViewController") as! DiscountAddEditViewController
        vc.discountDataModel = discountListViewModel.discountDataModel
        vc.index = discountListViewModel.discountDataModel.product_discounts.count - 1
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func saveBtnClicked(_ sender: UIButton)   {
        apiname = .setDiscountForm
        callingHttppApi()
    }
}

//MARK:- API Call
extension DiscountListViewController {
    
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
        case .setDiscountForm :
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "discount"
            requstParams["product_discount"] = getProductDiscountData()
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
        case .getDiscountForm:
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "discount"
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
                            
                            self.discountListViewModel.getValue(jsondata: resultDict, completion: { [weak self] (data: Bool) in
                                if data {
                                    self?.discountTblView.reloadData()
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
extension DiscountListViewController: MoveController {
    
    func moveController(id: String, name: String, dict: [String : Any], jsonData: JSON, index: Int, controller: AllControllers) {
        
        if controller == .discountAddEditViewController {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "DiscountAddEditViewController") as! DiscountAddEditViewController
            vc.discountDataModel = discountListViewModel.discountDataModel
            vc.index = index
            vc.isEdit = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}
