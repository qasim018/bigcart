//
//  SellerWriteReviewViewController.swift
//  MobikulOpencartMp
//
//  Created by kunal on 26/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit

class SellerWriteReviewViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var sendButton: UIBarButtonItem!
    @IBOutlet weak var cancelButton: UIBarButtonItem!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    var sellerWriteReviewViewModel:SellerWriteReviewViewModel?
    var whichApiToProcess:String = ""
    var sellerID:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.register(UINib(nibName: "SellerWriteUpperViewCell", bundle: nil), forCellReuseIdentifier: "SellerWriteUpperViewCell")
        tableView.register(UINib(nibName: "EditingRatingCell", bundle: nil), forCellReuseIdentifier: "EditingRatingCell")
        tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 50
        tableView.separatorColor = UIColor.clear
        self.navigationItem.title = "addreview".localized
        sendButton.title = "send".localised
        cancelButton.title = "cancel".localised
        navigationItem.rightBarButtonItems = [sendButton, cancelButton]
        self.callingHttppApi()
    }
    
    
    @IBAction func sendClick(_ sender: UIBarButtonItem) {
        let errorMessage = "pleasefill".localised+" "
        
        if sellerWriteReviewViewModel?.name == ""{
            NetworkManager.sharedInstance.showWarningSnackBar(msg: errorMessage+"name".localised)
            
            return
        }else if sellerWriteReviewViewModel?.comment == ""{
            NetworkManager.sharedInstance.showWarningSnackBar(msg: errorMessage+"comment".localised)
            return
        }
        for data in self.sellerWriteReviewViewModel?.fields ?? []{
            if data.field_value < 1.0 {
                NetworkManager.sharedInstance.showWarningSnackBar(msg: errorMessage+""+data.field_name)
                return
            }
        }
        
        whichApiToProcess = "sendreview"
        self.callingHttppApi()
    }
    
    
    
    @IBAction func cancelClick(_ sender: UIBarButtonItem) {
        self.dismiss(animated: true, completion: nil)
    }
    
    
    
}


extension SellerWriteReviewViewController{
    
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
        var APiName = ""
        if whichApiToProcess == "sendreview"{
            requstParams["name"] = self.sellerWriteReviewViewModel?.name;
            requstParams["text"] = self.sellerWriteReviewViewModel?.comment;
            requstParams["seller_id"] = self.sellerID;
            
            var dummyDict = [String:String]()
            for data in self.sellerWriteReviewViewModel?.fields ?? []{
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
            APiName = "marketplace/writeReview"
        }else{
            APiName = "marketplace/getReviewFields"
        }
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:APiName, cuurentView: self){success,responseObject in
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
                    if self.whichApiToProcess == "sendreview"{
                        if dict["error"].intValue == 1{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                        }else{
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                            self.dismiss(animated: true, completion: nil)
                        }
                    }else{
                        self.sellerWriteReviewViewModel = SellerWriteReviewViewModel(data:dict)
                        self.tableView.delegate = self
                        self.tableView.dataSource = self
                        self.tableView.reloadData()
                    }
                }
            }else if success == 2{
                self.activityIndicator.stopAnimating()
                self.callingHttppApi();
            }
        }
    }
}


extension SellerWriteReviewViewController:UITableViewDelegate,UITableViewDataSource{
    
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return 2;
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if section == 0{
            return 1
        }else{
            return sellerWriteReviewViewModel?.fields.count ?? 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0{
            let cell:SellerWriteUpperViewCell = tableView.dequeueReusableCell(withIdentifier: "SellerWriteUpperViewCell") as! SellerWriteUpperViewCell
            cell.model = self.sellerWriteReviewViewModel
            return cell
        }else{
            let cell:EditingRatingCell = tableView.dequeueReusableCell(withIdentifier: "EditingRatingCell") as! EditingRatingCell
            let data = self.sellerWriteReviewViewModel?.fields[indexPath.row]
            cell.ratingLabel.halfTextColorChange(fullText: (data?.field_name ?? "") + " *", changeText: "*", changeColor: .systemRed)
            cell.ratingValue.tag = indexPath.row
            cell.sellerWriteReviewViewModel = self.sellerWriteReviewViewModel
            return cell
        }
    }
}
