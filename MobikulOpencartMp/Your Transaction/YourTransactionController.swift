//
//  YourTransactionController.swift
//  BroPhone
//
//  Created by kunal on 15/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class YourTransactionController: UIViewController {
    
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var yourTransactionTableView: UITableView!
    
    let defaults = UserDefaults.standard
    var totalCount:Int = 0
    var pageNumber:Int = 1
    var indexPathValue:IndexPath!
    var loadPageRequestFlag:Bool = true
    var transactionViewModel:TransactionViewModel!
    
    lazy var refreshControl: UIRefreshControl = {
        let refreshControl = UIRefreshControl()
        refreshControl.tintColor = Colors.ACCENT_COLOR
        let attributes = [NSAttributedString.Key.foregroundColor: Colors.ACCENT_COLOR]
        let attributedTitle = NSAttributedString(string: "pulltorefresh".localized, attributes: attributes)
        refreshControl.attributedTitle = attributedTitle
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: .valueChanged)
        return refreshControl
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.isNavigationBarHidden = false
        self.topView.layer.addBasicShadow(cornerRadius: 10 )
        self.title = "yourtransaction".localized
        headerLabel.isHidden = true
        yourTransactionTableView.register(UINib(nibName: "RewardTableViewCell", bundle: nil), forCellReuseIdentifier: "RewardTableViewCell")
        yourTransactionTableView.rowHeight = UITableView.automaticDimension
        yourTransactionTableView.estimatedRowHeight = 50
        yourTransactionTableView.separatorColor = UIColor.clear
        yourTransactionTableView.refreshControl = refreshControl
        
        self.callingHttppApi()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    //MARK:- Pull to refresh
    @objc func refresh(_ refreshControl: UIRefreshControl) {
        self.refreshControl.endRefreshing()
        callingHttppApi()
    }
    
    //MARK:- API Call
    
    func callingHttppApi(){
        DispatchQueue.main.async{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader()
            let sessionId = self.defaults.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["wk_token"] = sessionId;
            requstParams["page"] = "\(self.pageNumber)"
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/getTransactionInfo", cuurentView: self){success,responseObject in
                
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if let errorKey = dict.object(forKey: "fault") as? Bool,
                       errorKey {
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    } else {
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        if (dict["error"] as! Int) == 1{
                            let AC = UIAlertController(title: nil, message: (dict["message"] as! String) , preferredStyle: .alert)
                            let okBtn = UIAlertAction(title: "ok".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                                self.navigationController?.popViewController(animated: true)
                            })
                            AC.addAction(okBtn)
                            self.present(AC, animated: true, completion: nil)
                        }else{
                            if self.pageNumber == 1{
                                self.transactionViewModel = TransactionViewModel(data:JSON(responseObject as! NSDictionary))
                                
                            }else{
                                self.transactionViewModel.setTransactionCollectionData(data:JSON(responseObject as! NSDictionary))
                            }
                            self.doFurtherData()
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
        }
    }
    
    func doFurtherData(){
        headerLabel.isHidden = false
        totalCount = self.transactionViewModel.totalCount
        if self.transactionViewModel.transactionCollectionModel.count > 0 {
            headerLabel.text = transactionViewModel.headerMessage.html2String
            loadPageRequestFlag = true
            self.yourTransactionTableView.dataSource = self
            self.yourTransactionTableView.reloadData()
        } else {
            headerLabel.text = "notransaction".localized
        }
    }
}

//MARK:- TableViewMethods
extension YourTransactionController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return self.transactionViewModel.transactionCollectionModel.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell:RewardTableViewCell = tableView.dequeueReusableCell(withIdentifier: "RewardTableViewCell", for: indexPath) as! RewardTableViewCell
        cell.dateValue.text = self.transactionViewModel.transactionCollectionModel[indexPath.row].date_added
        cell.descriptionValue.text = self.transactionViewModel.transactionCollectionModel[indexPath.row].descriptionValue
        cell.pointsValue.text = self.transactionViewModel.transactionCollectionModel[indexPath.row].amount
        cell.pointsLabel.text = NetworkManager.sharedInstance.language(key: "amount")
        
        return cell
    }
    
    //MARK:- UIScrollView
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentCellCount = self.yourTransactionTableView.numberOfRows(inSection: 0)
        for cell: UITableViewCell in self.yourTransactionTableView.visibleCells {
            indexPathValue = self.yourTransactionTableView.indexPath(for: cell)!
            if indexPathValue.row == self.yourTransactionTableView.numberOfRows(inSection: 0) - 1 {
                if (totalCount > currentCellCount) && loadPageRequestFlag{
                    loadPageRequestFlag = false
                    pageNumber += 1;
                    callingHttppApi()
                }
            }
        }
    }
}
