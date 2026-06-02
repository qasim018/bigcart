//
//  SearchOptionsViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 11/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

protocol AddOptionData {
    func add(type: optionType)
}

class SearchOptionsViewController: UIViewController {
    
    @IBOutlet weak var findTblView: UITableView!
    
    lazy   var searchBars:UISearchBar = UISearchBar(frame: CGRect(x: CGFloat(15), y: CGFloat(5), width: CGFloat(200), height: CGFloat(20)))
    var searchActive: Bool = false
    var searchtext: String = ""
    var heading : String = ""
    var defaults = UserDefaults.standard
    var searchQuery: String = ""
    var searchResultsArr = [Any]()
    var optionsDataModel : OptionsDataModel!
    var delegate: AddOptionData?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = heading.localised
        searchBars.delegate = self
        if #available(iOS 13.0, *) {
            searchBars.searchTextField.tintColor = Colors.ACCENT_COLOR
        }
        self.navigationItem.titleView = searchBars
        self.navigationItem.setHidesBackButton(true, animated: false)
        
        let add = UIBarButtonItem(title: "cancel".localised, style: .plain, target: self, action: #selector(popBack(_:)))
        navigationItem.rightBarButtonItems = [add]
        
        findTblView.keyboardDismissMode = .onDrag
        findTblView.register(SearchOptionAddTableViewCell.nib, forCellReuseIdentifier: SearchOptionAddTableViewCell.identifier)
     
        callingHttppApi()
    }

    //MARK:- Add option
    @IBAction func addOptionBtnClicked(_ sender: UIButton)    {
        //options tab
        var optionsValue = OptionValuesData()
        optionsValue.option_id = ((searchResultsArr[sender.tag] as! [String : Any])["option_id"] as? String)!
        
        if let tmpOptionValuesArr = (searchResultsArr[sender.tag] as! [String : Any])["option_value"] as? [Any] {
            for val in tmpOptionValuesArr {
                let subValueOption = SubOptionsValuesData(data: JSON(val))
                optionsValue.option_values.append(subValueOption)
            }
        }
        
        optionsDataModel.option_values.append(optionsValue)
        
        var productOptionsData = ProductOptionsData()
        productOptionsData.name = ((searchResultsArr[sender.tag] as! [String : Any])["name"] as? String)!
        productOptionsData.option_id = ((searchResultsArr[sender.tag] as! [String : Any])["option_id"] as? String)!
        productOptionsData.product_option_id = ""
        productOptionsData.required = false
        productOptionsData.type = ((searchResultsArr[sender.tag] as! [String : Any])["type"] as? String)!
        
        let productOptionValueData = ProductOptionValueData()
        productOptionsData.product_option_value.append(productOptionValueData)
        
        if productOptionsData.name != ""    {
            optionsDataModel.product_options.append(productOptionsData)
        }
        
        self.navigationController?.popViewController(animated: true)
        
        switch ((searchResultsArr[sender.tag] as! [String : Any])["type"] as? String)! {
        case "select":
            delegate?.add(type: .select)
        case "checkbox":
            delegate?.add(type: .checkbox)
        case "radio":
            delegate?.add(type: .radio)
        case "date":
            delegate?.add(type: .date)
        case "datetime":
            delegate?.add(type: .datetime)
        case "time":
            delegate?.add(type: .time)
        case "text":
            delegate?.add(type: .text)
        case "textarea":
            delegate?.add(type: .textarea)
        case "file":
            delegate?.add(type: .file)
        default:
            print("wrong type")
        }
    }
    
    @IBAction func popBack(_ sender: UIButton)    {
        self.navigationController?.popViewController(animated: false)
    }
}

//MARK:- UISearchDisplayDelegate , UISearchBarDelegate
extension SearchOptionsViewController : UISearchDisplayDelegate,UISearchBarDelegate {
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

extension SearchOptionsViewController : UITableViewDelegate, UITableViewDataSource   {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return searchResultsArr.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: SearchOptionAddTableViewCell.identifier, for: indexPath) as! SearchOptionAddTableViewCell
        cell.title.text = (searchResultsArr[indexPath.row] as! [String : Any])["name"] as? String
        cell.addBtn.tag = indexPath.row
        cell.addBtn.addTarget(self, action: #selector(addOptionBtnClicked(_:)), for: .touchUpInside)
        cell.selectionStyle = .none
        return cell
    }
}

//MARK:- API Call
extension SearchOptionsViewController  {
    
    func callingHttppApi() {
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        var requstParams = [String:Any]()
        
        requstParams["wk_token"] = UserDefaults.standard.object(forKey: "wk_token")!
        requstParams["filter_name"] = searchtext
        requstParams["function"] = "option"
        
        NetworkManager.sharedInstance.callingHttpRequest(params: requstParams,
                                                         apiname: "marketplace/autocomplete",
                                                         cuurentView: self)
        { success, responseObject in
            if success == 1 {
                self.view.isUserInteractionEnabled = true
                NetworkManager.sharedInstance.dismissLoader()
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
                    let resultDict : JSON = JSON(responseObject!)
                    if resultDict["error"].intValue == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        let data = JSON(responseObject as! NSDictionary)
                        if self.searchtext != "" {
                            self.searchBars.isLoading = false
                        }
                        if let array = data["result"].arrayObject {
                            self.searchResultsArr = array.map({
                                $0
                            })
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
    
    func loginRequest() {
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
}
