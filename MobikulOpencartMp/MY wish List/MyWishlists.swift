//
//  MyWishlists.swift
//  OpenCartApplication
//
//  Created by shobhit on 24/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit
import FirebaseAnalytics

class MyWishlists: UIViewController {
    
    @IBOutlet weak var wishlistsTableView: UITableView!
    
    let defaults = UserDefaults.standard
    var myWishlistsViewModel:MyWishlistsViewModel!
    var productId:String = ""
    var whichApiToProcess:String = ""
    var productName:String!
    var productPrice:String!
    var imageUrl:String!
    lazy var refreshControl: UIRefreshControl = {
        let refreshControl = UIRefreshControl()
        refreshControl.tintColor = Colors.ACCENT_COLOR
        let attributes = [NSAttributedString.Key.foregroundColor: Colors.ACCENT_COLOR]
        let attributedTitle = NSAttributedString(string: "pulltorefresh".localized, attributes: attributes)
        refreshControl.attributedTitle = attributedTitle
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: .valueChanged)
        return refreshControl
    }()
    lazy var emptyView: EmptyNewAddressView = {
        let view = EmptyNewAddressView(frame: self.view.frame);
        view.emptyImages.image = UIImage(named: "empty_wishlist")!
        view.addressButton.setTitle("gotohome".localized, for: .normal)
        view.labelMessage.text = "emptywishlist".localized
        view.addressButton.addTarget(self, action: #selector(browseCategory(sender:)), for: .touchUpInside)
        self.view.addSubview(view)
        return view
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationController?.isNavigationBarHidden = false
        title = "mywishlist".localized
        
        wishlistsTableView.refreshControl = refreshControl
        whichApiToProcess = ""
        self.wishlistsTableView.separatorStyle = .none
//        callingHttppApi()
        emptyView.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        callingHttppApi()
    }
    
    @objc
    func browseCategory(sender: UIButton){
        self.tabBarController!.selectedIndex = 0
    }
    
    //MARK:- Pull to refresh
    @objc func refresh(_ refreshControl: UIRefreshControl) {
        self.refreshControl.endRefreshing()
        whichApiToProcess = ""
        callingHttppApi()
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "mywistlisttoproduct") {
            let viewController:CatalogProduct = segue.destination as UIViewController as! CatalogProduct
            viewController.productImageUrl = imageUrl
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
    
    func callingHttppApi() {
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader(lotti: false )
        
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        if whichApiToProcess == "delete"{
            requstParams["product_id"] = productId;
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/removeFromWishlist", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if let errorKey = dict.object(forKey: "fault") as? Bool,
                       errorKey {
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    } else {
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        if dict.object(forKey: "error") as! Int == 0{
                            self.whichApiToProcess = ""
                            self.callingHttppApi()
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
            
        } else if whichApiToProcess == "addtocart" {
            requstParams["product_id"] = productId;
            requstParams["quantity"] = "1"
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/addToCart", cuurentView: self){success,responseObject in
                
                if success == 1 {
                    
                    let dict = responseObject as! NSDictionary;
                    if let errorKey = dict.object(forKey: "fault") as? Bool,
                       errorKey {
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    } else {
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        if dict.object(forKey: "error") as! Int == 0{
                            Analytics.logEvent(AnalyticsEventAddToCart,
                                               parameters:[AnalyticsParameterItemName: self.productName ?? "",
                                                           AnalyticsParameterItemID: self.productId])
                            Analytics.logEvent("ADD_TO_CART",
                                               parameters:[AnalyticsParameterItemName: self.productName ?? "",
                                                           AnalyticsParameterItemID: self.productId])
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                            let data = dict.object(forKey: "total") as! String
                            self.tabBarController!.tabBar.items?[3].badgeValue = data.components(separatedBy: " ")[0]
                            
                        }else{
                            NetworkManager.sharedInstance.showErrorMessage(view: self, message:dict.object(forKey: "message") as! String)
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
            
        } else {
            let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
            requstParams["width"] = width
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/getWishlist", cuurentView: self){success,responseObject in
                if success == 1 {
                    
                    let dict = responseObject as! NSDictionary;
                    if let errorKey = dict.object(forKey: "fault") as? Bool,
                       errorKey {
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    } else {
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        
                        let resultDict : JSON = JSON(responseObject!)
                        if resultDict["error"].number == 1{
                            self.myWishlistsViewModel = MyWishlistsViewModel(data: JSON(responseObject as! NSDictionary))
                            self.doFurtherProcessingWithResult()
                            NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                        }else{
                            self.myWishlistsViewModel = MyWishlistsViewModel(data: JSON(responseObject as! NSDictionary))
                            self.doFurtherProcessingWithResult()
                        }
                        
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
        }
        
    }
    
    func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func doFurtherProcessingWithResult() {
        DispatchQueue.main.async {
            if self.myWishlistsViewModel.getWishlistsData.count > 0 {
                self.wishlistsTableView.delegate = self
                self.wishlistsTableView.dataSource = self
                self.wishlistsTableView.reloadData()
                self.wishlistsTableView.isHidden = false
                self.emptyView.isHidden = true
            } else {
                self.wishlistsTableView.isHidden = true
                self.emptyView.isHidden = false
            }
        }
    }
}

extension MyWishlists: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    
    func tableView(_ tableView: UITableView, editActionsForRowAt indexPath: IndexPath) -> [UITableViewRowAction]? {
        let addToCart = UITableViewRowAction(style: .normal, title: "addtocart".localized) { action, index in
            self.productId = self.myWishlistsViewModel.getWishlistsData[indexPath.row].productId
            self.productName = self.myWishlistsViewModel.getWishlistsData[indexPath.row].name
            if self.myWishlistsViewModel.getWishlistsData[indexPath.row].hasOption == 1{
                self.productPrice = self.myWishlistsViewModel.getWishlistsData[indexPath.row].price
                self.imageUrl = self.myWishlistsViewModel.getWishlistsData[indexPath.row].imageUrl
                self.performSegue(withIdentifier: "mywistlisttoproduct", sender: self)
            }else{
                self.whichApiToProcess = "addtocart";
                self.callingHttppApi()
            }
            
        }
        addToCart.backgroundColor = Colors.SELECTION_COLOR
        
        let delete = UITableViewRowAction(style: .normal, title: "delete".localized) { action, index in
            self.productId = self.myWishlistsViewModel.getWishlistsData[indexPath.row].productId
            
            let AC = UIAlertController(title: "message".localized, message: "cartemtyinfo".localized, preferredStyle: .alert)
            let okBtn = UIAlertAction(title: "ok".localized, style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
                self.whichApiToProcess = "delete";
                self.callingHttppApi()
            })
            let noBtn = UIAlertAction(title: "cancel".localized, style: .cancel, handler:nil)
            
            AC.addAction(okBtn)
            AC.addAction(noBtn)
            self.present(AC, animated: true, completion: nil)
        }
        delete.backgroundColor = .systemRed

        return [delete,addToCart]
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.myWishlistsViewModel.getWishlistsData.count;
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "wishlistsCell", for: indexPath) as! WishlistsTableViewCell
        
        cell.productNameLbl.text = self.myWishlistsViewModel.getWishlistsData[indexPath.row].name
        cell.productPriceLbl.text = self.myWishlistsViewModel.getWishlistsData[indexPath.row].price
        cell.stockAvailabilityLbl.text = self.myWishlistsViewModel.getWishlistsData[indexPath.row].stockAvailability
        let imgUrl : String = self.myWishlistsViewModel.getWishlistsData[indexPath.row].imageUrl
        cell.productImageView.image = UIImage(named: "ic_placeholder")
        cell.productImageView.loadImageFrom(url:imgUrl , dominantColor: "ffffff")
        
        if self.myWishlistsViewModel.getWishlistsData[indexPath.row].specialPrice != 0  && (self.myWishlistsViewModel.getWishlistsData[indexPath.row].specialPrice) > 0{
            cell.specialPriceLbl.isHidden = false 
            cell.productPriceLbl.text =  self.myWishlistsViewModel.getWishlistsData[indexPath.row].formatted_special
            let attributeString = NSMutableAttributedString(string: self.myWishlistsViewModel.getWishlistsData[indexPath.row].price)
            attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
            cell.specialPriceLbl.attributedText = attributeString
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        productId = self.myWishlistsViewModel.getWishlistsData[indexPath.row].productId
        productName = self.myWishlistsViewModel.getWishlistsData[indexPath.row].name
        productPrice = self.myWishlistsViewModel.getWishlistsData[indexPath.row].price
        imageUrl = self.myWishlistsViewModel.getWishlistsData[indexPath.row].imageUrl
        self.performSegue(withIdentifier: "mywistlisttoproduct", sender: self)
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat{
        return 180
    }
}
