//
//  ProductListViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 18/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class ProductListViewController: UIViewController {
    
    @IBOutlet weak var productListTblView: UITableView!
    var defaults = UserDefaults.standard
    var pageno : Int = 0
    var productListArr = [ProductListDataModel]()
    var total = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationItem.title = "productlist".localised
        self.navigationController?.isNavigationBarHidden = false
        
        productListTblView.rowHeight = UITableView.automaticDimension
        productListTblView.estimatedRowHeight = 200
        
        productListTblView.register(ProductListTableViewCell.nib, forCellReuseIdentifier: ProductListTableViewCell.identifier)
        
        pageno = 1
        callingHttppApi()
        
        // Do any additional setup after loading the view.
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(true)
        navigationItem.backBarButtonItem = UIBarButtonItem(title: " ", style: .plain, target: nil, action: nil)
    }
    
    //MARK:- @IBAction
    @IBAction func deleteBtnClicked(_ sender: UIButton)   {
        let AC = UIAlertController(title: "delete".localised, message: "areyousureyouwanttodeletetheproduct".localised, preferredStyle: .alert)
        let okBtn = UIAlertAction(title: "ok".localised, style: .default, handler: {(_ action: UIAlertAction) -> Void in
            self.callingExtraHttpApi(product_id: self.productListArr[sender.tag].product_id, index: sender.tag)
        })
        let cancelBtn = UIAlertAction(title: "cancel".localised, style: .cancel, handler: nil)
        AC.addAction(cancelBtn)
        AC.addAction(okBtn)
        self.present(AC, animated: true, completion: nil)
    }
    
    @IBAction func editBtnClicked(_ sender: UIButton)   {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddProductViewController") as! AddProductViewController
        vc.productId = productListArr[sender.tag].product_id
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

extension ProductListViewController : UITableViewDelegate, UITableViewDataSource    {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if self.productListArr.count > 0{
           self.productListTblView.backgroundView = nil
           return productListArr.count
        }else{
            let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: productListTblView.bounds.size.width, height: productListTblView.bounds.size.height))
            messageLabel.text = NetworkManager.sharedInstance.language(key: "noproduct")
            messageLabel.textColor = UIColor.black
            messageLabel.numberOfLines = 0;
            messageLabel.textAlignment = .center;
            messageLabel.font = UIFont(name: REGULARFONT, size: 15)
            messageLabel.sizeToFit()
            self.productListTblView.backgroundView = messageLabel;
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: ProductListTableViewCell.identifier, for: indexPath) as! ProductListTableViewCell
        cell.editBtn.tag = indexPath.row
        cell.deleteBtn.tag = indexPath.row
        cell.productImg.tag = indexPath.row
        cell.editBtn.addTarget(self, action: #selector(editBtnClicked(_:)), for: .touchUpInside)
        cell.deleteBtn.addTarget(self, action: #selector(deleteBtnClicked(_:)), for: .touchUpInside)
        cell.productListDataModel = productListArr[indexPath.row]
        if productListArr.count < total && indexPath.row == self.productListArr.count - 1 {
            pagination()
        }
        let tapGust = UITapGestureRecognizer(target: self, action: #selector(openProduct))
        tapGust.numberOfTapsRequired = 1
        cell.productImg.isUserInteractionEnabled = true
        cell.productImg.addGestureRecognizer(tapGust)
        
        return cell
    }
    
    func pagination()  {
        pageno += 1
        callingHttppApi()
    }
    
    @objc func openProduct(_ recognizer: UITapGestureRecognizer) {
        if let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "catalogproduct") as? CatalogProduct {
            vc.productImageUrl = productListArr[(recognizer.view?.tag)!].thumb
            vc.productId = productListArr[(recognizer.view?.tag)!].product_id
            vc.productName = productListArr[(recognizer.view?.tag)!].name
            vc.productPrice = productListArr[(recognizer.view?.tag)!].price
            vc.sellerProfilePageRedirectCallBack = { [weak self] in
                #if HYPERLOCAL
                if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
                   status,
                   let vc1 = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "SellerProfileController") as? SellerProfileController {
                    vc1.sellerId = $0
                    vc1.productId = $1
                    vc1.alsoShowProductData = true
                    vc.navigationController?.popViewController(animated: false)
                    self?.navigationController?.pushViewController(vc1, animated: false)
                }
                #endif
            }
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

//MARK:- API Call
extension ProductListViewController {
    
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
        self.view.endEditing(true)
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader(lotti: false )
        
        let sessionId = self.defaults.object(forKey:"wk_token")
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId
        requstParams["page"] = String(pageno)
        requstParams["limit"] = "10"
        requstParams["width"] = SCREEN_WIDTH
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/productList", cuurentView: self){success,responseObject in
            if success == 1 {
                self.view.isUserInteractionEnabled = true
                let dict = responseObject as! NSDictionary;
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
                    if resultDict["error"].number == 1{
                        NetworkManager.sharedInstance.dismissLoader()
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        NetworkManager.sharedInstance.dismissLoader()
                        
                        if self.pageno == 0  {
                            self.productListArr.removeAll()
                        }
                        
                        var arrData = [ProductListDataModel]()
                        
                        if let data = resultDict["products"].arrayObject    {
                            arrData = data.map({(val) -> ProductListDataModel in
                                return ProductListDataModel(data: JSON(val))
                            })
                        }
                        
                        self.productListArr += arrData
                        
                        self.total = resultDict["total"].intValue
                        
                        self.productListTblView.reloadData()
                    }
                }
            }else if success == 2{
                self.view.isUserInteractionEnabled = true
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
            
        }
    }
    
    func callingExtraHttpApi(product_id: String,index : Int)  {
        self.view.endEditing(true)
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        
        let sessionId = self.defaults.object(forKey:"wk_token")
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId
        requstParams["width"] = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
        requstParams["product_id"] = product_id
        requstParams["limit"] = "10"
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/deleteProduct", cuurentView: self){success,responseObject in
            if success == 1 {
                self.view.isUserInteractionEnabled = true
                let dict = responseObject as! NSDictionary;
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool
                    
                    if fault == true{
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingExtraHttpApi(product_id: product_id, index: index)
                        }
                    }
                }else{
                   
                    let resultDict : JSON = JSON(responseObject!)
                    if resultDict["error"].number == 1{
                        NetworkManager.sharedInstance.dismissLoader()
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        NetworkManager.sharedInstance.dismissLoader()
                        NetworkManager.sharedInstance.showSuccessSnackBar(msg:resultDict["message"].stringValue)
                        
                        self.productListArr.remove(at: index)
                        
                        self.productListTblView.reloadData()
                    }
                }
            }else if success == 2{
                self.view.isUserInteractionEnabled = true
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
            
        }
    }
}
