//
//  LinksViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 15/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit
import MaterialComponents


class LinksViewController: UIViewController {
    
 //   @IBOutlet weak var manufacturerTitle: UILabel!
    @IBOutlet weak var manufacturerVal: MDCOutlinedTextField!
    
    @IBOutlet weak var categoryView: UIView!
    @IBOutlet weak var categoryCount: UILabel!
    @IBOutlet weak var categoryTitle: UILabel!
    
    @IBOutlet weak var filterView: UIView!
    @IBOutlet weak var filterCount: UILabel!
    @IBOutlet weak var filterTitle: UILabel!
    
    @IBOutlet weak var downloadsView: UIView!
    @IBOutlet weak var downloadsCount: UILabel!
    @IBOutlet weak var downloadsTitle: UILabel!
    
    @IBOutlet weak var relatedProductsView: UIView!
    @IBOutlet weak var relatedProductsCount: UILabel!
    @IBOutlet weak var relatedProductsTitle: UILabel!
    
    @IBOutlet weak var saveNContinueBtn: UIButton!
    
    var productId : String = ""
    var apiname : ApiName = .getLinksForm
    var defaults = UserDefaults.standard
    var linksDataModel : LinksDataModel!
    var searchResultsArr = [Any]()
    var manufacturerSearchtext : String = ""
    var manufacturerPickerView: UIPickerView!
    var indexCollection: AddProductViewModel.IndexCollection?
    var index: Int =  -1
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "links".localised
        categoryView.backgroundColor = UIColor.black
        filterView.backgroundColor = UIColor.black
        downloadsView.backgroundColor = UIColor.black
        relatedProductsView.backgroundColor = UIColor.black
        
        
        
        categoryView.layer.addBasicShadow(cornerRadius: 10)
        filterView.layer.addBasicShadow(cornerRadius: 10)
        downloadsView.layer.addBasicShadow(cornerRadius: 10)
        relatedProductsView.layer.addBasicShadow(cornerRadius: 10)
        
        saveNContinueBtn.applyCorner()
        saveNContinueBtn.setTitle("saveandcontinue".localised, for: .normal)
        
        manufacturerVal.label.text =  "manufacturer".localised
       
        categoryTitle.text = "category".localised
        filterTitle.text = "filter".localised
        downloadsTitle.text = "downloads".localised
        relatedProductsTitle.text = "relatedproducts".localised
        
        addTapGesturesInView()
        
        manufacturerPickerView = UIPickerView()
        manufacturerPickerView.tag = 1000
        manufacturerVal.tintColor = Colors.ACCENT_COLOR
        manufacturerVal.inputView = manufacturerPickerView
        manufacturerPickerView.delegate = self
        
        apiname = .getLinksForm
        callingHttppApi()
        
        // Do any additional setup after loading the view.
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        if linksDataModel != nil {
            refreshViewCounts()
        }
    }
    
    @IBAction func textValueChange(_ sender: UITextField)   {
        apiname = .getManufacturer
        callingHttppApi()
    }
    
    //MARK:- Save Btn
    @IBAction func saveBtnClicked(_ sender: UIButton)   {
        apiname = .setLinksForm
        if linksDataModel.is_category && (linksDataModel.getIdArr(from: fromVC.category).count < 1){
            NetworkManager.sharedInstance.showWarningSnackBar(msg: "Please select atleast one category".localized)
            return
        }
        callingHttppApi()
    }
    
    //MARK:- Tap Gestures
    func addTapGesturesInView() {
        let categoryTapGesture = UITapGestureRecognizer(target: self, action: #selector(categoryTapped(_:)))
        categoryView.addGestureRecognizer(categoryTapGesture)
        
        let filterTapGesture = UITapGestureRecognizer(target: self, action: #selector(filterTapped(_:)))
        filterView.addGestureRecognizer(filterTapGesture)
        
        let downloadsTapGesture = UITapGestureRecognizer(target: self, action: #selector(downloadsTapped(_:)))
        downloadsView.addGestureRecognizer(downloadsTapGesture)
        
        let relatedProductsTapGesture = UITapGestureRecognizer(target: self, action: #selector(relatedProductsTapped(_:)))
        relatedProductsView.addGestureRecognizer(relatedProductsTapGesture)
    }
    
    //MARK:- Gestures Actions
    @objc func categoryTapped(_ sender: UITapGestureRecognizer)   {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "LinksCategoriesViewController") as! LinksCategoriesViewController
        vc.category_id = "0"
        vc.selectedIds = linksDataModel.product_categories
        vc.delegate = self
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
    @objc func filterTapped(_ sender: UITapGestureRecognizer)   {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "FindLinksViewController") as! FindLinksViewController
        vc.heading = "filter".localised
        vc.from = fromVC.links
        vc.linksDataModel = linksDataModel
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
    @objc func downloadsTapped(_ sender: UITapGestureRecognizer)   {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "FindLinksViewController") as! FindLinksViewController
        vc.heading = "downloads".localised
        vc.from = fromVC.downloads
        vc.linksDataModel = linksDataModel
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
    @objc func relatedProductsTapped(_ sender: UITapGestureRecognizer)   {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "FindLinksViewController") as! FindLinksViewController
        vc.heading = "relatedproducts".localised
        vc.from = fromVC.related
        vc.linksDataModel = linksDataModel
        self.navigationController?.pushViewController(vc, animated: false)
    }
}

//MARK:- UITextField Methods
extension LinksViewController: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return false
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        apiname = .getManufacturer
        callingHttppApi()
        print("Hello world")
        return true
    }
}

//MARK:- API Call
extension LinksViewController {
    
    func callingHttppApi() {
        self.view.endEditing(true)
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        
        switch apiname {
        case .setLinksForm :
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "links"
            requstParams["manufacturer"] = linksDataModel.manufacturer
            requstParams["manufacturer_id"] = linksDataModel.manufacturer_id
            requstParams["product_category"] = jsonEncode(jsonObj:linksDataModel.getIdArr(from: fromVC.category))
            requstParams["product_filter"] = jsonEncode(jsonObj: linksDataModel.getIdArr(from: fromVC.links))
            requstParams["product_download"] = jsonEncode(jsonObj: linksDataModel.getIdArr(from: fromVC.downloads))
            requstParams["product_related"] = jsonEncode(jsonObj: linksDataModel.getIdArr(from: fromVC.related))
            requstParams["product_id"] = productId
            
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/setProductData", cuurentView: self){success,responseObject in
                if success == 1 {
                    self.view.isUserInteractionEnabled = true
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool
                        
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    }else{
                        
                        let resultDict : JSON = JSON(responseObject!)
                        if resultDict["error"].number == 1{
                            NetworkManager.sharedInstance.dismissLoader()
                            NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                        }else{
                            NetworkManager.sharedInstance.dismissLoader()
                            self.indexCollection?.addIndex = self.index
                            self.navigationController?.popViewController(animated: true)
                        }
                    }
                }else if success == 2{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        case .getLinksForm:
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "links"
            requstParams["product_id"] = productId
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/getProductData", cuurentView: self){success,responseObject in
                if success == 1 {
                    self.view.isUserInteractionEnabled = true
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool
                        
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    }else{
                        let resultDict : JSON = JSON(responseObject!)
                        if resultDict["error"].number == 1{
                            NetworkManager.sharedInstance.dismissLoader()
                            NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                        }else{
                            NetworkManager.sharedInstance.dismissLoader()
                            self.linksDataModel = LinksDataModel(data: resultDict)
                            self.apiname = .getLinksForm
                            self.doFurtherProcessingWithResults()
                        }
                    }
                }else if success == 2{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        case .getManufacturer :
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "manufacturer"
            requstParams["filter_name"] = ""
            
            NetworkManager.sharedInstance.callingHttpRequest( params: requstParams,
                                                              apiname: "marketplace/autocomplete",
                                                              cuurentView: self)
            { success, responseObject in
                if success == 1 {
                    self.view.isUserInteractionEnabled = true
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    } else {
                        let resultDict : JSON = JSON(responseObject!)
                        if resultDict["error"].number == 1{
                            NetworkManager.sharedInstance.dismissLoader()
                            NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                        } else {
                            NetworkManager.sharedInstance.dismissLoader()
                            let data = JSON(responseObject as! NSDictionary)
                            if let array = data["result"].arrayObject {
                                self.searchResultsArr = array.map({
                                    $0
                                })
                            }
                            self.manufacturerPickerView.reloadAllComponents()
                        }
                    }
                }else if success == 2{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        default:
            print("")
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
                self.loginRequest()
            }
        }
    }
    
    func doFurtherProcessingWithResults()   {
        switch apiname {
        case .setLinksForm :
            print("")
        case .getLinksForm:
            refreshViewCounts()
        default:
            print("")
        }
    }
    
    func refreshViewCounts() {
        self.categoryCount.text = String(linksDataModel.product_categories.count)
        self.filterCount.text = String(linksDataModel.product_filter.count)
        self.downloadsCount.text = String(linksDataModel.product_downloads.count)
        self.relatedProductsCount.text = String(linksDataModel.product_related.count)
        
        manufacturerVal.text = self.linksDataModel.manufacturer
    }
    
    //JSON encoding
    func jsonEncode(jsonObj: Any) -> String  {
        do {
            let jsonSortData =  try JSONSerialization.data(withJSONObject: jsonObj, options: .prettyPrinted)
            let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
            return jsonSortString
        }
        catch {
            print(error.localizedDescription)
        }
        
        return ""
    }
}

//MARK:- PickerView Methods
extension LinksViewController : UIPickerViewDelegate, UIPickerViewDataSource    {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if(pickerView.tag == 1000){
            return searchResultsArr.count
        }
        return 0
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView.tag == 1000{
            return (searchResultsArr[row] as! [String : String])["name"]
        }
        
        return ""
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int){
        if(pickerView.tag == 1000){
            if searchResultsArr.count > 0 {
                linksDataModel.manufacturer_id = (searchResultsArr[row] as! [String : String])["manufacturer_id"]!
                linksDataModel.manufacturer = (searchResultsArr[row] as! [String : String])["name"]!
                manufacturerVal.text = linksDataModel.manufacturer
            }
        }
    }
}

//MARK:- SaveCategories
extension LinksViewController : SaveCategories  {
    func saveCategoriesIDs(categoryId: [ProductCategoriesData]) {
        linksDataModel.product_categories = categoryId
        
        self.categoryCount.text = String(linksDataModel.product_categories.count)
    }
}
