//
//  ProductTableViewCell.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 04/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit
import FirebaseAnalytics

@objc protocol ProductViewControllerHandlerDelegate: AnyObject {
    func productClick(name:String,image:String,id:String)
    func viewAllClick(type:String,name:String )
    func addToWishList(productID:String,type:String,name:String)
    func addtoCartClick ( productId : String)
}

class ProductTableViewCell: UITableViewCell {
    
    @IBOutlet weak var prodcutCollectionView: UICollectionView!
  
    @IBOutlet weak var newProductLabel: UILabel!
    @IBOutlet var viewAllbutton: UIButton!
    
   // var productCollectionModel = [Products]()
    var IamIInhome : Bool = false
    var delegate:ProductViewControllerHandlerDelegate!
    var titles:String = ""
    var showFeature:Bool = false
    var homeViewModel: HomeViewModel!
    var items = [HomeViewModelItem]()
    var controller:UIViewController!
    var sectionValue:Int = 0
    var whichApiToProcess:String = ""
    var product_id:String = ""
    var viewAllID:String = ""
    
    var productName = ""
    var myCartViewModel:CartViewModel!
    var myCarts : [CartModel] = []
    
    
    var productCollectionModel = [Products]() {
         didSet{
             
            // prodcutCollectionView.setNeedsLayout()
            // prodcutCollectionView.reloadData()
         }
     }
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
       
        showFeature = false
        prodcutCollectionView.delegate = self
        prodcutCollectionView.dataSource = self
        prodcutCollectionView.register(UINib(nibName: "ProductImageCell", bundle: nil), forCellWithReuseIdentifier: "productimagecell")
        viewAllbutton.contentEdgeInsets = UIEdgeInsets(top: 5, left: 8, bottom: 5, right: 8)
        //viewAllbutton.layer.addMainShadow(cornerRadius: 17.5, raduis: 5)
        viewAllbutton.tintColor = UIColor(named: "MainColor")
    }


//    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
//       // viewAllbutton.layer.borderColor = Colors.ACCENT_COLOR.cgColor
//    }
    
    @IBAction func viewAllClick(_ sender: UIButton) {
        self.delegate.viewAllClick(type: viewAllID, name:newProductLabel.text!)
    }
    
    override func layoutSubviews() {
        viewAllbutton.setTitle("viewall".localized, for: .normal)
    }
    
    static var nib:UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    static var identifier: String {
        return String(describing: self)
    }
}

//MARK:- UICollectionView Methods
extension ProductTableViewCell: UICollectionViewDelegate, UICollectionViewDataSource , UICollectionViewDelegateFlowLayout{
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return  productCollectionModel.count
    }
    
    
    
    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "productimagecell", for: indexPath) as! ProductImageCell

        cell.forRecentProduct = false
        cell.productImage.loadImageFrom(url:productCollectionModel[indexPath.row].image , dominantColor: productCollectionModel[indexPath.row].dominant_color)
        cell.productName.text = productCollectionModel[indexPath.row].name
        cell.productPrice.text = productCollectionModel[indexPath.row].price
        cell.layoutIfNeeded()
        cell.specialPrice.isHidden = true
        cell.arTag.isHidden = true
        cell.saleLabel.isHidden = true
        if productCollectionModel[indexPath.row].specialPrice != 0.00  && (productCollectionModel[indexPath.row].specialPrice) > 0.00{
            cell.specialPrice.isHidden = false;
            cell.productPrice.text =  productCollectionModel[indexPath.row].formatted_special
            let attributeString = NSMutableAttributedString(string: productCollectionModel[indexPath.row].price)
            attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
            cell.specialPrice.attributedText = attributeString
            cell.saleLabel.isHidden = false
            
            let actualPrice = productCollectionModel[indexPath.row].price.toDoubleGetAmount() ?? 0.0
            let discountPercentage = productCollectionModel[indexPath.row].specialPrice
            let discount = ((actualPrice - Double(discountPercentage)) / actualPrice) * 100
            
            cell.discountedPrice.text = "\(Int(discount))%"
        } else {
            cell.discountedPrice.text = ""
        }

        if productCollectionModel[indexPath.row].is_ar {
            cell.arTag.isHidden = false
        }
        
        cell.wishListButton.tag = indexPath.row
        //commented this functionality for now
        cell.addToCard.tag = indexPath.row
        cell.addToCard.addTarget(self, action: #selector(addToCard(sender:)), for: .touchUpInside)
         
        
        
        cell.wishListButton.addTarget(self, action: #selector(addToWishList(sender:)), for: .touchUpInside)
        cell.wishListButton.isUserInteractionEnabled = true
        if productCollectionModel[indexPath.row].isInWishList == 1{
            cell.wishListButton.setImage( UIImage(named:"Group 5"), for: .normal)
        }else{
            cell.wishListButton.setImage( UIImage(named:"Group 6"), for: .normal)
        }
        
        if productCollectionModel[indexPath.row].cart_already_status == 1 {
            
            cell.addToCard.setImage(UIImage(named: "Group 33"), for: .normal)
        } else {
            cell.addToCard.setImage(UIImage(named: "Group 24"), for: .normal)
        }
        
        
        
        return cell
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 200 , height: 280)
    }
    
    
//    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
//        return CGSize(width: collectionView.frame.size.width/2 , height: 300)
//    }
    
    
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        delegate.productClick(name: productCollectionModel[indexPath.row].name, image: productCollectionModel[indexPath.row].image, id: productCollectionModel[indexPath.row].productID)
    }
    
  
    
    
//
//    func munsnetwork () {
//        var   quantityDict = [String:String]()
//        for i in 0..<self.myCarts.count{
//            quantityDict[myCarts[i].key] = myCarts[i].quantity
//            
//        }
//        
//        let sessionId = UserDefaults.standard.object(forKey:"wk_token")
//        var requstParams =  [String:Any]()
//        requstParams["wk_token"] = sessionId;
//    
//        do {
//            let jsonSortData =  try JSONSerialization.data(withJSONObject: quantityDict, options: .prettyPrinted)
//            let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
//            requstParams["quantity"] = jsonSortString
//            
//        }
//        catch {
//            print(error.localizedDescription)
//        }
//        
//        
//   
//    }
    
    
    @objc  private func addToCard ( sender : UIButton) {
        
        
        if self.productCollectionModel[sender.tag].cart_already_status == 1 {
            
        } else {
            
            
            // --- --- --
            
            DispatchQueue.main.async{
                
                
//                let dict = JSON(self.productCollectionModel.getOption[sender.tag]);
                
                let specialprice = Double(self.productCollectionModel[sender.tag].specialPrice)
                let productPrice = Double(self.productCollectionModel[sender.tag].price)
                let catalogPrice = Double(self.productCollectionModel[sender.tag].catalog_price)
                
                let options = self.productCollectionModel[sender.tag].options.product_option_value
                
                let sessionId = defaults.object(forKey:"wk_token")
                
                NetworkManager.sharedInstance.showLoader(lotti:false)
                var requstParams = [String:String]();
                
                requstParams["product_id"] = self.productCollectionModel[sender.tag].productID  // self.product_id
                requstParams["wk_token"] = sessionId as? String
                requstParams["quantity"] = self.productCollectionModel[sender.tag].cart_already_status == 1 ? "0" : "1"
                
                let product_option_id = self.productCollectionModel[sender.tag].options.product_option_id ?? ""
                let product_option_value_id = self.productCollectionModel[sender.tag].options.product_option_value?.first?.product_option_value_id ?? ""
                
                if specialprice > 0 || productPrice ?? 0.0 > catalogPrice {
                    requstParams["option[\(product_option_id)]"] = product_option_value_id
                }
                
                NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/addToCart", cuurentView: self.controller ){success,responseObject in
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
                                                                 AnalyticsParameterItemID: self.product_id])
                                Analytics.logEvent("ADD_TO_CART",
                                                   parameters:[AnalyticsParameterItemName: self.productName,
                                                                 AnalyticsParameterItemID: self.product_id])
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
                                        if self.productCollectionModel[sender.tag].cart_already_status == 1{
                                            sender.setImage(#imageLiteral(resourceName: "Group 24"), for: .normal)
                                            self.productCollectionModel[sender.tag].cart_already_status  = 0
                                            // func to remove it from the card
                                        } else {
                                            sender.setImage(#imageLiteral(resourceName: "Group 33"), for: .normal)
                                            self.productCollectionModel[sender.tag].cart_already_status  = 1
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
    
    
    
    
    @objc func addToWishList(sender: UIButton){
        UIView.animate(withDuration: 0.4) {
            sender.layer.transform = CATransform3DMakeScale( 1.4 , 1.4 , 1)
            
            
        } completion: { completed  in
            if completed {
                UIView.animate(withDuration: 0.4) {
                    sender.layer.transform = CATransform3DMakeScale(1, 1, 1)
                    // do here any actionn after animation done !
                    print("hello tap on mee 🖐️ wish list test animattion here 🥳")
                if defaults.object(forKey: "customer_id") != nil{
                    if self.productCollectionModel[sender.tag].isInWishList == 1{
                        sender.setImage(#imageLiteral(resourceName: "Group 6"), for: .normal)
                        self.whichApiToProcess = "removetowishlist"
                        self.productCollectionModel[sender.tag].isInWishList  = 0
                    }else{
                        sender.setImage(#imageLiteral(resourceName: "Group 5"), for: .normal)
                        self.whichApiToProcess = "addtowishlist"
                        self.productCollectionModel[sender.tag].isInWishList  = 1
                    }
                    self.product_id = self.productCollectionModel[sender.tag].productID
                    self.productName = self.productCollectionModel[sender.tag].name
                    self.callingExtraHttpi()
                }else{
                    let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: NetworkManager.sharedInstance.language(key: "loginrequired"), preferredStyle: .alert)
                    let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "CustomerLogin") as? CustomerLogin
                        self.controller.navigationController?.pushViewController(vc!, animated: true)
                    })
                    let cancelBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .default, handler: nil)
                    AC.addAction(okBtn)
                    AC.addAction(cancelBtn)
                    
                    self.controller.present(AC, animated: true, completion: nil)
                }
                    
                }
            }
        }
        
        
        //
        
      
            
    }
    
    
    
    private func addToCard1(productId : String ) {
        DispatchQueue.main.async{
            let sessionId = defaults.object(forKey:"wk_token")
            
            NetworkManager.sharedInstance.showLoader(lotti:  false  )
            var requstParams = [String:String]();
            
            requstParams["product_id"] = productId // self.product_id
            requstParams["wk_token"] = sessionId as? String
            requstParams["quantity"] = "1" //self.quantityValue.text

            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/addToCart", cuurentView: self.controller ){success,responseObject in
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
                                                             AnalyticsParameterItemID: self.product_id])
                            Analytics.logEvent("ADD_TO_CART",
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                             AnalyticsParameterItemID: self.product_id])
                            let data = dict.object(forKey: "total") as! String
                        //    self.tabBarController!.tabBar.items?[3].badgeValue = data.components(separatedBy: " ")[0]
                            if let value = Int(data.components(separatedBy: " ")[0]) {
                                //self.cartIcon.badgeNumber = value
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
    
    
    
    
    func callingExtraHttpi() {
        self.controller.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        let sessionId = defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["product_id"] = self.product_id
        requstParams["wk_token"] = sessionId
        
        NetworkManager.sharedInstance.callingHttpRequest(
            params: requstParams,
            apiname: self.whichApiToProcess == "addtowishlist" ? "catalog/addToWishlist" : "customer/removeFromWishlist",
            cuurentView: self.controller)
        {success,responseObject in
            if success == 1{
                let dict = responseObject as! NSDictionary;
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool;
                    if fault {
                        self.extraLoginRequest()
                    }
                }else{
                    
                    self.controller.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    let dict = JSON(responseObject as! NSDictionary)
                    if dict["error"].intValue == 0{
                        NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                        if self.whichApiToProcess == "addtowishlist" {
                            Analytics.logEvent(AnalyticsEventAddToWishlist,
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.product_id])
                            Analytics.logEvent("ADD_TO_WISHLIST",
                                               parameters:[AnalyticsParameterItemName: self.productName,
                                                           AnalyticsParameterItemID: self.product_id])
                        }
                    }else{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingExtraHttpi()
            }
        }
    }
    
    func extraLoginRequest(){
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
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self.controller){val,responseObject in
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


extension String {
    func toDoubleGetAmount() -> Double? {
        // Remove all non-numeric characters except the decimal separator
        var filteredString = self.filter { "0123456789.".contains($0) }
        
        // Check if the string ends with a "." and remove it
        if filteredString.hasSuffix(".") {
            filteredString.removeLast()
        }
        
        // Convert the filtered string to Double
        return Double(filteredString)
    }
}
