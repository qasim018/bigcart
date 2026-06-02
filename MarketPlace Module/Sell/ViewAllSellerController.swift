//
/**
YukCatering
@Category Webkul
@author Webkul <support@webkul.com>
FileName: ViewAllSellerController.swift
Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
@license   https://store.webkul.com/license.html
*/

import UIKit

class ViewAllSellerController: UIViewController ,UITableViewDelegate,UITableViewDataSource{
@IBOutlet var tableView: UITableView!
let defaults = UserDefaults.standard;
var viewAllSellerViewModel:ViewAllSellerViewModel!
var pageNumber:Int = 1
var loadPageRequestFlag:Bool = true;
var indexPathValue:IndexPath!
    
    
    
    

    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = "seller".localized
        tableView.register(UINib(nibName: "SellersTableViewCell", bundle: nil), forCellReuseIdentifier: "sellerCell")
        tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 50
        tableView.separatorColor = UIColor.clear
        callingHttppApi();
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
        
        if self.pageNumber == 1{
         self.view.isUserInteractionEnabled = false
         NetworkManager.sharedInstance.showLoader()
        }
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["page"] = "\(self.pageNumber)"
        requstParams["limit"] = "10";
        requstParams["width"] = SCREEN_WIDTH
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/getSellers", cuurentView: self){success,responseObject in
            if success == 1 {
                self.view.isUserInteractionEnabled = true
                NetworkManager.sharedInstance.dismissLoader()
                let dict = JSON(responseObject as! NSDictionary)
                
                if dict["fault"].intValue == 1
                {
                        //self.loginRequest()
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                }
                
                else{
                    if dict["error"].intValue == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:dict["message"].stringValue)
                    }else{
                        if self.pageNumber == 1{
                            self.viewAllSellerViewModel = ViewAllSellerViewModel(data:dict)
                            self.tableView.delegate = self
                            self.tableView.dataSource = self
                        }else{
                            self.viewAllSellerViewModel.setNewSellerData(data: dict)
                        }
                        self.loadPageRequestFlag = true
                        self.tableView.reloadData()
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
            }
        }
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if self.viewAllSellerViewModel.sellModel.count < 1 {
                let AC = UIAlertController(title: "message".localized, message: "Sellers not available".localized, preferredStyle: .alert)
                let okBtn = UIAlertAction(title: "ok".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                    self.navigationController?.popViewController(animated: true)
                })
                AC.addAction(okBtn)
                self.present(AC, animated: true, completion:nil)
            }
            return self.viewAllSellerViewModel.sellModel.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
            let cell:SellersTableViewCell = tableView.dequeueReusableCell(withIdentifier: "sellerCell") as! SellersTableViewCell
            cell.nameLbl.text = self.viewAllSellerViewModel.sellModel[indexPath.row].name
        cell.countryLbl.text = NetworkManager.sharedInstance.language(key: "from")+" : "+self.viewAllSellerViewModel.sellModel[indexPath.row].countryName
            cell.totalProductsLbl.text = NetworkManager.sharedInstance.language(key: "totalproduct") + self.viewAllSellerViewModel.sellModel[indexPath.row].totalProduct
            cell.sellerImgView.image = UIImage(named: "ic_placeholder")
            cell.sellerImgView.loadImageFrom(url:self.viewAllSellerViewModel.sellModel[indexPath.row].imageURl , dominantColor: "fffff")
        
            return cell
        
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "SellerProfileController") as? SellerProfileController
        vc?.sellerId = self.viewAllSellerViewModel.sellModel[indexPath.row].customerId
        vc?.sellerName = self.viewAllSellerViewModel.sellModel[indexPath.row].name
        self.navigationController?.pushViewController(vc!, animated: true)

    
    }
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentCellCount = self.tableView.numberOfRows(inSection: 0)
        for cell: UITableViewCell in self.tableView.visibleCells {
            if let indexPathValue = self.tableView.indexPath(for: cell){
            if indexPathValue.row == self.tableView.numberOfRows(inSection: 0) - 1 {
                if (self.viewAllSellerViewModel.totalCount > currentCellCount) && loadPageRequestFlag{
                    pageNumber += 1
                    loadPageRequestFlag = false
                    callingHttppApi()
                }
            }
            }
        }
    }
    
    
    
    
    

}
