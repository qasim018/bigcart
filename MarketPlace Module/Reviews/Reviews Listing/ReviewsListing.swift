//
//  ReviewsListing.swift
//  MobikulOpencartMp
//
//  Created by kunal on 19/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit

class ReviewsListing: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var trashButton: UIBarButtonItem!
    
    var reviewListViewModel:ReviewListViewModel?
    var pageNumber:Int = 1
    var loadPageRequestFlag:Bool = true;
    var indexPathValue:IndexPath!
    var rewardFilterData = ReviewsFilterController.RewardFilterData()
    var sortValue:String = ""
    var sortOrder:String = ""
    var deletedIDS = [String]()
    var whichApiToProcess:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        trashButton.isEnabled = false
        self.navigationItem.title = "review".localized
        tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 50
        tableView.separatorColor = UIColor.clear
        tableView.register(UINib(nibName: "ReviewListCell", bundle: nil), forCellReuseIdentifier: "ReviewListCell")
        self.callingHttppApi()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    //MARK:- IBActions
    @IBAction func filterClick(_ sender: UIBarButtonItem) {
        let storyboardRef = UIStoryboard(name: "ReviewStoryboard", bundle: nil)
        let vc = storyboardRef.instantiateViewController(withIdentifier: "ReviewsFilterController") as! ReviewsFilterController
        vc.filterData = { [weak self] filterData in
            self?.rewardFilterData = filterData
            self?.whichApiToProcess = ""
            self?.callingHttppApi()
        }
        vc.rewardFilterData = self.rewardFilterData
        let navController = UINavigationController(rootViewController: vc)
        self.present(navController, animated: true)
    }
    
    @IBAction func sortClick(_ sender: UIBarButtonItem) {
        
        let alert = UIAlertController(title: NetworkManager.sharedInstance.language(key: "chooseyoursortselection"), message: nil, preferredStyle: .actionSheet)
        for  data in self.reviewListViewModel?.reviewSortData ?? []{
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
                self.whichApiToProcess = ""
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
    
    @IBAction func trashClick(_ sender: UIBarButtonItem) {
        deletedIDS = [String]()
        for data in self.reviewListViewModel?.reviewListModel ?? []{
            if data.isCheck{
                deletedIDS.append(data.review_id)
            }
        }
        if deletedIDS.count > 0{
            whichApiToProcess = "delete"
            self.callingHttppApi()
        }else{
            NetworkManager.sharedInstance.showWarningSnackBar(msg: "pleaseselectreview".localised)
        }
    }
    
    //MARK:- API Calls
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
            if val == 1 {
                let dict = responseObject as! NSDictionary
                defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                defaults.synchronize();
                self.callingHttppApi()
            } else if val == 2 {
                self.loginRequest();
            }
        }
    }
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader(lotti: false )
        let sessionId = defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        var APIName:String = ""
        if whichApiToProcess == "delete"{
            do {
                let jsonSortData =  try JSONSerialization.data(withJSONObject: deletedIDS, options: .prettyPrinted)
                let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
                requstParams["review_ids"] = jsonSortString
            }
            catch {
                print(error.localizedDescription)
            }
            APIName = "marketplace/deleteReviews";
        }else{
            APIName = "marketplace/getReviews";
            requstParams["page"] = "\(self.pageNumber)";
            requstParams["filter_customer"] = self.rewardFilterData.customerName
            requstParams["filter_status"] = self.rewardFilterData.status
            requstParams["filter_createdate"] = self.rewardFilterData.date
            requstParams["order"] = self.sortOrder
            requstParams["sort"] = self.sortValue
        }
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:APIName, cuurentView: self){success,responseObject in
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
                    if self.whichApiToProcess == "delete"{
                        if dict["error"].intValue == 0{
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                            self.whichApiToProcess = ""
                            self.pageNumber = 1
                            self.callingHttppApi()
                        }else{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                        }
                        
                    }else{
                    if self.pageNumber == 1{
                        self.reviewListViewModel = ReviewListViewModel(data: dict)
                        self.tableView.delegate = self
                        self.tableView.dataSource = self
                    }else{
                        self.reviewListViewModel?.addnewReviewList(data: dict)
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
}

//MARK:- TableViewMethods
extension ReviewsListing: TableViewMethods{
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if self.reviewListViewModel?.reviewListModel.count ?? 0 > 0{
            self.tableView.backgroundView = nil
            self.trashButton.isEnabled = true
            return self.reviewListViewModel?.reviewListModel.count ?? 0
        }else{
            let emptyview = EmptyNewAddressView(frame: tableView.frame)
                          emptyview.emptyImages.image = UIImage(named: "no-content 1")!
                          emptyview.labelMessage.text = "noreviews".localized
                          emptyview.addressButton.isHidden = true
            emptyview.childView.layer.addBasicShadow(cornerRadius: 10)
            
            
            
            let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: tableView.bounds.size.width, height: tableView.bounds.size.height))
            messageLabel.text = "noreviews".localised
            messageLabel.textColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black)
            messageLabel.numberOfLines = 0;
            messageLabel.textAlignment = .center;
            messageLabel.font =  UIFont(name: "URWDINArabic-Regular"  , size: 15)
            messageLabel.sizeToFit()
            self.trashButton.isEnabled = false
            self.tableView.backgroundView = emptyview
        }
        return self.reviewListViewModel?.reviewListModel.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ReviewListCell", for: indexPath) as! ReviewListCell
        cell.model = self.reviewListViewModel?.reviewListModel[indexPath.row]
        cell.editButton.addTarget(self, action: #selector(editReview(sender:)), for: .touchUpInside)
        cell.editButton.tag = indexPath.row
        cell.selectSwitch.addTarget(self, action: #selector(selctReviewList), for: .valueChanged)
        cell.selectSwitch.tag = indexPath.row
        return cell
    }
    
    @objc func editReview(sender: UIButton){
        let storyboardRef = UIStoryboard(name: "ReviewStoryboard", bundle: nil)
        let vc = storyboardRef.instantiateViewController(withIdentifier: "ReviewEditingController") as! ReviewEditingController
        vc.review_id = self.reviewListViewModel?.reviewListModel[sender.tag].review_id ?? ""
        vc.refereshTable = { [weak self] in
            self?.whichApiToProcess = ""
            self?.callingHttppApi()
        }
        vc.isEditingEnable = self.reviewListViewModel?.review_edit_delete_status == 1 ? true:false
        let navController = UINavigationController(rootViewController: vc)
        self.present(navController, animated: true)
    }
    
    @objc func selctReviewList(sender: UISwitch){
        self.reviewListViewModel?.reviewListModel[sender.tag].isCheck = sender.isOn
    }
}

extension ReviewsListing {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentCellCount = self.tableView.numberOfRows(inSection: 0)
        for cell: UITableViewCell in self.tableView.visibleCells {
            if let indexPathValue = self.tableView.indexPath(for: cell){
                if indexPathValue.row == self.tableView.numberOfRows(inSection: 0) - 1 {
                    if (self.reviewListViewModel?.totalNumber ?? 0 > currentCellCount) && loadPageRequestFlag{
                        pageNumber += 1
                        loadPageRequestFlag = false
                        self.whichApiToProcess = ""
                        callingHttppApi()
                    }
                }
            }
        }
    }
}
