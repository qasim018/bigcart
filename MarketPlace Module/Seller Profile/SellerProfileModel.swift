//
//  SellerProfileModel.swift
//  OpenCartApplication
//
//  Created by shobhit on 05/09/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class SellerProfileExtraData: NSObject {
    var companyDescription: String
    var shortProfileDescription: String
    var profileTxt: String
    var aboutStoreTxt: String
    var weAreFrom: String
    var country: String
    var averageRatingTxt: String
    var avatarImgUrl: String
    var companyBannerUrl: String
    var reviewsTxt: String
    var priceTxt: String
    var valueTxt: String
    var qualityTxt: String
    var noReviewsTxt: String
    var productReviewsTxt: String
    var sellerProfileData: SellerProfileData?
    
    
    init(data : JSON) {
        self.companyDescription = data["companydescription"].stringValue
        self.shortProfileDescription = data["shortprofile"].stringValue
        self.profileTxt = data["text_profile"].stringValue
        self.aboutStoreTxt = data["text_store"].stringValue
        self.weAreFrom = data["text_from"].stringValue
        self.country = data["country"].stringValue
        self.averageRatingTxt = data["text_average"].stringValue
        self.avatarImgUrl = data["avatar"].stringValue
        self.companyBannerUrl = data["companybanner"].stringValue
        self.reviewsTxt = data["text_reviews"].stringValue
        self.priceTxt = data["text_price"].stringValue
        self.valueTxt = data["text_value"].stringValue
        self.qualityTxt = data["text_quality"].stringValue
        self.noReviewsTxt = data["text_no_reviews"].stringValue
        self.productReviewsTxt = data["text_product_reviews"].stringValue
        sellerProfileData = SellerProfileData(data: data)
    }
    
    struct SellerProfileData {
        var companyName: String
        var facebookId: String
        var twitterID: String
        var average_rating: Float
        var email: String
        var telephone: String
        var contact_status: Bool
        var email_status: Bool
        var telephone_status: Bool
        
        init(data: JSON) {
           
            companyName = data["companyname"].stringValue
            facebookId = data["facebookid"].stringValue
            twitterID = data["twitterid"].stringValue
            average_rating = data["average_rating"].floatValue
            email = data["email"].stringValue
            telephone = data["telephone"].stringValue
            contact_status = data["contact_status"].boolValue
            email_status = data["email_status"].boolValue
            telephone_status = data["telephone"].boolValue
        }
    }
}




struct  Review_attributes{
    var rating: String
    var title: String
    
    init(data:JSON) {
        self.rating = data["rating"].stringValue
        self.title = data["title"].stringValue
    }
}


class FeedbacksReviewsModel{
    var nickName: String
    var date: String
    var review: String
    var review_attributes = [Review_attributes]()
    
    init(data : JSON) {
        self.nickName = data["nickname"].stringValue
        self.date = data["createdate"].stringValue
        self.review = data["review"].stringValue
        if let result = data["review_attributes"].array{
            review_attributes = result.map({ (value) -> Review_attributes in
                Review_attributes(data:value)
            })
        }
    }
}


class SellerProducts:NSObject{
    var imageUrl: String!
    var productName: String!
    var price: String!
    var productId: String!
    var hasoption: Int!
    var specialPrice: Int
    var formatted_special: String
    var dominant_color: String
    var wishlist_status: Bool
    var options:OptionsObj
    var catalog_price: Int
    var cart_already_status: Bool
    
    init(data:JSON) {
        imageUrl = data["thumb"].stringValue
        productName = data["name"].stringValue
        price = data["price"].stringValue
        productId = data["product_id"].stringValue
        hasoption = data["hasOption"].intValue
        self.specialPrice = data["special"].intValue
        self.formatted_special = data["formatted_special"].stringValue
        self.dominant_color = data["dominant_color"].stringValue
        wishlist_status = data["wishlist_status"].boolValue
        self.options = OptionsObj(data: data["options"])
        catalog_price = data["catalog_price"].intValue
        cart_already_status = data["cart_already_status"].boolValue
    }
}


class ProductsReviewsModel{
    var author: String
    var date: String
    var productName: String
    var rating: String
    var message: String
    
    init(data : JSON) {
        self.author = data["author"].stringValue
        self.date = data["date_added"].stringValue
        self.productName = data["name"].stringValue
        self.rating = data["rating"].stringValue
        self.message = data["text"].stringValue
    }
}


class SellerProfileViewModel:NSObject {
    var sellerProfileDataModel:SellerProfileExtraData!
    var feedbacksReviewsDataModel = [FeedbacksReviewsModel]()
    var productsReviewsDataModel = [ProductsReviewsModel]()
    var sellerproducts = [SellerProducts]()
    var profileViewController:SellerProfileController!
    var sellerId: String = ""
    
    init(data:JSON) {
        for i in 0..<data["feedbacks"].count{
            let dict = data["feedbacks"][i];
            feedbacksReviewsDataModel.append(FeedbacksReviewsModel(data: dict))
        }
        
        for i in 0..<data["reviews"].count{
            let dict = data["reviews"][i];
            productsReviewsDataModel.append(ProductsReviewsModel(data: dict))
        }
        
        for i in 0..<data["products"].count{
            let dict = data["products"][i];
            sellerproducts.append(SellerProducts(data: dict))
        }
        
        self.sellerProfileDataModel = SellerProfileExtraData(data: data)
    }
}


extension SellerProfileViewModel : UITableViewDelegate , UITableViewDataSource {
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return 3 ;
        
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0{
            let cell:SellerProfileTopViewCell = tableView.dequeueReusableCell(withIdentifier: "SellerProfileTopViewCell") as! SellerProfileTopViewCell
            cell.bannerImage.loadImageFrom(url:sellerProfileDataModel.companyBannerUrl  , dominantColor: "fffff")
            cell.sellerProfileImage.loadImageFrom(url:sellerProfileDataModel.avatarImgUrl , dominantColor: "fffff")
            cell.sellerProfileData = sellerProfileDataModel.sellerProfileData
            cell.sellerName.text = sellerProfileDataModel.sellerProfileData?.companyName
            return cell
        }else if indexPath.section == 1{
            let cell:SellerProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: "SellerProductTableViewCell") as! SellerProductTableViewCell
            cell.sellerproducts = sellerproducts
            cell.delegate = profileViewController
            cell.controller = profileViewController
            cell.sellerId = self.sellerId
            cell.productCollectionView.reloadData()
            return cell
        }else{
            let cell:SellerContactTableViewCell = tableView.dequeueReusableCell(withIdentifier: "SellerContactTableViewCell") as! SellerContactTableViewCell
            cell.delegate = profileViewController
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 320
        } else {
            return UITableView.automaticDimension
        }
    }
    
}
