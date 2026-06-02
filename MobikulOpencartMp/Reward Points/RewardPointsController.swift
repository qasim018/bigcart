//
//  RewardPointsController.swift
//  BroPhone
//
//  Created by kunal on 15/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class RewardPointsController: UIViewController {
    
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var rewardTableView: UITableView!
    
    let defaults = UserDefaults.standard
    var totalCount:Int = 0
    var pageNumber:Int = 1
    var rewardPointViewModel:RewardPointViewModel!
    var indexPathValue:IndexPath!
    var loadPageRequestFlag:Bool = true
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
        
        self.title = NetworkManager.sharedInstance.languageBundle.localizedString(forKey: "rewardpoints", value: "", table: nil);
        headerLabel.isHidden = true
        rewardTableView.register(UINib(nibName: "RewardTableViewCell", bundle: nil), forCellReuseIdentifier: "RewardTableViewCell")
        rewardTableView.rowHeight = UITableView.automaticDimension
        rewardTableView.estimatedRowHeight = 50
        rewardTableView.separatorColor = UIColor.clear
        rewardTableView.refreshControl = refreshControl
        
        //Call API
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
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/getRewardInfo", cuurentView: self){success,responseObject in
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
                        if self.pageNumber == 1{
                            self.rewardPointViewModel = RewardPointViewModel(data:JSON(responseObject as! NSDictionary))
                            
                        }else{
                            self.rewardPointViewModel.setRewardCollectionData(data:JSON(responseObject as! NSDictionary))
                        }
                        self.doFurtherData()
                    }
                    
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
        }
    }
    
    func doFurtherData(){
        totalCount = self.rewardPointViewModel.totalCount
        headerLabel.isHidden = false
        if self.rewardPointViewModel.rewardCollectionModel.count > 0{
            headerLabel.text = rewardPointViewModel.headerMessage.html2String
            loadPageRequestFlag = true
            self.rewardTableView.delegate = self
            self.rewardTableView.dataSource = self
            self.rewardTableView.reloadData()
        }
        else{
            headerLabel.text = "noreward".localized
        }
    }
}

//MARK:- UITableView
extension RewardPointsController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return self.rewardPointViewModel.rewardCollectionModel.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell:RewardTableViewCell = tableView.dequeueReusableCell(withIdentifier: "RewardTableViewCell", for: indexPath) as! RewardTableViewCell
        cell.dateValue.text = self.rewardPointViewModel.rewardCollectionModel[indexPath.row].date_added
        cell.descriptionValue.text = self.rewardPointViewModel.rewardCollectionModel[indexPath.row].descriptionValue
        cell.pointsValue.text = self.rewardPointViewModel.rewardCollectionModel[indexPath.row].points
        cell.pointsLabel.text = "points".localized
        return cell
    }
    
    //MARK:- UIScrollViewDelegate
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentCellCount = self.rewardTableView.numberOfRows(inSection: 0)
        for cell: UITableViewCell in self.rewardTableView.visibleCells {
            indexPathValue = self.rewardTableView.indexPath(for: cell)!
            if indexPathValue.row == self.rewardTableView.numberOfRows(inSection: 0) - 1 {
                if (totalCount > currentCellCount) && loadPageRequestFlag{
                    loadPageRequestFlag = false
                    pageNumber += 1;
                    callingHttppApi()
                }
            }
        }
    }
}
