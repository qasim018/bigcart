//
//  FindLinksViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 15/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class FindLinksViewController: UIViewController {
    
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var findTblView: UITableView!

    var searchtext: String = ""
    var heading: String = ""
    let defaults = UserDefaults.standard
    var searchResultsArr = [Any]()
    var linksDataModel: LinksDataModel!
    var optionsDataModel: OptionsDataModel!
    var from = fromVC.links
    lazy var emptyView: EmptyNewAddressView = {
        let view = EmptyNewAddressView(frame: self.view.frame)
        view.addressButton.isHidden = true
        view.emptyImages.image = UIImage(named: "empty_downloads")!
        view.labelMessage.text = self.heading.localized + " " +  "empty".localized
        return view
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = heading.localised
        searchBar.delegate = self
        searchBar.tintColor = Colors.ACCENT_COLOR
        if #available(iOS 13.0, *) {
            searchBar.searchTextField.tintColor = Colors.ACCENT_COLOR
        } 
        
        self.navigationItem.setHidesBackButton(true, animated: false)
        
        let add = UIBarButtonItem(title: "cancel".localised, style: .plain, target: self, action: #selector(popBack(_:)))
        navigationItem.rightBarButtonItems = [add]
        
        findTblView.keyboardDismissMode = .onDrag
        findTblView.register(SearchOptionAddTableViewCell.nib, forCellReuseIdentifier: SearchOptionAddTableViewCell.identifier)
        
        callingHttppApi()
    }
    
    //MARK:- Remove Option
    @objc func removeOptionBtnClicked(_ sender: UIButton) {
        if from == .links   {
            linksDataModel.product_filter.remove(at: sender.tag)
        } else if from == .downloads {
            linksDataModel.product_downloads.remove(at: sender.tag)
        } else if from == .related {
            linksDataModel.product_related.remove(at: sender.tag)
        }
        //        else if from == .options {
        //            linksDataModel.opt.remove(at: sender.tag)
        //        }
        self.navigationController?.popViewController(animated: true)
    }
    
    //MARK:- Add option
    @IBAction func addOptionBtnClicked(_ sender: UIButton)    {
        
        if from == .links   {
            if !linksDataModel.checkExistence(from: from, id: (searchResultsArr[sender.tag] as! [String : String])["filter_id"]!)    {
                var productFilterObj = ProductFilterData()
                productFilterObj.filter_id = (searchResultsArr[sender.tag] as! [String : String])["filter_id"]!
                productFilterObj.name = (searchResultsArr[sender.tag] as! [String : String])["name"]!
                linksDataModel.product_filter.append(productFilterObj)
            }
        } else if from == .downloads   {
            if !linksDataModel.checkExistence(from: from, id: (searchResultsArr[sender.tag] as! [String : String])["download_id"]!)    {
                var productDownloadObj = ProductDownloadData()
                productDownloadObj.download_id = (searchResultsArr[sender.tag] as! [String : String])["download_id"]!
                productDownloadObj.name = (searchResultsArr[sender.tag] as! [String : String])["name"]!
                linksDataModel.product_downloads.append(productDownloadObj)
            }
        }else if from == .related   {
            if !linksDataModel.checkExistence(from: from, id: (searchResultsArr[sender.tag] as! [String : Any])["product_id"]! as! String)    {
                var productRelatedObj = ProductRelatedData()
                productRelatedObj.product_id = (searchResultsArr[sender.tag] as! [String : Any])["product_id"]! as! String
                productRelatedObj.name = (searchResultsArr[sender.tag] as! [String : Any])["name"]! as! String
                linksDataModel.product_related.append(productRelatedObj)
            }
        }
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func popBack(_ sender: UIButton)    {
        self.navigationController?.popViewController(animated: false)
    }
}

//MARK:- UISearchDisplayDelegate , UISearchBarDelegate
extension FindLinksViewController : UISearchDisplayDelegate,UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.count > 0{
            searchBar.isLoading = true
            searchtext = searchText
            NetworkManager.sharedInstance.removePreviousNetworkCall()
            callingHttppApi()
        }else{
            searchBar.isLoading = false
            searchtext = ""
            callingHttppApi()
        }
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar){
        navigationController?.popViewController(animated: false)
    }
}

// MARK:- UITableView Methods
extension FindLinksViewController : UITableViewDelegate, UITableViewDataSource   {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        if from == .links  {
            return linksDataModel.product_filter.isEmpty ? 1 : 2
        } else if from == .downloads {
            return linksDataModel.product_downloads.isEmpty ? 1 : 2
        } else if from == .related {
            return linksDataModel.product_related.isEmpty ? 1 : 2
        }
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if from == .links &&
            !linksDataModel.product_filter.isEmpty &&
            section == 0 {
            return linksDataModel.product_filter.count
        } else if from == .downloads &&
            !linksDataModel.product_downloads.isEmpty &&
            section == 0 {
            return linksDataModel.product_downloads.count
        } else if from == .related &&
            !linksDataModel.product_related.isEmpty &&
            section == 0 {
            return linksDataModel.product_related.count
        }
        return searchResultsArr.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if from == .links &&
            !linksDataModel.product_filter.isEmpty {
            if indexPath.section == 0 {
                let cell = tableView.dequeueReusableCell(withIdentifier: SearchOptionAddTableViewCell.identifier, for: indexPath) as! SearchOptionAddTableViewCell
                cell.title.text = linksDataModel.product_filter[indexPath.row].name
                cell.addBtn.setTitle("-", for: .normal)
                cell.addBtn.tag = indexPath.row
                cell.addBtn.addTarget(self, action: #selector(removeOptionBtnClicked(_:)), for: .touchUpInside)
                cell.selectionStyle = .none
                return cell
            }
        } else if from == .downloads &&
            !linksDataModel.product_downloads.isEmpty {
            if indexPath.section == 0 {
                let cell = tableView.dequeueReusableCell(withIdentifier: SearchOptionAddTableViewCell.identifier, for: indexPath) as! SearchOptionAddTableViewCell
                cell.title.text = linksDataModel.product_downloads[indexPath.row].name
                cell.addBtn.setTitle("-", for: .normal)
                cell.addBtn.tag = indexPath.row
                cell.addBtn.addTarget(self, action: #selector(removeOptionBtnClicked(_:)), for: .touchUpInside)
                cell.selectionStyle = .none
                return cell
            }
        } else if from == .related &&
            !linksDataModel.product_related.isEmpty {
            if indexPath.section == 0 {
                let cell = tableView.dequeueReusableCell(withIdentifier: SearchOptionAddTableViewCell.identifier, for: indexPath) as! SearchOptionAddTableViewCell
                cell.title.text = linksDataModel.product_related[indexPath.row].name
                cell.addBtn.setTitle("-", for: .normal)
                cell.addBtn.tag = indexPath.row
                cell.addBtn.addTarget(self, action: #selector(removeOptionBtnClicked(_:)), for: .touchUpInside)
                cell.selectionStyle = .none
                return cell
            }
        }
        
        let cell = tableView.dequeueReusableCell(withIdentifier: SearchOptionAddTableViewCell.identifier, for: indexPath) as! SearchOptionAddTableViewCell
        cell.title.text = (searchResultsArr[indexPath.row] as! [String : Any])["name"] as? String
        cell.addBtn.tag = indexPath.row
        cell.addBtn.setTitle("+", for: .normal)
        cell.addBtn.addTarget(self, action: #selector(addOptionBtnClicked(_:)), for: .touchUpInside)
        cell.selectionStyle = .none
        return cell
    }
}

//MARK:- API Call
extension FindLinksViewController {
    
    func callingHttppApi(){
        
        self.view.isUserInteractionEnabled = false
        var requstParams = [String:Any]()
        
        requstParams["wk_token"] = UserDefaults.standard.object(forKey: "wk_token")!;
        requstParams["filter_name"] = searchtext;
        switch from {
        case .links:
            requstParams["function"] = "filter";
        case .downloads:
            requstParams["function"] = "download";
        case .options:
            requstParams["function"] = "option";
        case .related:
            requstParams["function"] = "related";
        default:
            break
        }
        
        NetworkManager.sharedInstance.callingHttpRequest(
            params: requstParams,
            apiname: "marketplace/autocomplete",
            cuurentView: self )
        { success, responseObject in
            if success == 1 {
                let dict = responseObject as! NSDictionary
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool
                    if fault == true{
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    }
                }else{
                    self.view.isUserInteractionEnabled = true
                    self.searchBar.isLoading = false
                    let resultDict : JSON = JSON(responseObject!)
                    if resultDict["error"].intValue == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        let data = JSON(responseObject as! NSDictionary)
                        if let array = data["result"].arrayObject {
                            self.searchResultsArr = array.map({
                                $0
                            })
                        }
                        if self.from == .related {
                            var searchResultsArrTmp = [Any]()
                            for i in 0..<self.searchResultsArr.count    {
                                if (self.searchResultsArr[i] as! [String : Any])["name"]! as! String != ""  {
                                    searchResultsArrTmp.append(self.searchResultsArr[i])
                                }
                            }
                            self.searchResultsArr = searchResultsArrTmp
                        }
                        if self.searchResultsArr.isEmpty &&
                            ((self.from == .links && self.linksDataModel.product_filter.isEmpty) ||
                                (self.from == .downloads && self.linksDataModel.product_downloads.isEmpty) ||
                                (self.from == .related && self.linksDataModel.product_related.isEmpty)) {
                            self.view.addSubview(self.emptyView)
                        } 
                        self.findTblView.reloadData()
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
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
                self.defaults.synchronize();
                self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
    }
}
