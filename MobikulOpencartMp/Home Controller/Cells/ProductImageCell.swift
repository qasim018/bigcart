//
//  ProductImageCell.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 04/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit
import FirebaseAnalytics

class ProductImageCell: UICollectionViewCell {
    
    @IBOutlet weak var addToCartContainerView: UIView!
    @IBOutlet weak var addToCard: UIButton!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var addToCardImage: UIImageView!
    @IBOutlet weak var productImage: UIImageView!
    @IBOutlet weak var productName: UILabel!
    @IBOutlet weak var productPrice: UILabel!
    @IBOutlet weak var specialPrice: UILabel!
    @IBOutlet weak var discountedPrice: UILabel!
    @IBOutlet weak var wishListButton: UIButton!
    @IBOutlet var saleLabel: UILabel!
    @IBOutlet var arTag: UIImageView!
    
    @IBOutlet weak var ratingView: UIView!
    @IBOutlet weak var ratingLbl: UILabel!
    let defaults = UserDefaults.standard
    var forRecentProduct = false
   // var itemId : String = ""
    var action: (() -> Void)?
    var plusaction: (() -> Void)?
    var munsaction: (() -> Void)?
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
       
     
        //addToCard.isHidden = true
       
//        specialPrice.isHidden = true
        ratingView.isHidden = true
            
       // addToCard.isHidden = false
       
        ratingView.applyGradientToTopView(colours: Colors.STARGRADIENT, locations: nil)
        saleLabel.text = " "+"sale".localized+" "
        saleLabel.layer.cornerRadius = 3;
        saleLabel.layer.masksToBounds = true
        wishListButton.layer.applySketchShadow()
        addToCard.layer.applySketchShadow()
//        addToCardImage.layer.addBasicShadow(cornerRadius: 15)
        saleLabel.textColor = UIColor(named: "MainColor")
        #if DEMO
        saleLabel.backgroundColor = .black
     
        #else
        saleLabel.backgroundColor =  Colors.PRIMARY_COLOR
        #endif
        
        saleLabel.isHidden = true
        specialPrice.textColor = .systemRed
        arTag.isHidden = true
        wishListButton.contentVerticalAlignment = .fill
        wishListButton.contentHorizontalAlignment = .fill
//        addToCard.contentVerticalAlignment = .fill
//        addToCard.contentHorizontalAlignment = .fill
        mainView.layer.cornerRadius = 10
        productImage.layer.cornerRadius = 10
        mainView.layer.shadowColor = UIColor.black.cgColor
        mainView.layer.shadowOffset = CGSize(width: 0, height: 1.0)
        mainView.layer.shadowOpacity = 0.2
        mainView.layer.shadowRadius = 4.0
        
    }
    
    
    
  
    

    
    
    
    
    
    
//    @IBAction func qtyStepAction(_ sender: UIButton) {
//        
//        let value =   Int(qtyTextField.text ?? "1" )
//        switch sender.tag {
//        case 0 :
//            print("test step tag ")
//            print(stepTag)
//          
//            qtyTextField.text = "\((value ?? 0) + 1 )"
//            myCartViewModel.setDataToCartModel(data: "\((value ?? 0) + 1 )", pos: stepTag)
//            updateIndicator.startAnimating()
//            delegate.updateAPICall()
//            
//        case 1 :
//            
//            print("test step tag ")
//            print(stepTag)
//            qtyTextField.text = "\((value ?? 0)  - 1  )"
//            myCartViewModel.setDataToCartModel(data: "\((value ?? 0) - 1 )", pos:  stepTag )
//            updateIndicator.startAnimating()
//            delegate.updateAPICall()
//        default:
//            break
//        }
//    }
//    
    
    
    
    
    
    
    @IBAction func addToCartAction(_ sender: UIButton) {
     
        self.action?()
    }
    
    
    
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        if forRecentProduct {
            shadowBorder()
        } else { //
            
          
//            mainView.layer.borderColor = UIColor(userInterfaceStyleDarkColor: .lightGray, defaultColor: .darkGray).cgColor
//            mainView.backgroundColor = UIColor(named: "MainColor")
            
        }
    }
    
    
    
    
    
//    func addToCard ( qty : String) {
//        NetworkManager.sharedInstance.showLoader(lotti:  false )
//        var requstParams = [String:String]()
//        let sessionId = UserDefaults.standard.object(forKey:"wk_token")
//        requstParams["product_id"] = itemId
//        requstParams["wk_token"] = sessionId as? String
//        requstParams["quantity"] = qty
//        
//        
//        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"cart/addToCart", cuurentView:  ViewController() ){success,responseObject in
//            if success == 1{
//               
//                let dict = responseObject as! NSDictionary;
//                NetworkManager.sharedInstance.dismissLoader()
//                if dict.object(forKey: "fault") != nil{
//                    let fault = dict.object(forKey: "fault") as! Bool;
//                    if fault == true{
//                       self.loginRequest()
//                    
//                        
//                        
//                    }
//                }else{
//                    
//                    self.isUserInteractionEnabled = true
//                    let dict = responseObject as! NSDictionary
//                    if dict.object(forKey: "error") as! Int == 0{
//                        NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict.object(forKey: "message") as! String)
//                        Analytics.logEvent(AnalyticsEventAddToCart,
//                                           parameters:[AnalyticsParameterItemName: self.productName.text ?? "" ,
//                                                       AnalyticsParameterItemID: self.itemId])
//                        Analytics.logEvent("ADD_TO_CART",
//                                           parameters:[AnalyticsParameterItemName: self.productName.text ?? "" ,
//                                                       AnalyticsParameterItemID: self.itemId])
//                        let data = dict.object(forKey: "total") as! String
//                      //  self.tabBarController!.tabBar.items?[3].badgeValue = data.components(separatedBy: " ")[0]
//                        if let value = Int(data.components(separatedBy: " ")[0]) {
//                          //  self.cartIcon.badgeNumber = value
//                        }
//                     
//                        
//                    }else{
//                        NetworkManager.sharedInstance.showWarningSnackBar(msg: dict.object(forKey: "message") as! String)
//                    }
//                }
//            }else if success == 2{
//                NetworkManager.sharedInstance.dismissLoader()
//              //  self.callingHttppApi()
//            }
//        }
//    }
    
  private func loginRequest(){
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
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: ViewController()){val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                self.defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                self.defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                self.defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                self.defaults.synchronize()
               // self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest()
            }
        }
    }
}
