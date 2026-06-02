//
//  SellerOrderdetailsModel.swift
//  OpenCartMpV3
//
//  Created by kunal on 10/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import Foundation

struct SellerOrderDetailsModel {
    var paymentAddress:String = ""
    var shippingAddress:String = ""
    var paymentMethod:String = ""
    var shippingMethod:String = ""
    
    init(data : JSON) {
        self.paymentAddress = data["data"]["payment_address"].stringValue.html2String
        self.shippingAddress = data["data"]["shipping_address"].stringValue.html2String
        self.paymentMethod = data["data"]["payment_method"].stringValue
        self.shippingMethod = data["data"]["shipping_method"].stringValue
    }
}


class SellerOrdersProductModel{
    var name: String
    var model: String
    var price: String
    var quantity: String
    var subTotal: String
    var order_product_status_name: String
    var order_product_status: Int
    var tracking: String
    var paid_status: String
    var product_id: String
    var option = [OptionModel]()
    
    init(data : JSON) {
        self.name = data["name"].stringValue
        self.model = data["model"].stringValue
        self.price = data["price"].stringValue
        self.quantity = data["quantity"].stringValue
        self.subTotal = data["total"].stringValue
        paid_status = data["paid_status"].stringValue
        order_product_status_name = data["order_product_status_name"].stringValue
        tracking = data["tracking"].stringValue
        order_product_status = data["order_product_status"].intValue
        product_id = data["product_id"].stringValue
        
        
        if let arrayData = data["option"].arrayObject{
            option =  arrayData.map({(value) -> OptionModel in
                return  OptionModel(data:JSON(value))
            })
        }
    }
    
}


class SellerOrderTotal{
    var text:String = ""
    var title:String = ""
    
    init(data : JSON) {
        self.text = data["text"].stringValue
        self.title = data["title"].stringValue
    }
}


class SellerOrderStatusSequence{
    var name: String
    var order_status_id: Int
    
    init(data:JSON) {
        name = data["name"].stringValue
        order_status_id = data["order_status_id"].intValue
    }
}

class SellerOrderDetailsViewModel{
    var sellerOrderDetailsModel: SellerOrderDetailsModel!
    var sellerOrderproduct = [SellerOrdersProductModel]()
    var totalsDataModel = [SellerOrderTotal]()
    var sellerOrderStatusSequence = [SellerOrderStatusSequence]()
    var order_statusID: Int
    var orderStatus: String
    var order_modify_status: Bool
    var cancel_order_status: Int
    var complete_order_status: Int
    var invoice_link: String
    
    init(data:JSON) {
        sellerOrderDetailsModel = SellerOrderDetailsModel(data:data)
        
        cancel_order_status = data["data"]["cancel_order_status"].intValue
        complete_order_status = data["data"]["complete_order_status"].intValue

        if  let arrayData = data["data"]["products"].array{
            sellerOrderproduct =  arrayData.map({(value) -> SellerOrdersProductModel in
                return  SellerOrdersProductModel(data:value)
            })
        }
        
        if let arrayData1 = data["data"]["marketplace_order_status_sequence"].array{
            sellerOrderStatusSequence =  arrayData1.map({(value) -> SellerOrderStatusSequence in
                return  SellerOrderStatusSequence(data:value)
            })
        }
        
        for i in 0..<data["data"]["totals"].count{
            let dict = data["data"]["totals"][i];
            totalsDataModel.append(SellerOrderTotal(data: dict))
        }
        
        order_statusID = data["data"]["order_status_id"].intValue
        self.orderStatus = data["data"]["order_status"].stringValue
        self.order_modify_status = data["data"]["order_modify_status"].stringValue == "true" ? true : false
        invoice_link = data["data"]["invoice_link"].stringValue
    }
}
