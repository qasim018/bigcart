//
//  Sell.swift
//  OpenCartApplication
//
//  Created by shobhit on 30/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class Sell: UIViewController, UITableViewDelegate, UITableViewDataSource {
   
    @IBOutlet weak var sellTableView: UITableView!
    
    let defaults = UserDefaults.standard;
    var sellViewModel:SellViewModel!
    var sellerId:String!
    var sellerName:String!
    var productId:String!
    var productName:String!
    var productPrice:String!
    var imageUrl:String!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.isNavigationBarHidden = false
        self.title = "sell".localized
        sellTableView.register(UINib(nibName: "SellersTableViewCell", bundle: nil), forCellReuseIdentifier: "sellerCell")
        sellTableView.register(UINib(nibName: "LatestProductsTableViewCell", bundle: nil), forCellReuseIdentifier: "latestProductCell")
        sellTableView.register(UINib(nibName: "HeadingSellCell", bundle: nil), forCellReuseIdentifier: "HeadingSellCell")
        sellTableView.rowHeight = UITableView.automaticDimension
        self.sellTableView.estimatedRowHeight = 50
        sellTableView.separatorColor = UIColor.clear
        if #available(iOS 14.0, *) {
               var bgConfig = UIBackgroundConfiguration.listPlainCell()
               bgConfig.backgroundColor = UIColor.clear
               UITableViewHeaderFooterView.appearance().backgroundConfiguration = bgConfig
               //For cell use: UITableViewCell.appearance().backgroundConfiguration = bgConfig
           }
        callingHttppApi()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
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
                self.defaults.synchronize()
                self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest()
            }
        }
    }
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader(lotti: false )
        let sessionId = self.defaults.object(forKey:"wk_token");
        let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["width"] = width
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/getSellData", cuurentView: self){success,responseObject in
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
                    if resultDict["error"].number == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        self.sellViewModel = SellViewModel(data: JSON(responseObject as! NSDictionary))
                        
                        self.doFurtherProcessingWithResult()
                    }
                    NetworkManager.sharedInstance.dismissLoader()
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
            }
        }
    }
    
    func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func doFurtherProcessingWithResult(){
        DispatchQueue.main.async {
            self.sellTableView.delegate = self
            self.sellTableView.dataSource = self
            self.sellTableView.reloadData()
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier == "sellerprofile"){
            let viewController:SellerProfileController = segue.destination as! SellerProfileController
            viewController.sellerId = sellerId
            viewController.sellerName = sellerName
        }else if (segue.identifier! == "goToCatalogProduct") {
            let viewController:CatalogProduct = segue.destination as UIViewController as! CatalogProduct
            viewController.productImageUrl = self.imageUrl
            viewController.productId = self.productId
            viewController.productName = self.productName
            viewController.productPrice = self.productPrice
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

    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        let cell:HeadingSellCell = tableView.dequeueReusableCell(withIdentifier: "HeadingSellCell") as! HeadingSellCell
        if section == 0 {
            cell.name.text = NetworkManager.sharedInstance.language(key: "longtimeseller")
        }else{
            cell.name.text = NetworkManager .sharedInstance.language(key: "latestproducts")
        }
        
        cell.viewAllButton.tag = section
        cell.viewAllButton.addTarget(self, action: #selector(viewAll(sender:)), for: .touchUpInside)
 
      
        return cell
    }
    
    
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 50
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if section == 0 {
            return self.sellViewModel.getPartnerData.count
        }else{
            return self.sellViewModel.getLatestProductsData.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell:SellersTableViewCell = tableView.dequeueReusableCell(withIdentifier: "sellerCell") as! SellersTableViewCell
            
            cell.nameLbl.text = self.sellViewModel.getPartnerData[indexPath.row].name
            cell.countryLbl.text = "from".localized+" : "+self.sellViewModel.getPartnerData[indexPath.row].countryName
            cell.totalProductsLbl.text = "totalproduct".localized + self.sellViewModel.getPartnerData[indexPath.row].totalProduct
            cell.sellerImgView.image = UIImage(named: "ic_placeholder")
            cell.sellerImgView.loadImageFrom(url:self.sellViewModel.getPartnerData[indexPath.row].imageURl , dominantColor: "fffff")
            return cell
        }else{
            let cell:LatestProductsTableViewCell = tableView.dequeueReusableCell(withIdentifier: "latestProductCell") as! LatestProductsTableViewCell
            
            cell.productNameLbl.text = self.sellViewModel.getLatestProductsData[indexPath.row].productName
            cell.priceLbl.text = self.sellViewModel.getLatestProductsData[indexPath.row].productprice
            cell.taxLbl.text = "tax".localized+" : " + self.sellViewModel.getLatestProductsData[indexPath.row].tax
            cell.countryLbl.text = "from".localized+" : " + self.sellViewModel.getLatestProductsData[indexPath.row].countryName
            cell.sellerNameLbl.text = "seller".localized+" : " + self.sellViewModel.getLatestProductsData[indexPath.row].sellerName
            cell.sellerImgView.image = UIImage(named: "ic_placeholder")
            cell.productImgView.loadImageFrom(url:self.sellViewModel.getLatestProductsData[indexPath.row].imageUrl , dominantColor: "fffff")
            cell.sellerImgView.loadImageFrom(url:self.sellViewModel.getLatestProductsData[indexPath.row].sellerIcon , dominantColor: "fffff")
            
            
            cell.specialPrice.isHidden = true
            cell.specialPrice.text = ""
            if self.sellViewModel.getLatestProductsData[indexPath.row].specialPrice != 0  && (self.sellViewModel.getLatestProductsData[indexPath.row].specialPrice) > 0{
                cell.specialPrice.isHidden = false;
                cell.priceLbl.text =  self.sellViewModel.getLatestProductsData[indexPath.row].formatted_special
                let attributeString = NSMutableAttributedString(string: self.sellViewModel.getLatestProductsData[indexPath.row].productprice)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
                cell.specialPrice.attributedText = attributeString
            }
            
            
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            sellerId = self.sellViewModel.getPartnerData[indexPath.row].customerId
            sellerName = self.sellViewModel.getPartnerData[indexPath.row].name
            self.performSegue(withIdentifier: "sellerprofile", sender: self)
        }else if indexPath.section == 1{
            productId = self.sellViewModel.getLatestProductsData[indexPath.row].productId
            productName = self.sellViewModel.getLatestProductsData[indexPath.row].productName
            productPrice = self.sellViewModel.getLatestProductsData[indexPath.row].productprice
            imageUrl = self.sellViewModel.getLatestProductsData[indexPath.row].imageUrl
            self.performSegue(withIdentifier: "goToCatalogProduct", sender: self)
        }
    }
    
    
    @objc func viewAll(sender: UIButton){
        print("hello iam here presing view all 🥳 🖐️")
        if sender.tag == 0{
            let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "ViewAllSellerController") as? ViewAllSellerController
            self.navigationController?.pushViewController(vc!, animated: true)
        }else if sender.tag == 1{
            let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "ViewAllLatestProductController") as? ViewAllLatestProductController
            self.navigationController?.pushViewController(vc!, animated: true)
        }
        
        
    }
}
