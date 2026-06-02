//
//  SearchSuggestion.swift
//  Magento2MobikulNew
//
//  Created by Kunal Parsad on 08/08/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit
import FirebaseAnalytics

class SearchSuggestion: UIViewController, CategoryViewControllerHandlerDelegate,SuggestionProductClickHandlerDelegate,BrandViewControllerHandlerDelegate,RecentSearchDataDelegate {

    
    //MARK:- Outlets
    @IBOutlet weak var bottomTableView: UITableView!
    @IBOutlet var suggestionTableView: UITableView!
    @IBOutlet var suggestionTableViewHeight: NSLayoutConstraint!
    @IBOutlet var cancelButton: UIBarButtonItem!
    @IBOutlet weak var micBarBtn: UIBarButtonItem!
    
    //MARK:- Properties
    var searchActive:Bool = false
    var searchtext:String = ""
    let defaults = UserDefaults.standard
    var searchSuggestionViewModel:SearchSuggestionViewModel!
    var productName = ""
    var recentSearchData:NSArray = []
    var searchQuery:String = ""
    var isHome:Bool = false
    var cataegoriesCollectionModel = [Categories]()
    var productCollectionModel = [Products]()
    var brandProduct = [BrandProducts]()
    var categoryId:String = ""
    var categoryName:String = ""
    var categoryType:String = ""
    lazy   var searchBars:UISearchBar = UISearchBar(frame: CGRect(x: CGFloat(15), y: CGFloat(5), width: CGFloat(200), height: CGFloat(20)))
    var subCategory:NSArray = []
    var imageUrl:String = ""
    var productId:String = ""
    var subImage:String = ""
    
    //MARK:- View LifeCycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.setHidesBackButton(true, animated: false)
        navigationController?.isNavigationBarHidden = false
     //   self.title = "Search".localized
        searchBars.delegate = self
        searchBars.placeholder = NetworkManager.sharedInstance.language(key: "searchentirestore")
      
       searchBars.tintColor = UIColor.black
       searchBars.searchBarStyle = .minimal
         self.navigationItem.titleView = searchBars
        if let textfield = searchBars.value(forKey: "searchField") as? UITextField {
            textfield.textColor = UIColor(named: "MainColor")
            textfield.backgroundColor = UIColor.white
        }
        
        if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
            if languageCode == "ar" {
                searchBars.semanticContentAttribute = .forceRightToLeft
            }else {
                searchBars.semanticContentAttribute = .forceLeftToRight
            }
        }
        
        bottomTableView.keyboardDismissMode = .onDrag
        suggestionTableView.keyboardDismissMode = .onDrag
        self.searchSuggestionViewModel = SearchSuggestionViewModel(data:[])
        
        let paymentViewNavigationController = self.tabBarController?.viewControllers?[0]
        let nav1 = paymentViewNavigationController as! UINavigationController;
        let paymentMethodViewController = nav1.viewControllers[0] as! ViewController
        cataegoriesCollectionModel = paymentMethodViewController.homeViewModel.cataegoriesCollectionModel
        brandProduct = paymentMethodViewController.homeViewModel.brandProduct
        
        bottomTableView.register(UINib(nibName: "SearchCategoryCell", bundle: nil), forCellReuseIdentifier: "SearchCategoryCell")
        bottomTableView.register(UINib(nibName: "SuggestionProductCell", bundle: nil), forCellReuseIdentifier: "SuggestionProductCell")
        bottomTableView.register(UINib(nibName: "SearchBrandTableViewCell", bundle: nil), forCellReuseIdentifier: "SearchBrandTableViewCell")
        bottomTableView.register(UINib(nibName: "RecentSearchTableCell", bundle: nil), forCellReuseIdentifier: "RecentSearchTableCell")
        
        if defaults.object(forKey: "recentsearch") != nil{
            recentSearchData = defaults.object(forKey: "recentsearch") as! NSArray
        }
        bottomTableView.delegate = self
        bottomTableView.dataSource = self
        bottomTableView.reloadData()
        suggestionTableViewHeight.constant = 200
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
         
        suggestionTableView.separatorColor = UIColor.clear
        cancelButton.title = "cancel".localized
    }
    
    override func viewWillAppear(_ animated: Bool) {
        navigationController?.isNavigationBarHidden = false
        suggestionTableView.isHidden = true
        if defaults.object(forKey: "recentsearch") != nil{
            recentSearchData = defaults.object(forKey: "recentsearch") as! NSArray
            if recentSearchData.count > 0{
                self.bottomTableView.reloadData()
            }
        }
        self.view.isUserInteractionEnabled = true
        self.navigationItem.setHidesBackButton(true, animated: false)
       navigationItem.titleView = searchBars
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        navigationItem.titleView = nil
        self.navigationItem.setHidesBackButton(false, animated: false)
    }
    
    //MARK:- IBActions
    @IBAction func cameraClick(_ sender: UIBarButtonItem) {
        self.openCameraAction()
    }
    
    @IBAction func cancelSearcBar(_ sender: Any) {
        if isHome{
            navigationController?.popViewController(animated: true)
        }else{
            self.tabBarController!.selectedIndex = 0
        }
    }
    
    func micBarBtnClicked() {
        self.navigationController?.navigationBar.isHidden = false
        guard let view = storyboard?.instantiateViewController(withIdentifier: "SpeechRecognitionViewController") as? SpeechRecognitionViewController else { return }
        view.delegate = self
        view.title = "detectvoice".localized
        self.navigationController?.pushViewController(view, animated: true)
    }
    
    @objc func keyboardWillShow(_ notification: Notification) {
           if let keyboardFrame: NSValue = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue {
               let keyboardRectangle = keyboardFrame.cgRectValue
               let keyboardHeight = keyboardRectangle.height
               suggestionTableViewHeight.constant = SCREEN_HEIGHT - keyboardHeight - 120
           }
       }
    
    //MARK:- Network Calls
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        
        
        
        
        
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["search"] = searchtext;
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/searchSuggest",cuurentView:self){success,responseObject in
            if success == 1 {
                
                let dict = responseObject as! NSDictionary;
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool;
                    if fault == true{
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    }
                }else{
                    self.view.isUserInteractionEnabled = true
                    let resultDict : JSON = JSON(responseObject!)
                    if resultDict["error"].intValue == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        self.searchSuggestionViewModel = SearchSuggestionViewModel(data: JSON(responseObject as! NSDictionary))
                        self.doFurtherProcessingWithResult()
                        //MARK:- Analytic Event
                        Analytics.logEvent(AnalyticsEventScreenView,
                                           parameters: [AnalyticsParameterScreenName: "SearchSuggestion",
                                                        AnalyticsParameterScreenClass: "SearchSuggestion.class"])
                        Analytics.logEvent(AnalyticsEventSearch,
                                           parameters:[AnalyticsParameterItemName: self.searchtext])
                        Analytics.logEvent("SEARCH",
                                           parameters: [AnalyticsParameterItemName: self.searchtext])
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
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest,
                                                         apiname:"common/apiLogin",
                                                         cuurentView: self)
        {val,responseObject in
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
    
    func doFurtherProcessingWithResult(){
        if searchSuggestionViewModel.getSuggestedHints.count > 0{
            suggestionTableView.isHidden = false
           searchBars.isLoading = false
            suggestionTableView.delegate = self
            suggestionTableView.dataSource = self
            suggestionTableView.reloadData()
        }else{
            searchBars.isLoading = false
            suggestionTableView.isHidden = true;
            NetworkManager.sharedInstance.showStatusLineSuggestionBars(msg:"noproduct".localised)
        }
        
    }
    
    @objc func clearAllClick(sender: UIButton){
        let AC = UIAlertController(title: "warning".localized, message: "searchemptyinfo".localized, preferredStyle: .alert)
        let ok = UIAlertAction(title: "yes".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
            self.defaults.removeObject(forKey:"recentsearch")
            self.recentSearchData = []
            self.bottomTableView.reloadData()
            
        })
        let noBtn = UIAlertAction(title: "no".localized, style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
        })
        AC.addAction(ok)
        AC.addAction(noBtn)
        self.present(AC, animated: true, completion:nil)
    }

    func categoryProductClick(name:String,ID:String,isChild:Bool, thumbnail:String){
        categoryId = ID
        categoryName = name
        categoryType = ""
        subImage = thumbnail
        if isChild{
            self.performSegue(withIdentifier: "subcategory", sender: self);
        }else{
            self.performSegue(withIdentifier: "productcategory", sender: self);
        }
    }
    
    func productClick(name:String,image:String,id:String){
        self.imageUrl = image
        self.productName = name
        self.productId = id
        self.performSegue(withIdentifier: "catalogproduct", sender: self)
    }
    
    func brandProductClick(name:String,ID:String){
        categoryId = ID
        categoryName = name
        categoryType = "manufacture"
        self.performSegue(withIdentifier: "productcategory", sender: self);
    }
    
    func recentTextClick(data:String){
        categoryType = "search"
        categoryName = NetworkManager.sharedInstance.language(key: "searchresult")
        categoryId = ""
        searchQuery = data
        self.performSegue(withIdentifier:"productcategory" , sender: self)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "productcategory") {
            self.view.endEditing(true)
            let viewController:Productcategory = segue.destination as UIViewController as! Productcategory
            viewController.categoryId = categoryId
            viewController.categoryName = NetworkManager.sharedInstance.language(key: "searchresult")
            viewController.categoryType = self.categoryType;
            viewController.searchQuery = searchQuery;
        }else if (segue.identifier == "subcategory") {
            let viewController:SubCategory = segue.destination as UIViewController as! SubCategory
            viewController.subName = categoryName
            viewController.subId = categoryId
            viewController.subImage = subImage
            
        }else if (segue.identifier! == "catalogproduct") {
            let viewController:CatalogProduct = segue.destination as UIViewController as! CatalogProduct
            viewController.productImageUrl = self.imageUrl
            viewController.productId = self.productId
            viewController.productName = self.productName
            viewController.productPrice = ""
            viewController.sellerProfilePageRedirectCallBack = { [weak self] in
                #if HYPERLOCAL
                if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
                   status,
                   let vc = self?.storyboard?.instantiateViewController(withIdentifier: "SellerProfileController") as? SellerProfileController {
                    vc.sellerId = $0
                    vc.productId = $1
                    vc.alsoShowProductData = true
                    viewController.navigationController?.popViewController(animated: false)
                    self?.navigationController?.pushViewController(vc, animated: false)
                }
                #endif
            }
        }
    }
}

//MARK:- UISearchBar Methods


//MARK:- TableView Methods
extension SearchSuggestion: UITableViewDelegate, UITableViewDataSource {
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        if tableView == bottomTableView{
            return 4
        }else{
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if tableView == bottomTableView{
            if section == 0{
                if recentSearchData.count > 0{
                    return 1
                }else{
                    return 0
                }
            }else if section == 1{
                if cataegoriesCollectionModel.count > 0{
                    return 1
                }else{
                    return 0
                }
            }else if section == 2{
                if productCollectionModel.count > 0{
                    return 1
                }else{
                    return 0
                }
            }else if section == 3{
                if brandProduct.count > 0{
                    return 1
                }else{
                    return 0
                }
            }else{
                return  0
            }
        }else{
            return searchSuggestionViewModel.getSuggestedHints.count
        }
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForHeaderInSection section: Int) -> CGFloat {
        if section == 0{
            return 0
        }else{
            return 20
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == bottomTableView{
            if indexPath.section == 0{
                let cell:RecentSearchTableCell = tableView.dequeueReusableCell(withIdentifier: "RecentSearchTableCell") as! RecentSearchTableCell
                cell.recentSearchData = self.recentSearchData
                cell.clearButton.addTarget(self, action: #selector(clearAllClick(sender:)), for: .touchUpInside)
                cell.delegate = self
                cell.collectionView.reloadData()
                return cell
            }
            else if indexPath.section == 1{
                let cell:SearchCategoryCell = tableView.dequeueReusableCell(withIdentifier: "SearchCategoryCell") as! SearchCategoryCell
                cell.featureCategoryCollectionModel = cataegoriesCollectionModel
                cell.delegate = self
                cell.collectionView.reloadData()
                return cell
            }else if indexPath.section == 2 {
                let cell:SuggestionProductCell = tableView.dequeueReusableCell(withIdentifier: "SuggestionProductCell") as! SuggestionProductCell
                cell.productCollectionModel = self.productCollectionModel
                cell.delegate = self
                cell.collectionView.reloadData()
                return cell
            }else{
                let cell:SearchBrandTableViewCell = tableView.dequeueReusableCell(withIdentifier: "SearchBrandTableViewCell") as! SearchBrandTableViewCell
                cell.brandCollectionModel = self.brandProduct
                cell.delegate = self
                cell.collectionView.reloadData()
                return cell
            }
        } else {
            
            let cell: UITableViewCell = UITableViewCell(style: .subtitle, reuseIdentifier: "cell")

            cell.textLabel?.font = UIFont(name: "URWDINArabic-Regular", size: 14)
            cell.detailTextLabel?.font = UIFont(name: BOLDFONT, size: 12)

            // Safely access the suggested hints array
            let suggestedHints = searchSuggestionViewModel.getSuggestedHints
            if indexPath.row < suggestedHints.count {
                let suggestion = suggestedHints[indexPath.row]
                cell.detailTextLabel?.text = suggestion.label
                cell.detailTextLabel?.halfTextColorChange(fullText: suggestion.label, changeText: searchtext)
            } else {
                // Provide a default value or handle the case where the index is out of bounds
                cell.detailTextLabel?.text = "No suggestion available"
            }

            cell.accessoryType = .disclosureIndicator

            if #available(iOS 13.0, *) {
                cell.detailTextLabel?.textColor = .black
            } else {
                cell.detailTextLabel?.textColor = .black
            }

            cell.backgroundColor = UIColor.white.withAlphaComponent(1)

            return cell

        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat{
        return 20
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        
        if tableView == bottomTableView{
            if indexPath.section == 0{
                return 140
            }
            else if indexPath.section == 1{
                return 60
            }else if indexPath.section == 2{
                return  SCREEN_WIDTH/2 + 110
            }else{
                return 110
            }
        }else{
            return 60;
        }
    }
    
    
   
   
    func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        if let header = view as? UITableViewHeaderFooterView {
            if let text = header.textLabel {
                text.font = UIFont(name: "URWDINArabic-Regular" , size: 16 )
             
            }
           
        }
    }
    
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        
        if tableView == bottomTableView{
            
            if section == 1{
                return "categories".localized
                
            }else if section == 2{
                if productCollectionModel.count > 0{
                    return "newproduct".localized
                }else{
                    return ""
                }
            }else if section == 3{
                if brandProduct.count > 0{
                    return "popularbrand".localized
                }else{
                    return ""
                }
            }else{
                return ""
            }
        }
        else{
            if searchSuggestionViewModel.getSuggestedHints.count > 0{
                return "searchresult".localized
            }else{
                return ""
            }
        }
        
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if tableView == suggestionTableView{
            self.productName = searchSuggestionViewModel.getSuggestedHints[indexPath.row].label
            self.productId = searchSuggestionViewModel.getSuggestedHints[indexPath.row].productID
            self.performSegue(withIdentifier: "catalogproduct", sender: self)
        }
    }
}

extension SearchSuggestion: SuggestionDataHandlerDelegate {
    
    func openCameraAction() {
        let alert = UIAlertController(title: "chooseaction".localized, message: nil, preferredStyle: .actionSheet)
        let VoiceDetection = UIAlertAction(title: "detectvoice".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
            self.micBarBtnClicked()
            
        })
        let TextDetection = UIAlertAction(title: "detecttext".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
            self.navigationController?.navigationBar.isHidden = false
            let storyboardRef = UIStoryboard(name: "Main", bundle: nil)
            let view = storyboardRef.instantiateViewController(withIdentifier: "DetectorViewController") as! DetectorViewController
            view.detectorType = .text
            view.delegate = self
            view.title = "detecttext".localized
            self.navigationController?.pushViewController(view, animated: true)
            
        })
        let ImageDetection = UIAlertAction(title: "detectimage".localized, style: .default, handler: {(_ action: UIAlertAction) -> Void in
            self.navigationController?.navigationBar.isHidden = false
            let storyboardRef = UIStoryboard(name: "Main", bundle: nil)
            let view = storyboardRef.instantiateViewController(withIdentifier: "DetectorViewController") as! DetectorViewController
            view.detectorType = .image
            view.delegate = self
            view.title = "detectimage".localized
            self.navigationController?.pushViewController(view, animated: true)
        })
        alert.addAction(VoiceDetection)
        alert.addAction(TextDetection)
        alert.addAction(ImageDetection)
        let cancel = UIAlertAction(title: "cancel".localized, style: .cancel, handler: {(_ action: UIAlertAction) -> Void in })
        alert.addAction(cancel)
        alert.popoverPresentationController?.sourceView = self.view
        alert.popoverPresentationController?.sourceRect = CGRect(x: self.view.bounds.size.width - 110, y: 64, width: 1.0, height: 1.0)
        self.present(alert, animated: true, completion: nil)
    }
    
    func doSearchAction() {
        
    }
    
    func notificationAction() {
        
    }
    
    func suggestedData(data: String) {
        self.navigationController?.navigationBar.isHidden = false
        searchtext = data
        NetworkManager.sharedInstance.removePreviousNetworkCall()
        self.searchBars.text = data
       self.searchBars.isLoading = true
        callingHttppApi()
    }
}
