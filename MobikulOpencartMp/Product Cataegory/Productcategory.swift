//
//  Productcategory.swift
//  OpenCartApplication
//
//  Created by Kunal Parsad on 30/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit
import FirebaseAnalytics

class Productcategory: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet weak var sortbyLabel: UILabel!
    @IBOutlet weak var filterbyLabel: UILabel!
    @IBOutlet weak var productCollectionView: UICollectionView!
    @IBOutlet weak var ic_grid_list_imageview: UIImageView!
    @IBOutlet var sortView: UIView!
    
    @IBOutlet weak var topleftView: UIView!
    @IBOutlet weak var sortContainerView: UIView!
    
    @IBOutlet weak var filterContainerView: UIView!
    
    //MARK:- Properties
    var categoryId:String!
    var categoryName:String!
    var categoryType:String = ""
    let defaults = UserDefaults.standard;
    var whichApiToProcess:String = ""
    var pageNumber:Int = 1
    var productCollectionViewModel:ProductCollectionViewModel!
    var change:Bool = true
    var loadPageRequestFlag:Bool = true;
    var totalCount:Int = 0
    var sortDataPicker: UIPickerView!
    var sortValue:String = ""
    var sortOrder:String = ""
    var productId:String = ""
    var productName:String = ""
    var ImageIurl:String = ""
    var productprice:String = ""
    var searchQuery:String = ""
    lazy var emptyView: EmptyNewAddressView = {
        let view = EmptyNewAddressView(frame: self.view.frame)
        view.emptyImages.image = UIImage(named: "no-content 1")!
        view.addressButton.setTitle("Continue Shopping".localized, for: .normal)
        view.labelMessage.text = "noproduct".localized
        view.addressButton.addTarget(self, action: #selector(browseCategory(sender:)), for: .touchUpInside)
        view.addressButton.isHidden = false
        view.childView.layer.addBasicShadow(cornerRadius: 15)
        
        
        return view
    }()
    var footerView:CustomFooterView?
    var selectedFilterIDs = Set<String>()
    
    //MARK:- UIView Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationItem.title = categoryName;
        whichApiToProcess = ""
        
        self.sortContainerView.layer.addBasicShadow(cornerRadius: 8)
        self.filterContainerView.layer.addBasicShadow(cornerRadius: 8)
        self.topleftView.layer.addBasicShadow(cornerRadius: 5)
                                                      
        
        let sessionId = defaults.object(forKey:"wk_token")
        productCollectionView.register(UINib(nibName: "ProductImageCell", bundle: nil), forCellWithReuseIdentifier: "productimagecell")
        self.productCollectionView.register(UINib(nibName: "CustomFooterView", bundle: nil), forSupplementaryViewOfKind: UICollectionView.elementKindSectionFooter, withReuseIdentifier: "RefreshFooterView")
        
        if(sessionId == nil) {
            loginRequest();
        } else {
            callingHttppApi()
            
        }
        
        sortbyLabel.text = NetworkManager.sharedInstance.language(key: "sort").localized
        filterbyLabel.text = NetworkManager.sharedInstance.language(key: "filter").localized
       
        sortView.isHidden = true
    }
    
    override func willMove(toParent parent: UIViewController?) {
        super.willMove(toParent: parent)
        self.tabBarController?.tabBar.isHidden = false
        self.navigationController?.isNavigationBarHidden = false
        NetworkManager.sharedInstance.removePreviousNetworkCall()
        NetworkManager.sharedInstance.dismissLoader()
        
    }
    
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    //MARK:- IBActions
    @IBAction func changeView(_ sender: UITapGestureRecognizer) {
        if change == false{
            ic_grid_list_imageview.image = UIImage(named: "layer1")
            change = true;
            let nib = UINib(nibName: "ProductImageCell", bundle:nil)
            self.productCollectionView.register(nib, forCellWithReuseIdentifier: "Productimagecell")
            productCollectionView.reloadData()
        }else{
            ic_grid_list_imageview.image = UIImage(named: "ic_list")
            change = false;
            let nib = UINib(nibName: "ListCollectionViewCell", bundle:nil)
            self.productCollectionView.register(nib, forCellWithReuseIdentifier: "listcollectionview")
            productCollectionView.reloadData()
            
        }
    }
    
    @IBAction func filterBY(_ sender: UITapGestureRecognizer) {
        if productCollectionViewModel.filterData.count  > 0{
            let popOverVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "filter") as! FilterController
            popOverVC.selectedFilterDataCallBack = { data in
                self.selectedFilterIDs = data
                       self.pageNumber = 1
                self.callingHttppApi()
            }
            popOverVC.selectedFilterIDs = self.selectedFilterIDs
            popOverVC.filterData = self.productCollectionViewModel.filterData
            popOverVC.modalPresentationStyle = .overFullScreen
            popOverVC.modalTransitionStyle = .coverVertical
            self.present(popOverVC, animated: true, completion: nil)
        }else{
            NetworkManager.sharedInstance.showInfoSnackBar(msg:  "nofilterdata".localized)
        }
    }
    
    @IBAction func sortBy(_ sender: UITapGestureRecognizer) {
        self.sortByTapped()
    }
    
    func sortByTapped() {
        if self.productCollectionViewModel.getSortCollectionData.count == 0 {
            NetworkManager.sharedInstance.showWarningSnackBar(msg:NetworkManager.sharedInstance.language(key: "nosortingdata") )
        } else {
            
            let storyboard = UIStoryboard(name: "Main", bundle: nil)
            
           let vc =  storyboard.instantiateViewController(withIdentifier: "AddedFilterVC") as! AddedFilterVC
            vc.modalTransitionStyle = .coverVertical
            vc.modalPresentationStyle = .overCurrentContext
            vc.comeData = self.productCollectionViewModel.getSortCollectionData
            vc.sortOrder = self.sortOrder
            vc.sortValue = self.sortValue
            
            vc.action = {
                self.selectSortData(data: vc.selectedItem)
            }
            
            
           self.present(vc, animated: true )
            
            
//
//            let alert = UIAlertController(title: NetworkManager.sharedInstance.language(key: "chooseyoursortselection"), message: nil, preferredStyle: .actionSheet)
//      for i in 0..<self.productCollectionViewModel.getSortCollectionData.count {
//                var image:UIImage!
//                if productCollectionViewModel.getSortCollectionData[i].value == sortValue && productCollectionViewModel.getSortCollectionData[i].order == sortOrder {
//                    image = UIImage(named: "ic_check")
//                }else{
//                    image = UIImage(named: "")
//                }
//                let str : String = productCollectionViewModel.getSortCollectionData[i].label
//                let action = UIAlertAction(title: str, style: .default, handler: {(_ action: UIAlertAction) -> Void in
//                 self.selectSortData(data:i)
//                })
//                action.setValue(image, forKey: "image")
//                alert.addAction(action)
//            }
//            
//            let cancel = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
//            })
//            alert.addAction(cancel)
//            
//            // Support display in iPad
//            alert.popoverPresentationController?.sourceView = self.view
//            alert.popoverPresentationController?.sourceRect = CGRect(x:self.view.bounds.size.width / 2.0, y: self.view.bounds.size.height / 2.0, width : 1.0, height : 1.0)
//            self.present(alert, animated: true, completion: nil)
      }
    }
    
    func doFurtherProcessingWithResult(){
        sortView.isHidden = false
        if self.pageNumber == 1{
            productCollectionView.delegate = self;
            productCollectionView.dataSource = self
        }
        
        if productCollectionViewModel.getProductCollectionData.count > 0{
            NetworkManager.sharedInstance.dismissLoader()
            totalCount = productCollectionViewModel.totalCount
        }else{
            
            totalCount = productCollectionViewModel.totalCount
        }
        loadPageRequestFlag = true;
        productCollectionView.reloadData()
        
    }
    
    func selectSortData(data:Int){
        sortOrder = self.productCollectionViewModel.getSortCollectionData[data].order
        sortValue = self.productCollectionViewModel.getSortCollectionData[data].value
        whichApiToProcess = ""
        pageNumber = 1
        callingHttppApi();
    }
    
    func refresh(_ refreshControl: UIRefreshControl) {
        refreshControl.endRefreshing()
    }
    
    //MARK:- OBJC Methods
    @objc
    func browseCategory(sender: UIButton) {
        self.navigationController?.popToRootViewController(animated: true )
    }
    
    @objc
    func addToWishList(sender: UIButton) {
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
            productId = productCollectionViewModel.getProductCollectionData[(sender.tag)].id
            productName = productCollectionViewModel.getProductCollectionData[sender.tag].productName
            if productCollectionViewModel.getProductCollectionData[(sender.tag)].isInWishList == 0{
                sender.animateButtonWhenPressed()
                whichApiToProcess = "addtowishlist";
                productCollectionViewModel.productCollectionModel[(sender.tag)].isInWishList = 1
                sender.setImage( UIImage(named:"Group 5"), for: .normal)
                callingExtraHttpi()
            }else{
                sender.animateButtonWhenPressed()
                whichApiToProcess = "removetowishlist";
                productCollectionViewModel.productCollectionModel[(sender.tag)].isInWishList = 0
                sender.setImage( UIImage(named:"Group 6"), for: .normal)
                callingExtraHttpi()
            }
        }
    }
    
    @objc
    func viewProducts(_ recognizer: UITapGestureRecognizer){
           productId =    productCollectionViewModel.getProductCollectionData[(recognizer.view?.tag)!].id;
           productName = productCollectionViewModel.getProductCollectionData[(recognizer.view?.tag)!].productName;
           ImageIurl = productCollectionViewModel.getProductCollectionData[(recognizer.view?.tag)!].productImage;
           productprice = productCollectionViewModel.getProductCollectionData[(recognizer.view?.tag)!].price;
           self.performSegue(withIdentifier: "productpage", sender: self)
           
       }
       
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "productpage") {
            let viewController:CatalogProduct = segue.destination as UIViewController as! CatalogProduct
            viewController.productImageUrl = ImageIurl
            viewController.productId = self.productId
            viewController.productName = self.productName
            viewController.productPrice = self.productprice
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
    
    @objc  private func addToCard ( sender : UIButton) {
        
        let obj = productCollectionViewModel.getProductCollectionData
        
        if !obj[sender.tag].cart_already_status {
            
            
            // --- --- --
            
            DispatchQueue.main.async{
                
                
//                let dict = JSON(self.productCollectionModel.getOption[sender.tag]);
                
                let specialprice = Double(obj[sender.tag].specialPrice)
                let productPrice = Double(obj[sender.tag].price)
                let catalogPrice = Double(obj[sender.tag].catalog_price)
                
                let options = obj[sender.tag].options.product_option_value
                
                let sessionId = self.defaults.object(forKey:"wk_token")
                
                NetworkManager.sharedInstance.showLoader(lotti:false)
                var requstParams = [String:String]();
                
                requstParams["product_id"] = obj[sender.tag].product_id
                requstParams["wk_token"] = sessionId as? String
                requstParams["quantity"] = obj[sender.tag].cart_already_status == true ? "0" : "1"
                
                let product_option_id = obj[sender.tag].options.product_option_id ?? ""
                let product_option_value_id = obj[sender.tag].options.product_option_value?.first?.product_option_value_id ?? ""
                
                if specialprice > 0 || productPrice ?? 0.0 > catalogPrice {
                    requstParams["option[\(product_option_id)]"] = product_option_value_id
                }
                
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/addToCart", cuurentView: self ){success,responseObject in
                    if success == 1{
                        let dict = responseObject as! NSDictionary;
                        NetworkManager.sharedInstance.dismissLoader()
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
                                self.extraLoginRequest()
                            }
                        }else{
                            
                            
                            let dict = responseObject as! NSDictionary
                            if dict.object(forKey: "error") as! Int == 0{
                                NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
                                Analytics.logEvent(AnalyticsEventAddToCart,
                                                   parameters:[AnalyticsParameterItemName: self.productName,
                                                                 AnalyticsParameterItemID: obj[sender.tag].product_id])
                                Analytics.logEvent("ADD_TO_CART",
                                                   parameters:[AnalyticsParameterItemName: self.productName,
                                                                 AnalyticsParameterItemID: obj[sender.tag].product_id])
                                let data = dict.object(forKey: "total") as! String
                                //    self.tabBarController!.tabBar.items?[3].badgeValue = data.components(separatedBy: " ")[0]
                                if let value = Int(data.components(separatedBy: " ")[0]) {
                                    //self.cartIcon.badgeNumber = value
                                }
                                // here add the animation
                                
                                UIView.animate(withDuration: 0.5) {
                                    sender.layer.transform = CATransform3DMakeScale( 1.2 , 1.2 , 1)
                                } completion: { completed  in
                                    UIView.animate(withDuration: 0.4) {
                                        sender.layer.transform = CATransform3DMakeScale(1, 1, 1)
                                        if obj[sender.tag].cart_already_status {
                                            sender.setImage(#imageLiteral(resourceName: "Group 24"), for: .normal)
                                            obj[sender.tag].cart_already_status = false
                                            // func to remove it from the card
                                        } else {
                                            sender.setImage(#imageLiteral(resourceName: "Group 33"), for: .normal)
                                            obj[sender.tag].cart_already_status = true
                                            //  func add to card
                                            //self.addToCard1(productId: self.productCollectionModel[sender.tag].productID)
                                        }
                                    }
                                }
                            }else{
                                NetworkManager.sharedInstance.showWarningSnackBar(msg: dict.object(forKey: "message") as! String)
                            }
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                    }
                }
            }
        }
    }
    
    func extraLoginRequest(){
        let defaults = UserDefaults.standard;
        var loginRequest = [String:String]();
        loginRequest["apiKey"] = API_USER_NAME;
        loginRequest["apiPassword"] = API_KEY.md5;
        if defaults.object(forKey: "language") != nil{
            loginRequest["language"] = defaults.object(forKey: "language") as? String;
        }
        if  defaults.object(forKey: "currency") != nil{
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
                self.callingExtraHttpi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.extraLoginRequest()
            }
        }
    }
    
}
//MARK:- CollectionView Methods
extension Productcategory: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ view: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if productCollectionViewModel.getProductCollectionData.count == 0{
            self.view.backgroundColor = Colors.BACKGROUND_CELL
            view.backgroundView = emptyView
            if self.pageNumber == 1 && selectedFilterIDs.count == 0{
                self.sortView.isHidden = true
            }
            return 0
        }
        else {
            self.sortView.isHidden = false
            view.backgroundView = nil
            self.view.backgroundColor = Colors.BACKGROUND
            return productCollectionViewModel.getProductCollectionData.count
        }
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        if change == true {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "productimagecell", for: indexPath) as! ProductImageCell
            cell.productImage.backgroundColor = UIColor().HexToColor(hexString:productCollectionViewModel.getProductCollectionData[indexPath.row].dominant_color)
            cell.productName.text = productCollectionViewModel.getProductCollectionData[indexPath.row].productName
            cell.productPrice.text =  productCollectionViewModel.getProductCollectionData[indexPath.row].price
            cell.productImage.loadImageFrom(url:productCollectionViewModel.getProductCollectionData[indexPath.row].productImage , dominantColor: productCollectionViewModel.getProductCollectionData[indexPath.row].dominant_color)
            cell.ratingView.isHidden =  !(productCollectionViewModel.getProductCollectionData[indexPath.row].rating > 0)
            cell.ratingLbl.text = "\(productCollectionViewModel.getProductCollectionData[indexPath.row].rating)"
            cell.specialPrice.isHidden = true
            cell.saleLabel.isHidden = true
            cell.arTag.isHidden = true
            
            cell.addToCard.tag = indexPath.row
            cell.addToCard.addTarget(self, action: #selector(addToCard(sender:)), for: .touchUpInside)
            if productCollectionViewModel.getProductCollectionData[indexPath.row].cart_already_status {
                
                cell.addToCard.setImage(UIImage(named: "Group 33"), for: .normal)
            } else {
                cell.addToCard.setImage(UIImage(named: "Group 24"), for: .normal)
            }
            if productCollectionViewModel.getProductCollectionData[indexPath.row].specialPrice != 0  && (productCollectionViewModel.getProductCollectionData[indexPath.row].specialPrice) > 0{
                cell.specialPrice.isHidden = false;
                cell.productPrice.text =  productCollectionViewModel.getProductCollectionData[indexPath.row].formatted_special
                let attributeString = NSMutableAttributedString(string: productCollectionViewModel.getProductCollectionData[indexPath.row].price)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
                cell.specialPrice.attributedText = attributeString
                cell.saleLabel.isHidden = false
            }
            
            if productCollectionViewModel.getProductCollectionData[indexPath.row].is_ar{
                cell.arTag.isHidden = false
            }
            
            cell.wishListButton.tag = indexPath.row
            cell.wishListButton.addTarget(self, action: #selector(addToWishList(sender:)), for: .touchUpInside)
            cell.wishListButton.isUserInteractionEnabled = true;
            
            if productCollectionViewModel.getProductCollectionData[indexPath.row].isInWishList == 1{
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
           
            cell.name.text = productCollectionViewModel.getProductCollectionData[indexPath.row].productName
            cell.price.text =  productCollectionViewModel.getProductCollectionData[indexPath.row].price
            cell.descriptionData.text = productCollectionViewModel.getProductCollectionData[indexPath.row].descriptionData
            
            cell.imageView.loadImageFrom(url:productCollectionViewModel.getProductCollectionData[indexPath.row].productImage , dominantColor: productCollectionViewModel.getProductCollectionData[indexPath.row].dominant_color)
            
            cell.ratingView.isHidden =  !(productCollectionViewModel.getProductCollectionData[indexPath.row].rating > 0)
            cell.ratingLbl.text = "\(productCollectionViewModel.getProductCollectionData[indexPath.row].rating)"
            
            cell.quickView.tag = indexPath.row
            cell.quickView.addTarget(self, action: #selector(addToWishList(sender:)), for: .touchUpInside)
            cell.quickView.isUserInteractionEnabled = true;
            
            cell.imageView.tag = indexPath.row
            let Gesture2 = UITapGestureRecognizer(target: self, action: #selector(self.viewProducts))
            Gesture2.numberOfTapsRequired = 1
            cell.imageView.isUserInteractionEnabled = true;
            cell.imageView.addGestureRecognizer(Gesture2)
            cell.specialPriceLabel.isHidden = true
            if productCollectionViewModel.getProductCollectionData[indexPath.row].specialPrice != 0  && (productCollectionViewModel.getProductCollectionData[indexPath.row].specialPrice) > 0 {
                cell.specialPriceLabel.isHidden = false;
                cell.price.text =  productCollectionViewModel.getProductCollectionData[indexPath.row].formatted_special
                let attributeString = NSMutableAttributedString(string: productCollectionViewModel.getProductCollectionData[indexPath.row].price)
                attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
                cell.specialPriceLabel.attributedText = attributeString
                cell.specialPriceLabel.textColor = .systemRed
            }
            
            if productCollectionViewModel.getProductCollectionData[indexPath.row].isInWishList == 1{
                cell.quickView.setImage( UIImage(named:"Group 5"), for: .normal)
            }else{
                cell.quickView.setImage( UIImage(named:"Group 6"), for: .normal)
            }
            return cell;
        }
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        if !change {
            return CGSize(width: collectionView.frame.size.width, height:SCREEN_WIDTH/2.5  + 50)
        }else{
            return CGSize(width: collectionView.frame.size.width/2, height:SCREEN_WIDTH/2.95 + 100  )
        }
    }
    
    func shouldInvalidateLayout(forBoundsChange newBounds: CGRect) -> Bool {
        return true
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize.zero
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForFooterInSection section: Int) -> CGSize {
        let currentCellCount = self.productCollectionView.numberOfItems(inSection: 0)
        if totalCount > currentCellCount{
            return CGSize(width: collectionView.bounds.size.width, height: 55)
        }else{
            return CGSize.zero
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionFooter {
            let aFooterView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "RefreshFooterView", for: indexPath) as! CustomFooterView
            self.footerView = aFooterView
            self.footerView?.backgroundColor = UIColor.clear
            return aFooterView
        } else {
            let headerView = collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "RefreshFooterView", for: indexPath)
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
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentCellCount = self.productCollectionView.numberOfItems(inSection: 0)
        for cell: UICollectionViewCell in self.productCollectionView.visibleCells {
            let indexPathValue = self.productCollectionView.indexPath(for: cell)!
            if indexPathValue.row == self.productCollectionView.numberOfItems(inSection: 0) - 1 {
                if (totalCount > currentCellCount) && loadPageRequestFlag{
                    loadPageRequestFlag = false
                    pageNumber += 1;
                    whichApiToProcess = ""
                    callingHttppApi()
                }
            }
        }
    }
}

//MARK:- API Calls
extension Productcategory {
    
    func callingExtraHttpi() {
        if self.whichApiToProcess == "addtowishlist"{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader()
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
            
        }else if whichApiToProcess == "removetowishlist" {
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader()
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
//                            self.loginRequest()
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
        DispatchQueue.main.async{
            let sessionId = self.defaults.object(forKey:"wk_token");
            var requstParams = [String:Any]();
            
            if self.categoryType == "manufacture"{
                requstParams["page"] = "\(self.pageNumber)"
                let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
                requstParams["width"] = width
                if self.pageNumber == 1{
                    NetworkManager.sharedInstance.showLoader()
                    self.view.isUserInteractionEnabled = false
                }
                requstParams["manufacturer_id"] = self.categoryId
                requstParams["order"] = self.sortOrder
                requstParams["sort"] = self.sortValue
                
                requstParams["limit"] = "20"
                requstParams["wk_token"] = sessionId
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/manufacturerInfo", cuurentView: self){success,responseObject in
                    if success == 1{
                        let dict = responseObject as! NSDictionary;
                        
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            self.view.isUserInteractionEnabled = true
                            if self.pageNumber == 1{
                                self.productCollectionViewModel = ProductCollectionViewModel(data:JSON(responseObject as! NSDictionary) , type: "manufacture")
                            }else{
                                self.productCollectionViewModel.setProductCollectionData(data:JSON(responseObject as! NSDictionary),type:"manufacture")
                            }
                            self.doFurtherProcessingWithResult()
                            NetworkManager.sharedInstance.dismissLoader()
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
            } else if self.categoryType == "custom" {
                requstParams["page"] = "\(self.pageNumber)"
                let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
                requstParams["width"] = width
                if self.pageNumber == 1{
                    NetworkManager.sharedInstance.showLoader()
                    self.view.isUserInteractionEnabled = false
                }
                requstParams["id"] = self.categoryId
                requstParams["wk_token"] = sessionId
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/customCollection", cuurentView: self){success,responseObject in
                    if success == 1{
                        let dict = responseObject as! NSDictionary;
                        
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            self.view.isUserInteractionEnabled = true
                            if self.pageNumber == 1{
                                self.productCollectionViewModel = ProductCollectionViewModel(data:JSON(responseObject as! NSDictionary), type: "search")
                            }else{
                                self.productCollectionViewModel.setProductCollectionData(data:JSON(responseObject as! NSDictionary),type:"search")
                            }
                            self.doFurtherProcessingWithResult()
                            NetworkManager.sharedInstance.dismissLoader()
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi();
                    }
                }
            } else if self.categoryType == "search" {
                requstParams["page"] = "\(self.pageNumber)"
                let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
                requstParams["width"] = width
                if self.pageNumber == 1{
                    NetworkManager.sharedInstance.showLoader()
                    self.view.isUserInteractionEnabled = false
                }
                requstParams["search"] = self.searchQuery
                requstParams["order"] = self.sortOrder
                requstParams["sort"] = self.sortValue
                
                requstParams["limit"] = "20"
                requstParams["wk_token"] = sessionId
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/productSearch", cuurentView: self){success,responseObject in
                    if success == 1{
                        let dict = responseObject as! NSDictionary;
                        
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            self.view.isUserInteractionEnabled = true
                            if self.pageNumber == 1{
                                self.productCollectionViewModel = ProductCollectionViewModel(data:JSON(responseObject as! NSDictionary), type: "search")
                            }else{
                                self.productCollectionViewModel.setProductCollectionData(data:JSON(responseObject as! NSDictionary),type:"search")
                            }
                            self.doFurtherProcessingWithResult()
                            NetworkManager.sharedInstance.dismissLoader()
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
            }else if self.categoryType == "crousal"{
                requstParams["page"] = "\(self.pageNumber)"
                let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
                requstParams["width"] = width
                if self.pageNumber == 1{
                    NetworkManager.sharedInstance.showLoader()
                    self.view.isUserInteractionEnabled = false
                }
                
                requstParams["order"] = self.sortOrder
                requstParams["sort"] = self.sortValue
                
                requstParams["limit"] = "10"
                requstParams["wk_token"] = sessionId
                
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"common/"+self.categoryId, cuurentView: self){success,responseObject in
                    if success == 1{
                        let dict = responseObject as! NSDictionary;
                        
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            self.view.isUserInteractionEnabled = true
                            if self.pageNumber == 1{
                                self.productCollectionViewModel = ProductCollectionViewModel(data:JSON(responseObject as! NSDictionary), type: "crousal")
                            }else{
                                self.productCollectionViewModel.setProductCollectionData(data:JSON(responseObject as! NSDictionary),type:"crousal")
                            }
                            self.doFurtherProcessingWithResult()
                            NetworkManager.sharedInstance.dismissLoader()
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
            } else {
                requstParams["page"] = "\(self.pageNumber)"
                let width = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
                requstParams["width"] = width
                if self.pageNumber == 1{
                    self.view.isUserInteractionEnabled = false
                    NetworkManager.sharedInstance.showLoader()
                }
                
                requstParams["path"] = self.categoryId
                requstParams["order"] = self.sortOrder
                requstParams["sort"] = self.sortValue
                
                requstParams["limit"] = "20"
                requstParams["wk_token"] = sessionId
                
                if !self.selectedFilterIDs.isEmpty {
                    requstParams["filter"]  = self.selectedFilterIDs.joined(separator: ",")
                }
                
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"catalog/productCategory", cuurentView: self){success,responseObject in
                    if success == 1{
                        let dict = responseObject as! NSDictionary;
                        
                        if dict.object(forKey: "fault") != nil{
                            let fault = dict.object(forKey: "fault") as! Bool;
                            if fault == true{
//                                self.loginRequest()
                                NetworkManager.sharedInstance.loginRequest(
                                    currentView: self) {
                                    self.callingHttppApi()
                                }
                            }
                        }else{
                            self.view.isUserInteractionEnabled = true
                            if self.pageNumber == 1{
                                self.productCollectionViewModel = ProductCollectionViewModel(data:JSON(responseObject as! NSDictionary), type: "")
                            }else{
                                self.productCollectionViewModel.setProductCollectionData(data:JSON(responseObject as! NSDictionary),type:"")
                            }
                            self.doFurtherProcessingWithResult()
                            NetworkManager.sharedInstance.dismissLoader()
                        }
                    }else if success == 2{
                        NetworkManager.sharedInstance.dismissLoader()
                        self.callingHttppApi()
                    }
                }
            }
        }
    }
}
