//
/**
 DondoloMarket
 @Category Webkul
 @author Webkul <support@webkul.com>
 FileName: SellerProductCollectionFilterController.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license   https://store.webkul.com/license.html
 */

import UIKit

protocol SellerCollectionFilterDelegate {
    func selectedFilterID(id:String)
}

class SellerProductCollectionFilterController: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet var tableView: UITableView!
    @IBOutlet var cancelButton: UIButton!
    @IBOutlet var applyButton: UIButton!
    @IBOutlet var buttonView: UIView!
    
    //MARK:- Properties
    var delegate:SellerCollectionFilterDelegate!
    let defaults = UserDefaults.standard;
    var id:String = ""
    var path:String = ""
    var sellerCollectionFilterModel:SellerCollectionFilterModel!
    var filterCategory = [FilterCategory]()

    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.register(UINib(nibName: "CollectionFilterCell", bundle: nil), forCellReuseIdentifier: "CollectionFilterCell")
        tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 50
        tableView.separatorColor = UIColor.clear
        self.tableView.delegate  = self
        self.tableView.dataSource = self
        self.tableView.reloadData()
        cancelButton.setTitle("cancel".localised, for:.normal)
        applyButton.setTitle("apply".localised, for:.normal)

        applyButton.backgroundColor = Colors.ACCENT_COLOR
        cancelButton.backgroundColor = Colors.PRIMARY_COLOR
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.tableView.reloadData()
    }
    
    //MARK:- IBActions
    @IBAction func cancelClick(_ sender: UIButton) {
        let controllers = self.navigationController?.viewControllers
        for vc in controllers! {
            if vc is SellerProductCollectionController {
                self.navigationController?.popToViewController(vc, animated: true)
            }
        }
    }
    
    @IBAction func applyClick(_ sender: UIButton) {
        let controllers = self.navigationController?.viewControllers
        for vc in controllers! {
            if vc is SellerProductCollectionController {
                self.navigationController?.popToViewController(vc, animated: true)
            }
        }
        delegate.selectedFilterID(id: GlobalVariables.FilterCategory)
    }
    
    //MARK:- API Calls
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
                self.defaults.synchronize()
                self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest()
            }
        }
    }
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader(lotti: false )
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["path"] = self.path;
        requstParams["id"] = self.id;
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/getSellerSubCategory", cuurentView: self){success,responseObject in
            if success == 1 {
                let resultDict : JSON = JSON(responseObject!)
                if resultDict["fault"].intValue == 1{
//                    self.loginRequest()
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                }else{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    if resultDict["error"].intValue == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        self.sellerCollectionFilterModel = SellerCollectionFilterModel(data:resultDict)
                        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "SellerProductCollectionFilterController") as? SellerProductCollectionFilterController
                        vc?.id = self.id
                        vc?.filterCategory = self.sellerCollectionFilterModel.filterCategory
                        vc?.delegate = self.delegate
                        self.navigationController?.pushViewController(vc!, animated: true)
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
            }
        }
    }
    
    @objc func showChildern(sender: UIButton){
         self.path = self.filterCategory[(sender.tag)].path
         self.callingHttppApi()
     }
     
     @objc func selctCategory(sender: UIButton){
         if self.filterCategory[(sender.tag)].path == GlobalVariables.FilterCategory{
             GlobalVariables.FilterCategory = ""
         }else{
             GlobalVariables.FilterCategory  = self.filterCategory[(sender.tag)].path
         }
         self.tableView.reloadData()
     }
}

// MARK:- TableView Methods
extension SellerProductCollectionFilterController: UITableViewDelegate, UITableViewDataSource {
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return 1;
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return filterCategory.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell:CollectionFilterCell = tableView.dequeueReusableCell(withIdentifier: "CollectionFilterCell") as! CollectionFilterCell
        cell.name.text = self.filterCategory[indexPath.row].name
        if self.filterCategory[indexPath.row].children != 0{
            cell.childrenButton.isHidden = false
        }else{
            cell.childrenButton.isHidden = true
        }
        cell.childrenButton.tag = indexPath.row
        cell.currentCategoryButton.tag = indexPath.row
        cell.childrenButton.addTarget(self, action: #selector(showChildern(sender:)), for: .touchUpInside)
        cell.currentCategoryButton.addTarget(self, action: #selector(selctCategory(sender:)), for: .touchUpInside)
        
        if GlobalVariables.FilterCategory  == self.filterCategory[indexPath.row].path{
            cell.currentCategoryButton.setImage(UIImage(named: "checked"), for: .normal)
        }else{
            cell.currentCategoryButton.setImage(UIImage(named: "unchecked"), for: .normal)
        }
        
        
        
        return cell
    }
    
}
