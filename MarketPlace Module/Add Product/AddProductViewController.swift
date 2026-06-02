//
//  AddProductViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 17/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class AddProductViewController: UIViewController {
    
    @IBOutlet var addProductCollView: UICollectionView!
    
    var productId : String = ""
    fileprivate let addProductViewModelobj = AddProductViewModel()
    var apiname : ApiName = .getMenus
    let defaults = UserDefaults.standard
    var dataSaved = false
    var indexCollection = AddProductViewModel.IndexCollection()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setNavigationLayoutItems()
        
        if productId == ""  {
            self.navigationItem.title = "addproduct".localised
        }else{
            self.navigationItem.title = "editproduct".localised
        }
        
        self.navigationController?.isNavigationBarHidden = false
        
        addProductCollView.register(AddProductCollectionCell.nib, forCellWithReuseIdentifier: AddProductCollectionCell.identifier)
        
        addProductViewModelobj.delegate = self
        
        addProductCollView.delegate = addProductViewModelobj
        addProductCollView.dataSource = addProductViewModelobj
        
        apiname = .getMenus
        callingHttppApi()
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        guard indexCollection.count > 0 else {
            return
        }
        indexCollection.allElements.forEach({
            if $0 != -1 {
                if let cell = addProductCollView.cellForItem(at: IndexPath(row: $0, section: 0)) as? AddProductCollectionCell {
                    cell.isRequried = false
                }
            }
        })
        indexCollection.removeAll()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationItem.backBarButtonItem = UIBarButtonItem(title: " ", style: .plain, target: nil, action: nil)
    }
    
    
    //MARK:- setNavigationLayoutItems
    func setNavigationLayoutItems() {
        
        self.navigationItem.hidesBackButton = true
        let newBackButton = UIBarButtonItem(title: "back".localised, style: UIBarButtonItem.Style.done, target: self, action: #selector(back(sender:)))
        self.navigationItem.leftBarButtonItem = newBackButton
        self.navigationItem.hidesBackButton = true
        let saveButton = UIBarButtonItem(title: "save".localised, style: UIBarButtonItem.Style.done, target: self, action: #selector(saveBtnClicked(sender:)))
        self.navigationItem.rightBarButtonItem = saveButton
    }
    
    
    //MARK:- Back Btn
    @objc func back(sender: UIBarButtonItem) {
        
        if productId == "" && !dataSaved {
            let AC = UIAlertController(title: "warning".localised, message: "yourdatawillbelossedpleasesaveitfirst".localised, preferredStyle: .alert)
            let okBtn = UIAlertAction(title: "ok".localised, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                self.navigationController?.popViewController(animated: true)
            })
            let cancelBtn = UIAlertAction(title: "cancel".localised, style: .cancel, handler: nil)
            AC.addAction(cancelBtn)
            AC.addAction(okBtn)
            self.present(AC, animated: true, completion: nil)
        }else{
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    //MARK:- Save Whole Data
    @objc func saveBtnClicked(sender: UIBarButtonItem)   {
        apiname = .saveWholeData
        callingHttppApi()
    }
    
    //MARK:- Call API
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
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        
        let sessionId = self.defaults.object(forKey:"wk_token")
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId
        
        switch apiname {
        case .getMenus:
            NetworkManager.sharedInstance.callingHttpRequest(params: requstParams,
                                                             apiname: "marketplace/getProductTabs",
                                                             cuurentView: self)
            {success,responseObject in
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
                            self.addProductViewModelobj.getData(jsonData: JSON(dict), completion: { [weak self] (data: Bool) in
                                if data {
                                    self?.addProductCollView.delegate = self?.addProductViewModelobj
                                    self?.addProductCollView.dataSource = self?.addProductViewModelobj
                                    self?.addProductCollView.reloadData()
                                }
                            })
                        }
                    }
                }else if success == 2{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        case .saveWholeData:
            
            requstParams["product_id"] = productId
            
            NetworkManager.sharedInstance.callingHttpRequest(params: requstParams,
                                                             apiname: "marketplace/addProduct",
                                                             cuurentView: self)
            {success,responseObject in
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
                            NetworkManager.sharedInstance.showInfoSnackBar(msg: resultDict["message"].stringValue)
                            self.addProductViewModelobj.getErroData(jsonData: resultDict) { [weak self] (data: Bool) in
                                if data {
                                    self?.addRequiredIcon((self?.addProductCollView) ?? nil)
                                }
                            }
                        }else{
                            NetworkManager.sharedInstance.dismissLoader()
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg:resultDict["message"].stringValue)
                            self.dataSaved = true
                            self.navigationController?.popViewController(animated: true)
                        }
                    }
                }else if success == 2{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        default:
            print("Wrong call")
        }
    }
    
    //MARK:- Adding Required Error
    private func addRequiredIcon(_ collectionView: UICollectionView?) {
        
        guard let collectionView = collectionView, let model = self.addProductViewModelobj.addProductError else { return }
        
        var requiredIndex = [Int]()
        var notRequiredIndex = [Int]()
        if model.data {
            requiredIndex.append(self.addProductViewModelobj.managingIndex[ProductsMenu.data.rawValue] ?? 0)
        }else {
            notRequiredIndex.append(self.addProductViewModelobj.managingIndex[ProductsMenu.data.rawValue] ?? 0)
        }
        if model.general {
            requiredIndex.append(self.addProductViewModelobj.managingIndex[ProductsMenu.general.rawValue] ?? 0)
        }else {
            notRequiredIndex.append(self.addProductViewModelobj.managingIndex[ProductsMenu.general.rawValue] ?? 0)
        }
        if model.links {
            requiredIndex.append(self.addProductViewModelobj.managingIndex[ProductsMenu.links.rawValue] ?? 0)
        }else {
            notRequiredIndex.append(self.addProductViewModelobj.managingIndex[ProductsMenu.links.rawValue] ?? 0)
        }
        if notRequiredIndex.count > 0 {
            notRequiredIndex.forEach({
                if let cell = collectionView.cellForItem(at: IndexPath(row: $0, section: 0)) as? AddProductCollectionCell {
                    cell.isRequried = false
                }
            })
        }
        guard requiredIndex.count > 0 else { return }
        requiredIndex.forEach {
            if let cell = collectionView.cellForItem(at: IndexPath(row: $0, section: 0)) as? AddProductCollectionCell {
                cell.isRequried = true
            }
        }
    }
}

//MARK:- Delegation
extension AddProductViewController: MoveController  {
    
    func moveController(id: String, name: String, dict: [String : Any], jsonData: JSON, index: Int, controller: AllControllers) {
        if controller == AllControllers.generalFormViewController {
            let storyboard = UIStoryboard(name: "AddProduct", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "GeneralFormViewController") as! GeneralFormViewController
            vc.productId = productId
            vc.indexCollection = self.indexCollection
            vc.index = self.addProductViewModelobj.managingIndex[ProductsMenu.general.rawValue]!
            self.navigationController?.pushViewController(vc, animated: true)
            
        } else if controller == AllControllers.dataFormViewController {
            let storyboard = UIStoryboard(name: "AddProduct", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "DataFormViewController") as! DataFormViewController
            vc.productId = productId
            vc.indexCollection = self.indexCollection
            vc.index = self.addProductViewModelobj.managingIndex[ProductsMenu.data.rawValue]!
            self.navigationController?.pushViewController(vc, animated: true)
            
        } else if controller == AllControllers.linksViewController    {
            let storyboard = UIStoryboard(name: "AddProduct", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "LinksViewController") as! LinksViewController
            vc.productId = productId
            
            vc.indexCollection = self.indexCollection
            vc.index = self.addProductViewModelobj.managingIndex[ProductsMenu.links.rawValue]!
            self.navigationController?.pushViewController(vc, animated: true)
            
        } else if controller == AllControllers.attributesFormViewController    {
            let storyboard = UIStoryboard(name: "AddProduct", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "AttributesFormViewController") as! AttributesFormViewController
            vc.productId = productId
            self.navigationController?.pushViewController(vc, animated: true)
            
        } else if controller == AllControllers.discountListViewController    {
            let storyboard = UIStoryboard(name: "AddProduct", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "DiscountListViewController") as! DiscountListViewController
            vc.productId = productId
            self.navigationController?.pushViewController(vc, animated: true)
            
        } else if controller == AllControllers.imagesViewController    {
            let storyboard = UIStoryboard(name: "AddProduct", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "ImagesViewController") as! ImagesViewController
            vc.productId = productId
            self.navigationController?.pushViewController(vc, animated: true)
            
        } else if controller == AllControllers.specialViewController    {
            let storyboard = UIStoryboard(name: "AddProduct", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "SpecialViewController") as! SpecialViewController
            vc.productId = productId
            self.navigationController?.pushViewController(vc, animated: true)
            
        } else if controller == AllControllers.optionsViewController    {
            let storyboard = UIStoryboard(name: "AddProduct", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "OptionsViewController") as! OptionsViewController
            vc.productId = productId
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}
