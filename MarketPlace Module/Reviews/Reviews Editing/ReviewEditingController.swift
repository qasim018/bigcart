//
//  ReviewEditingController.swift
//  MobikulOpencartMp
//
//  Created by kunal on 25/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit

class ReviewEditingController: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var saveButton: UIBarButtonItem!
    @IBOutlet weak var cancelButton: UIBarButtonItem!
    
    //MARK:- Properties
    var review_id: String = ""
    var reviewEditingViewModel: ReviewEditingViewModel?
    var whichApiToProcess: String = ""
    var refereshTable: (()->())?
    var isEditingEnable: Bool = false
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.callingHttppApi()
        tableView.register(UINib(nibName: "EditingUpperCell", bundle: nil), forCellReuseIdentifier: "EditingUpperCell")
        tableView.register(UINib(nibName: "EditingRatingCell", bundle: nil), forCellReuseIdentifier: "EditingRatingCell")
        tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 50
        tableView.separatorColor = UIColor.clear
        self.navigationItem.title = "editreview".localized
        saveButton.title = "save".localized
        cancelButton.title = "cancel".localized
        if !isEditingEnable{
            saveButton.isEnabled = false
            self.navigationItem.title = "review".localized
        }
    }
    
    @IBAction func saveClick(_ sender: UIBarButtonItem) {
        let errorMessage = "pleasefill".localized+" "
        
        if self.reviewEditingViewModel?.text == ""{
            NetworkManager.sharedInstance.showWarningSnackBar(msg: errorMessage+"text".localized)
            return
        }
        whichApiToProcess = "edit"
        self.callingHttppApi()
    }
    
    @IBAction func cancelClick(_ sender: UIBarButtonItem) {
        self.dismiss(animated: true, completion: nil)
    }
}

//MARK:- API Calls
extension ReviewEditingController{
    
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
        
        activityIndicator.startAnimating()
        let sessionId = defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
 
        var APIName:String = ""
        
        if whichApiToProcess == "edit"{
            APIName = "marketplace/editReview"
            requstParams["cust_id"] = self.reviewEditingViewModel?.customer_id
            requstParams["customer"] = self.reviewEditingViewModel?.customer_name
            requstParams["text"] = self.reviewEditingViewModel?.text
            if reviewEditingViewModel?.status ?? false{
            requstParams["status"] = "1"
            }else{
            requstParams["status"] = "0"
            }
            
            var dummyDict = [String:String]()
            for data in self.reviewEditingViewModel?.fields ?? []{
                dummyDict[data.field_id] = String(format:"%f",data.field_value)
            }
            
            do {
                let jsonSortData =  try JSONSerialization.data(withJSONObject: dummyDict, options: .prettyPrinted)
                let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
                requstParams["review_attributes"] = jsonSortString
            }
            catch {
                print(error.localizedDescription)
            }
        }else{
            requstParams["review_id"] = self.review_id;
            APIName = "marketplace/getReviewDetails"
        }
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:APIName, cuurentView: self){success,responseObject in
            if success == 1 {
                self.activityIndicator.stopAnimating()
                let dict = JSON(responseObject as! NSDictionary)
                if dict["fault"].intValue == 1{
//                    self.loginRequest()
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                }else{
                    if self.whichApiToProcess == "edit"{
                        if dict["error"].intValue == 0{
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                            self.dismiss(animated: true, completion: nil)
                            self.refereshTable?()
                        }else{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                        }
                    }else{
                     self.reviewEditingViewModel = ReviewEditingViewModel(data: dict)
                     self.doFurther()
                    }
                }
            }else if success == 2{
                self.activityIndicator.stopAnimating()
                self.callingHttppApi();
            }
        }
    }
    
    func doFurther(){
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.reloadData()
    }
    
}

//MARK:- TableView Methods
extension ReviewEditingController: TableViewMethods{
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return 2;
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if section == 0{
            return 1
        }else{
            return self.reviewEditingViewModel?.fields.count ?? 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0{
            let cell:EditingUpperCell = tableView.dequeueReusableCell(withIdentifier: "EditingUpperCell") as! EditingUpperCell
            cell.model = self.reviewEditingViewModel
            cell.mainView.isUserInteractionEnabled = self.isEditingEnable ? true : false
            return cell
        }else{
            let cell:EditingRatingCell = tableView.dequeueReusableCell(withIdentifier: "EditingRatingCell") as! EditingRatingCell
            cell.ratingValue.tag = indexPath.row
            cell.model = self.reviewEditingViewModel
            cell.ratingValue.value = self.reviewEditingViewModel?.fields[indexPath.row].field_value ?? 0
            cell.ratingLabel.text = self.reviewEditingViewModel?.fields[indexPath.row].field_name
            cell.mainView.isUserInteractionEnabled = self.isEditingEnable ? true : false
            return cell
        }
    }
}
