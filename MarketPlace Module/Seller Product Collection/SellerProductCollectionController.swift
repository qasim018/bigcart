//
/**
 DondoloMarket
 @Category Webkul
 @author Webkul <support@webkul.com>
 FileName: SellerProductCollectionController.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license   https://store.webkul.com/license.html
 */

import UIKit
import FirebaseAnalytics

class SellerProductCollectionController: UIViewController {

    //MARK:- Outlets
    @IBOutlet var collectionView: UICollectionView!
    @IBOutlet var sortByLabel: UILabel!
    @IBOutlet var filterByLabel: UILabel!
    @IBOutlet var grid_list_imageView: UIImageView!
    
    //MARK:- Properties
    let defaults = UserDefaults.standard;
    var pageNumber:Int = 1
    var path:String = ""
    var sortOrder:String = ""
    var sortValue:String = ""
    var id:String = ""
    var change:Bool = true
    var footerView:CustomFooterView?
    let footerViewReuseIdentifier = "RefreshFooterView"
    var loadPageRequestFlag:Bool = true
    var whichApiToProcess:String = ""
    var productId:String = ""
    var productName = ""
    var sellerCollectionProductViewModel:SellerCollectionProductViewModel!
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = "sellercollection".localized
        sortByLabel.text = NetworkManager.sharedInstance.language(key: "sort")
        filterByLabel.text = NetworkManager.sharedInstance.language(key: "filter")
        collectionView.register(UINib(nibName: "ProductImageCell", bundle: nil), forCellWithReuseIdentifier: "productimagecell")
        self.collectionView.register(UINib(nibName: "CustomFooterView", bundle: nil), forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "RefreshFooterView")
        GlobalVariables.FilterCategory = ""
        self.callingHttppApi()
    }
    
    //MARK:- IBActions
    @IBAction func sortClick(_ sender: UITapGestureRecognizer) {
        if self.sellerCollectionProductViewModel.productCollectionModel.count == 0{
            NetworkManager.sharedInstance.showWarningSnackBar(msg:NetworkManager.sharedInstance.language(key: "nosortingdata") )
        }else{
            let alert = UIAlertController(title: NetworkManager.sharedInstance.language(key: "chooseyoursortselection"), message: nil, preferredStyle: .actionSheet)
            for i in 0..<self.sellerCollectionProductViewModel.sortCollectionModel.count {
                var image:UIImage!
                if (self.sellerCollectionProductViewModel.sortCollectionModel[i].value == sortValue) &&  (self.sellerCollectionProductViewModel.sortCollectionModel[i].order == sortOrder) {
                    image = UIImage(named: "ic_check")
                }else{
                    image = UIImage(named: "")
                }
                let str : String = self.sellerCollectionProductViewModel.sortCollectionModel[i].label
                let action = UIAlertAction(title: str, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                    self.selectSortData(data:i)
                })
                action.setValue(image, forKey: "image")
                alert.addAction(action)
            }
            let cancel = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
            })
            alert.addAction(cancel)
            
            // Support display in iPad
            alert.popoverPresentationController?.sourceView = self.view
            alert.popoverPresentationController?.sourceRect = CGRect(x:self.view.bounds.size.width / 2.0, y: self.view.bounds.size.height / 2.0, width : 1.0, height : 1.0)
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    @IBAction func filterClick(_ sender: UITapGestureRecognizer) {
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "SellerProductCollectionFilterController") as? SellerProductCollectionFilterController
        vc?.id = self.id
        vc?.filterCategory = self.sellerCollectionProductViewModel.filterCategory
        vc?.delegate = self
        self.navigationController?.pushViewController(vc!, animated: true)
    }
    
    @IBAction func changeViewClick(_ sender: UITapGestureRecognizer) {
        if change == false{
            grid_list_imageView.image = UIImage(named: "ic_grid")
            change = true;
            let nib = UINib(nibName: "ProductImageCell", bundle:nil)
            self.collectionView.register(nib, forCellWithReuseIdentifier: "Productimagecell")
            collectionView.reloadData()
        }else{
            grid_list_imageView.image = UIImage(named: "ic_list")
            change = false;
            let nib = UINib(nibName: "ListCollectionViewCell", bundle:nil)
            self.collectionView.register(nib, forCellWithReuseIdentifier: "listcollectionview")
            collectionView.reloadData()
        }
    }
    
    //MARK:- Network calls
    func callingHttppApi(){
        if self.pageNumber == 1{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader(lotti: false )
        }
        let sessionId = self.defaults.object(forKey:"wk_token");
        let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["width"] = width
        requstParams["path"] = self.path
        requstParams["order"] = self.sortOrder
        requstParams["sort"] = self.sortValue
        requstParams["page"] = "\(self.pageNumber)"
        requstParams["id"] = self.id
        requstParams["limit"] = "10"
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/getSellerProducts", cuurentView: self){success,responseObject in
            if success == 1 {
                let resultDict : JSON = JSON(responseObject!)
                if resultDict["fault"].intValue == 1{
//                    self.loginRequest()
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                }else{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    if resultDict["error"].intValue == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    }else{
                        if self.pageNumber == 1{
                            self.sellerCollectionProductViewModel = SellerCollectionProductViewModel(data:resultDict)
                        }else{
                            self.sellerCollectionProductViewModel.setNewProductCollectionData(data: resultDict)
                        }
                        self.doFurther()
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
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
                self.defaults.synchronize()
                self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest()
            }
        }
    }
    
    private func doFurther(){
        self.collectionView.delegate  = self
        self.collectionView.dataSource  = self
        self.loadPageRequestFlag = true
        self.collectionView.reloadData()
    }
    
    func selectSortData(data:Int){
        sortOrder = self.sellerCollectionProductViewModel.sortCollectionModel[data].order
        sortValue = self.sellerCollectionProductViewModel.sortCollectionModel[data].value
        pageNumber = 1
        callingHttppApi();
    }
    
    @objc func viewProducts(_ recognizer: UITapGestureRecognizer){
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "catalogproduct") as? CatalogProduct
        vc?.productImageUrl = sellerCollectionProductViewModel.productCollectionModel[(recognizer.view?.tag)!].productImage
        vc?.productId = sellerCollectionProductViewModel.productCollectionModel[(recognizer.view?.tag)!].id
        vc?.productName = sellerCollectionProductViewModel.productCollectionModel[(recognizer.view?.tag)!].productName
        vc?.productPrice = sellerCollectionProductViewModel.productCollectionModel[(recognizer.view?.tag)!].price
        self.navigationController?.pushViewController(vc!, animated: true)
    }
    
    func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        return true
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentCellCount = self.collectionView.numberOfItems(inSection: 0)
        for cell: UICollectionViewCell in self.collectionView.visibleCells {
            if let indexPathValue = self.collectionView.indexPath(for: cell){
                if indexPathValue.row == self.collectionView.numberOfItems(inSection: 0) - 1 {
                    if (self.sellerCollectionProductViewModel.totalProduct > currentCellCount) && loadPageRequestFlag{
                        loadPageRequestFlag = false
                        pageNumber += 1;
                        callingHttppApi()
                    }
                }
            }
        }
    }
    
    @objc func addToWishList(sender: UIButton){
        let customerId = defaults.object(forKey: "customer_id")
        if(customerId == nil){
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: NetworkManager.sharedInstance.language(key: "loginrequired"), preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "CustomerLogin") as? CustomerLogin
                self.navigationController?.pushViewController(vc!, animated: true)
            })
            let cancelBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .default, handler: nil)
            AC.addAction(okBtn)
            AC.addAction(cancelBtn)
            
            self.parent!.present(AC, animated: true, completion: nil)
        }else{
            productId = sellerCollectionProductViewModel.productCollectionModel[(sender.tag)].id;
            productName = sellerCollectionProductViewModel.productCollectionModel[sender.tag].productName
            if sellerCollectionProductViewModel.productCollectionModel[(sender.tag)].isInWishList == 0{
                
                whichApiToProcess = "addtowishlist";
                sellerCollectionProductViewModel.productCollectionModel[(sender.tag)].isInWishList = 1
                sender.setImage( UIImage(named:"Group 5"), for: .normal)
                callingExtraHttpi()
            }else{
                whichApiToProcess = "removetowishlist";
                sellerCollectionProductViewModel.productCollectionModel[(sender.tag)].isInWishList = 0
                sender.setImage( UIImage(named:"Group 6"), for: .normal)
                callingExtraHttpi()
            }
        }
    }
    
}

extension SellerProductCollectionController{
    
    func callingExtraHttpi(){
        if self.whichApiToProcess == "addtowishlist"{
            self.view.isUserInteractionEnabled = false
          //  NetworkManager.sharedInstance.showLoader()
            let sessionId = self.defaults.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["product_id"] = self.productId
            requstParams["wk_token"] = sessionId
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/addToWishlist", cuurentView: self){success,responseObject in
                if success == 1{
                    let dict = responseObject as! NSDictionary;
                    
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingExtraHttpi()
                            }
                        }
                    }else{
                        
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        let dict = JSON(responseObject as! NSDictionary)
                        if dict["error"].intValue == 0{
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                            Analytics.logEvent(AnalyticsEventAddToWishlist,
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                            Analytics.logEvent("ADD_TO_WISHLIST",
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                        }else{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingExtraHttpi()
                }
            }
            
        }else if self.whichApiToProcess == "addtocart"{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader(lotti: false )
            let sessionId = self.defaults.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["wk_token"] = sessionId;
            let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
            requstParams["width"] = width
            requstParams["product_id"] = self.productId
            requstParams["quantity"] = "1"
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/addToCart", cuurentView: self){val,responseObject in
                if val == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.extraLoginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingExtraHttpi()
                            }
                        }
                    }else{
                        
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        let dict = responseObject as! NSDictionary
                        if dict.object(forKey: "error") as! Int == 0{
                            Analytics.logEvent(AnalyticsEventAddToCart,
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                            Analytics.logEvent("ADD_TO_CART",
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.productId])
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                            let data = dict.object(forKey: "total") as! String
                            self.tabBarController!.tabBar.items?[3].badgeValue = data.components(separatedBy: " ")[0]
                            
                        }else{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: dict.object(forKey: "message") as! String)
                        }
                        
                    }
                    
                }else if val == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingExtraHttpi()
                    
                    
                }
            }
        }else if whichApiToProcess == "removetowishlist"{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader(lotti: false )
            let sessionId = self.defaults.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            requstParams["wk_token"] = sessionId;
            requstParams["product_id"] = productId;
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/removeFromWishlist", cuurentView: self){success,responseObject in
                
                if success == 1 {
                    
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.extraLoginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingExtraHttpi()
                            }
                        }
                    }else{
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        if dict.object(forKey: "error") as! Int == 0{
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingExtraHttpi();
                }
            }
        }
        
    }
    
    func extraLoginRequest(){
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
                self.callingExtraHttpi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.extraLoginRequest()
                
            }
        }
    }
    
}


extension SellerProductCollectionController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ view: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if sellerCollectionProductViewModel.productCollectionModel.count == 0 {
            NetworkManager.sharedInstance.showWarningSnackBar(msg:"noproduct".localised)
        }
        return sellerCollectionProductViewModel.productCollectionModel.count
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if change == true{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "productimagecell", for: indexPath) as! ProductImageCell
            cell.mainView.layer.borderWidth = 0.5
            cell.productImage.backgroundColor = UIColor().HexToColor(hexString:sellerCollectionProductViewModel.productCollectionModel[indexPath.row].dominant_color)
            cell.productName.text = sellerCollectionProductViewModel.productCollectionModel[indexPath.row].productName
            cell.productPrice.text =  sellerCollectionProductViewModel.productCollectionModel[indexPath.row].price
            cell.productImage.loadImageFrom(url:sellerCollectionProductViewModel.productCollectionModel[indexPath.row].productImage,
                                            dominantColor: sellerCollectionProductViewModel.productCollectionModel[indexPath.row].dominant_color)
            cell.specialPrice.isHidden = true
            cell.saleLabel.isHidden = true

            if sellerCollectionProductViewModel.productCollectionModel[indexPath.row].specialPrice != 0  && (sellerCollectionProductViewModel.productCollectionModel[indexPath.row].specialPrice) > 0{
                cell.specialPrice.isHidden = false;
                cell.productPrice.text =  sellerCollectionProductViewModel.productCollectionModel[indexPath.row].formatted_special
                let attributeString = NSMutableAttributedString(string: sellerCollectionProductViewModel.productCollectionModel[indexPath.row].price)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
                cell.specialPrice.attributedText = attributeString
                cell.saleLabel.isHidden = false
            }
            
            cell.wishListButton.tag = indexPath.row
            cell.wishListButton.addTarget(self, action: #selector(addToWishList(sender:)), for: .touchUpInside)
            cell.wishListButton.isUserInteractionEnabled = true;
            
            if sellerCollectionProductViewModel.productCollectionModel[indexPath.row].isInWishList == 1{
                cell.wishListButton.setImage( UIImage(named:"Group 5"), for: .normal)
            }else{
                cell.wishListButton.setImage( UIImage(named:"Group 6"), for: .normal)
            }
            
            cell.productImage.tag = indexPath.row
            let Gesture2 = UITapGestureRecognizer(target: self, action: #selector(self.viewProducts))
            Gesture2.numberOfTapsRequired = 1
            cell.productImage.isUserInteractionEnabled = true;
            cell.productImage.addGestureRecognizer(Gesture2)

            return cell;
        }
        else{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "listcollectionview", for: indexPath) as! ListCollectionViewCell
            cell.layer.borderWidth = 0.5
            cell.name.text = sellerCollectionProductViewModel.productCollectionModel[indexPath.row].productName
            cell.price.text =  sellerCollectionProductViewModel.productCollectionModel[indexPath.row].price
            cell.descriptionData.text = sellerCollectionProductViewModel.productCollectionModel[indexPath.row].descriptionData
            
            cell.imageView.loadImageFrom(url:sellerCollectionProductViewModel.productCollectionModel[indexPath.row].productImage,
                                         dominantColor: sellerCollectionProductViewModel.productCollectionModel[indexPath.row].dominant_color)
            
            
            cell.quickView.tag = indexPath.row
            cell.quickView.addTarget(self, action: #selector(addToWishList(sender:)), for: .touchUpInside)
            cell.quickView.isUserInteractionEnabled = true;
            
            cell.imageView.tag = indexPath.row
            let Gesture2 = UITapGestureRecognizer(target: self, action: #selector(self.viewProducts))
            Gesture2.numberOfTapsRequired = 1
            cell.imageView.isUserInteractionEnabled = true;
            cell.imageView.addGestureRecognizer(Gesture2)
            
            if sellerCollectionProductViewModel.productCollectionModel[indexPath.row].specialPrice != 0  && (sellerCollectionProductViewModel.productCollectionModel[indexPath.row].specialPrice) > 0{
                cell.specialPriceLabel.isHidden = false;
                cell.price.text =  sellerCollectionProductViewModel.productCollectionModel[indexPath.row].formatted_special
                let attributeString = NSMutableAttributedString(string: sellerCollectionProductViewModel.productCollectionModel[indexPath.row].price)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
                cell.specialPriceLabel.attributedText = attributeString
                cell.specialPriceLabel.textColor = .systemRed
            }
            
            if sellerCollectionProductViewModel.productCollectionModel[indexPath.row].isInWishList == 1{
                cell.quickView.setImage( UIImage(named:"ic_wishlist_fill"), for: .normal)
            }else{
                cell.quickView.setImage( UIImage(named:"ic_wishlist_empty"), for: .normal)
            }
            
            
            return cell;
        }
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        if change == false{
            return CGSize(width: collectionView.frame.size.width, height:SCREEN_WIDTH/2 + 50)
        }else{
            return CGSize(width: collectionView.frame.size.width/2, height:SCREEN_WIDTH/2.5 + 140)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize.zero
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForFooterInSection section: Int) -> CGSize {
        let currentCellCount = self.collectionView.numberOfItems(inSection: 0)
        if self.sellerCollectionProductViewModel.totalProduct > currentCellCount{
            return CGSize(width: collectionView.bounds.size.width, height: 55)
        }else{
            return CGSize.zero
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionFooter {
            let aFooterView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: footerViewReuseIdentifier, for: indexPath) as! CustomFooterView
            self.footerView = aFooterView
            self.footerView?.backgroundColor = UIColor.clear
            return aFooterView
        } else {
            let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: footerViewReuseIdentifier, for: indexPath)
            return headerView
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplaySupplementaryView view: UICollectionReusableView, forElementKind elementKind: String, at indexPath: IndexPath) {
        if elementKind == UICollectionView.elementKindSectionFooter {
            self.footerView?.startAnimate()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didEndDisplayingSupplementaryView view: UICollectionReusableView, forElementOfKind elementKind: String, at indexPath: IndexPath) {
        if elementKind == UICollectionView.elementKindSectionFooter {
            self.footerView?.stopAnimate()
        }
    }
    
}

// MARK:- Implementing SellerCollectionFilterDelegate
extension SellerProductCollectionController: SellerCollectionFilterDelegate {
    
    func selectedFilterID(id:String){
          pageNumber = 1
          self.path = GlobalVariables.FilterCategory
          callingHttppApi();
      }
}
