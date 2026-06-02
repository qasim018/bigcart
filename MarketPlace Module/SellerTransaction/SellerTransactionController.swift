//
//  SellerTransactionController.swift
//  MobikulOpencartMp
//
//  Created by kunal on 26/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit

class SellerTransactionController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    var pageNumber:Int = 1
    var loadPageRequestFlag:Bool = true;
    var indexPathValue:IndexPath!
    var sellerTransactionViewModel:SellerTransactionViewModel?
    var sortValue:String = ""
    var sortOrder:String = ""
    var filterDataModel = SellerTransactionFilterController.TransactionFilterData()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = "transaction".localised
        tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 50
        tableView.separatorColor = UIColor.clear
        tableView.register(UINib(nibName: "TransactionCell", bundle: nil), forCellReuseIdentifier: "TransactionCell")
        self.callingHttppApi()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    @IBAction func sortClick(_ sender: UIBarButtonItem) {
        let alert = UIAlertController(title: NetworkManager.sharedInstance.language(key: "chooseyoursortselection"), message: nil, preferredStyle: .actionSheet)
        for  data in self.sellerTransactionViewModel?.transactionSortData ?? []{
            var image:UIImage!
            if data.value == sortValue && data.order == sortOrder {
                image = UIImage(named: "ic_check")
            }else{
                image = UIImage(named: "")
            }
            let str : String = data.text
            let action = UIAlertAction(title: str, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                self.sortValue = data.value
                self.sortOrder = data.order
                self.pageNumber = 1
                self.callingHttppApi()
            })
            action.setValue(image, forKey: "image")
            alert.addAction(action)
        }
        
        let cancel = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
        })
        alert.addAction(cancel)
        
        // Support display in iPad
        alert.popoverPresentationController?.sourceView = self.view
        alert.popoverPresentationController?.sourceRect = CGRect(x:self.view.bounds.size.width / 2.0, y: self.view.bounds.size.height / 2.0, width : 1.0, height : 1.0)
        self.present(alert, animated: true, completion: nil)
        
        
    }
    
    
    
    @IBAction func filterClick(_ sender: UIBarButtonItem) {
        let storyboardRef = UIStoryboard(name: "Transaction", bundle: nil)
        let vc = storyboardRef.instantiateViewController(withIdentifier: "SellerTransactionFilterController") as! SellerTransactionFilterController
        vc.filterData = { [weak self] filterData in
            self?.filterDataModel = filterData
            self?.pageNumber = 1
            self?.callingHttppApi()
        }
        vc.filterDataModel = self.filterDataModel
        let navController = UINavigationController(rootViewController: vc)
        self.present(navController, animated: true)
    }
    
    
}


//MARK:- API Calls
extension SellerTransactionController {
    func loginRequest(){
        var loginRequest = [String:String]();
        loginRequest["apiKey"] = API_USER_NAME;
        loginRequest["apiPassword"] = API_KEY.md5;
        if defaults.object(forKey: "language") != nil{
            loginRequest["language"] =  defaults.object(forKey: "language") as? String;
        }
        if defaults.object(forKey: "currency") != nil{
            loginRequest["currency"] = defaults.object(forKey: "currency") as? String;
        }
        if defaults.object(forKey: "customer_id") != nil{
            loginRequest["customer_id"] = defaults.object(forKey: "customer_id") as? String;
        }
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self){val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                defaults.synchronize();
                self.callingHttppApi()
            }else if val == 2{
                self.loginRequest();
                
            }
        }
    }
    
    
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        let sessionId = defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["page"] = "\(self.pageNumber)"
        requstParams["limit"] = "10";
        requstParams["order"] = self.sortOrder
        requstParams["sort"] = self.sortValue
        
        requstParams["filter_id"] = filterDataModel.id
        requstParams["filter_details"] = filterDataModel.details
        requstParams["filter_date"] = filterDataModel.date
        requstParams["filter_amount"] = filterDataModel.amount
        
        
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace1/getTransactions", cuurentView: self){success,responseObject in
            if success == 1 {
                NetworkManager.sharedInstance.dismissLoader()
                self.view.isUserInteractionEnabled = true
                let dict = JSON(responseObject as! NSDictionary)
                if dict["fault"].intValue == 1{
//                    self.loginRequest()
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                }else{
                    if self.pageNumber == 1{
                        self.sellerTransactionViewModel = SellerTransactionViewModel(data:dict)
                        self.tableView.delegate = self
                        self.tableView.dataSource = self
                    }else{
                        self.sellerTransactionViewModel?.addNewTransaction(data: dict)
                    }
                    self.loadPageRequestFlag = true
                    self.tableView.reloadData()
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
            }
        }
        
    }
    
}

//MARK:- TableView Methods
extension SellerTransactionController: TableViewMethods {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if self.sellerTransactionViewModel?.sellerTransaction.count ?? 0 > 0{
            self.tableView.backgroundView = nil
            return self.sellerTransactionViewModel?.sellerTransaction.count ?? 0
        }else{
            let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: tableView.bounds.size.width, height: tableView.bounds.size.height))
            messageLabel.text = "notransaction".localised
            messageLabel.textColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black)
            messageLabel.numberOfLines = 0
            messageLabel.textAlignment = .center;
            messageLabel.font = UIFont(name: BOLDFONT, size: 20)
            messageLabel.sizeToFit()
            self.tableView.backgroundView = messageLabel;
            return 0
        }
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell:TransactionCell = tableView.dequeueReusableCell(withIdentifier: "TransactionCell", for: indexPath) as! TransactionCell
        cell.model = self.sellerTransactionViewModel?.sellerTransaction[indexPath.row]
        return cell
    }
    
}

extension SellerTransactionController{
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentCellCount = self.tableView.numberOfRows(inSection: 0)
        for cell: UITableViewCell in self.tableView.visibleCells {
            if let indexPathValue = self.tableView.indexPath(for: cell){
                if indexPathValue.row == self.tableView.numberOfRows(inSection: 0) - 1 {
                    if (self.sellerTransactionViewModel?.totalCount ?? 0 > currentCellCount) && loadPageRequestFlag{
                        pageNumber += 1
                        loadPageRequestFlag = false
                        callingHttppApi()
                    }
                }
            }
        }
    }
}
