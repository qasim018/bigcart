//
//  SellModel.swift
//  OpenCartApplication
//
//  Created by shobhit on 30/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class SellModel: NSObject {
    var backGroundColor: String
    var companyName: String
    var countryName: String
    var customerId: String
    var name: String
    var imageURl: String
    var totalProduct: String
    var dominant_color: String
    
    init(data:JSON) {
        backGroundColor = data["backgroundcolor"].stringValue
        companyName = data["companyname"].stringValue
        countryName = data["country"].stringValue
        customerId = data["customer_id"].stringValue
        name = data["name"].stringValue
        imageURl = data["thumb"].stringValue
        totalProduct = data["total_products"].stringValue
        dominant_color = data["dominant_color"].stringValue
    }

}


class LatestProducts:NSObject{
    var sellerIcon:String!
    var backgroundColor:String!
    var countryName:String!
    var sellerName:String!
    var productId:String!
    var imageUrl:String!
    var productName:String!
    var productprice:String!
    var tax:String!
    var specialPrice:Int = 0
    var formatted_special:String = ""
    
    init(data:JSON) {
        self.sellerIcon = data["avatar"].stringValue
        self.backgroundColor = data["backgroundcolor"].stringValue
        self.countryName = data["country"].stringValue
        self.sellerName = data["seller_name"].stringValue
        self.productId = data["product_id"].stringValue
        self.imageUrl = data["thumb"].stringValue
        self.productName = data["name"].stringValue
        self.productprice = data["price"].stringValue
        let tx = data["tax"].stringValue
        self.tax = (tx == "0" || tx == "false" ) ? "" : tx
        self.specialPrice = data["special"].intValue
        self.formatted_special = data["formatted_special"].stringValue
        
    }
    
}



class SellViewModel{
    var sellModel = [SellModel]()
    var latestProduct = [LatestProducts]()
    
    init(data:JSON) {
        
        for i in 0..<data["data"]["partners"].count{
            let dict = data["data"]["partners"][i];
            sellModel.append(SellModel(data: dict))
        }
   
        for i in 0..<data["data"]["latest"].count{
            let dict = data["data"]["latest"][i];
            latestProduct.append(LatestProducts(data: dict))
        }
    }
    
    
    var getPartnerData:Array<SellModel>{
        return sellModel
    }

    var getLatestProductsData:Array<LatestProducts>{
        return latestProduct
    }


}
