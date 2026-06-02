//
//  SellerProductTableViewCell.swift
//  OpenCartMpV3
//
//  Created by kunal on 06/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//
import FirebaseAnalytics
import UIKit

class SellerProductTableViewCell: UITableViewCell {
    
    @IBOutlet weak var sellerCollectionLabel: UILabel!
    @IBOutlet weak var productCollectionView: UICollectionView!
    @IBOutlet weak var collectionViewHeight: NSLayoutConstraint!
    @IBOutlet var viewAllButton: UIButton!
    
    var sellerproducts = [SellerProducts]()
    var delegate:ProductViewControllerHandlerDelegate!
    var controller:UIViewController!
    var sellerId:String = ""
    
    override func awakeFromNib() {
        super.awakeFromNib()
        collectionViewHeight.constant = 20
        productCollectionView.register(UINib(nibName: "ProductImageCell", bundle: nil), forCellWithReuseIdentifier: "productimagecell")
        productCollectionView.delegate = self
        productCollectionView.dataSource = self
        sellerCollectionLabel.text = "sellercollection".localized
        viewAllButton.setTitle("viewall".localized, for: .normal)
//        viewAllButton.tintColor = UIColor(named: "MainColor")
//        viewAllButton.setTitleColor( UIColor(named: "MainColor"), for: .normal)
//        if  L102Language.currentAppleLanguage().contains("en") {
//            viewAllButton.setImage( UIImage(systemName: "chevron.right"), for: .normal)
//        } else {
//            viewAllButton.setImage( UIImage(systemName: "chevron.left"), for: .normal)
//        }

        
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    
    @IBAction func viewAllClick(_ sender: UIButton) {
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "SellerProductCollectionController") as? SellerProductCollectionController
        vc?.id = self.sellerId
        controller.navigationController?.pushViewController(vc!, animated: true)
    }
    
    
    
    @objc  private func addToCard ( sender : UIButton) {
        
        let obj = sellerproducts
        
        if !obj[sender.tag].cart_already_status {
            
            
            // --- --- --
            
            DispatchQueue.main.async{
                
                
//                let dict = JSON(self.productCollectionModel.getOption[sender.tag]);
                
                let specialprice = Double(obj[sender.tag].specialPrice)
                let productPrice = Double(obj[sender.tag].price)
                let catalogPrice = Double(obj[sender.tag].catalog_price)
                
                let options = obj[sender.tag].options.product_option_value
                
                let sessionId = defaults.object(forKey:"wk_token")
                
                NetworkManager.sharedInstance.showLoader(lotti:false)
                var requstParams = [String:String]();
                
                requstParams["product_id"] = obj[sender.tag].productId
                requstParams["wk_token"] = sessionId as? String
                requstParams["quantity"] = obj[sender.tag].cart_already_status == true ? "0" : "1"
                
                let product_option_id = obj[sender.tag].options.product_option_id ?? ""
                let product_option_value_id = obj[sender.tag].options.product_option_value?.first?.product_option_value_id ?? ""
                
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
                                                   parameters:[AnalyticsParameterItemName: obj[sender.tag].productName ?? "",
                                                                 AnalyticsParameterItemID: obj[sender.tag].productId ?? ""])
                                Analytics.logEvent("ADD_TO_CART",
                                                   parameters:[AnalyticsParameterItemName: obj[sender.tag].productName ?? "",
                                                                 AnalyticsParameterItemID: obj[sender.tag].productId ?? ""])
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
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self.controller){val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                defaults.synchronize();
//                self.callingExtraHttpi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.extraLoginRequest()
            }
        }
    }
    
    
    
}

//MARK:- UICollectionView Methods
extension SellerProductTableViewCell: UICollectionViewDelegate, UICollectionViewDataSource , UICollectionViewDelegateFlowLayout{
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        if sellerproducts.count > 0{
            return sellerproducts.count
        }else{
            let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: collectionView.bounds.size.width, height: collectionView.bounds.size.height))
            messageLabel.text = NetworkManager.sharedInstance.language(key: "noproductsavailble")
            messageLabel.textColor = UIColor.black
            messageLabel.numberOfLines = 0;
            messageLabel.textAlignment = .center;
            messageLabel.font = UIFont(name: REGULARFONT, size: 15)
            messageLabel.sizeToFit()
        //    collectionView.backgroundView = messageLabel;
            self.collectionViewHeight.constant = 100
            return 0
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "productimagecell", for: indexPath) as! ProductImageCell
        cell.layer.cornerRadius = 8
        cell.productImage.loadImageFrom(url:sellerproducts[indexPath.row].imageUrl , dominantColor: sellerproducts[indexPath.row].dominant_color)
        cell.productName.text = sellerproducts[indexPath.row].productName
        cell.productPrice.text = sellerproducts[indexPath.row].price
        cell.wishListButton.tag = indexPath.row
        cell.wishListButton.addTarget(self, action: #selector(addToWishList(sender:)), for: .touchUpInside)
        cell.wishListButton.isUserInteractionEnabled = true
        if sellerproducts[indexPath.row].wishlist_status {
            cell.wishListButton.setImage( UIImage(named:"Group 5"), for: .normal)
        }else{
            cell.wishListButton.setImage( UIImage(named:"Group 6"), for: .normal)
        }
        
        cell.addToCard.tag = indexPath.row
        cell.addToCard.addTarget(self, action: #selector(addToCard(sender:)), for: .touchUpInside)
         
        if sellerproducts[indexPath.row].cart_already_status {
            cell.addToCard.setImage(UIImage(named: "Group 33"), for: .normal)
        } else {
            cell.addToCard.setImage(UIImage(named: "Group 24"), for: .normal)
        }
        
        
        cell.layoutIfNeeded()
        
        if sellerproducts[indexPath.row].specialPrice != 0  && (sellerproducts[indexPath.row].specialPrice) > 0{
            cell.specialPrice.isHidden = false;
            cell.productPrice.text =  sellerproducts[indexPath.row].formatted_special
            let attributeString = NSMutableAttributedString(string: sellerproducts[indexPath.row].price)
            attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
            cell.specialPrice.attributedText = attributeString
        }

        self.collectionViewHeight.constant = self.productCollectionView.contentSize.height
        return cell
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.size.width/2 - 16 , height: collectionView.frame.size.width/2 + 70)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        delegate.productClick(name: sellerproducts[indexPath.row].productName, image: sellerproducts[indexPath.row].imageUrl, id: sellerproducts[indexPath.row].productId)
    }
    @objc func addToWishList(sender: UIButton){
        delegate.addToWishList(productID: sellerproducts[sender.tag].productId, type: "",name: sellerproducts[sender.tag].productName)
    }
    
    
    
    
    //    @objc func addToCart(sender: UIButton){
    //        delegate.addToCart(productId:sellerproducts[sender.tag].productId , hasOption: sellerproducts[sender.tag].hasoption, image: sellerproducts[sender.tag].imageUrl,name:sellerproducts[sender.tag].productName)
    //
    //    }
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
}
