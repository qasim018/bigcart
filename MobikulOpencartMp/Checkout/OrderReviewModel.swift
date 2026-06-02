//
//  OrderReviewModel.swift
//  OpenCartApplication
//
//  Created by Kunal Parsad on 01/09/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class OrderReviewModel: NSObject {
    var productName:String!
    var productId : String?
    var model:String!
    var price:String!
    var priceNum : Double!
    var quantity:String!
    var option = [OptionModel]()
    var tax:String!
    var subTotal:String = ""
    var image:String = ""
    var total : Double?
    
    init(data:JSON){
        self.productId =  data["product_id"].stringValue
        self.productName = data["name"].stringValue
        self.model = data["model"].stringValue
        self.price = data["price_text"].stringValue
        self.priceNum = data["price"].doubleValue
        self.quantity = data["quantity"].stringValue
        let tx = data["tax"].stringValue
        self.tax = (tx == "0" || tx == "false" ) ? "" : tx
        self.subTotal = data["total_text"].stringValue
        self.image = data["image"].stringValue
        self.total = data["total"].doubleValue
        if let arrayData = data["option"].arrayObject{
            option =  arrayData.map({(value) -> OptionModel in
                return  OptionModel(data:JSON(value))
            })
        }
    }
}

class OrderTotalAmount:NSObject{
    var title:String!
    var value:String!
    var text:String!
   
    
    init(data:JSON) {
        self.title = data["title"].stringValue
        self.value = data["value"].stringValue
        self.text = data["text"].stringValue
       
    }
}


class TotallAmount:NSObject{
    var title:String!
    var value:String!
    var text:String!
    var code : String!
    
    init(data:JSON) {
        self.title = data["title"].stringValue
        self.value = data["value"].stringValue
        self.text = data["text"].stringValue
        self.code = data["code"].stringValue
    }
}




class OrderReviewViewModel {
    var orderReviewModel = [OrderReviewModel]()
    var orderTotalAmount = [OrderTotalAmount]()
    var totallAmount = [TotallAmount]()
    var billingAddress: String
    var shippingAddress: String
    var paymentMethod: String
    var shipmentMethod: String
    var bank_instruction: String
    var paymentURL: String
    var successURL: String
    var failureURL: String
    var total : Double
    var orderId : String
    var email : String
    var name : String
    var phone : String
    var postalCode : String
    var city : String
    var zone : String
    var firstName : String
    var secName : String

    
    init(data:JSON){
        bank_instruction = data["continue"]["bank_instruction"].stringValue
        if bank_instruction != "" {
            bank_instruction += "\n" + "Your order will not ship until we receive payment.".localized
        }
        
        for i in 0..<data["continue"]["order_details"]["products"].count{
            let dict = data["continue"]["order_details"]["products"][i];
            orderReviewModel.append(OrderReviewModel(data: dict))
        }
        
        for i in 0..<data["continue"]["totals"].count{
            let dict = data["continue"]["totals"][i]
            orderTotalAmount.append(OrderTotalAmount(data: dict))
        }
        totallAmount.removeAll()
        for i in 0..<data["continue"]["order_details"]["totals"].count{
            let dict = data["continue"]["order_details"]["totals"][i]
            print("================== ")
            print(dict)
            totallAmount.append(TotallAmount(data: dict))
        }
        
        billingAddress = data["continue"]["order_details"]["firstname"].stringValue+" "+data["continue"]["order_details"]["lastname"].stringValue+"\n"+data["continue"]["order_details"]["payment_company"].stringValue+"\n"+data["continue"]["order_details"]["payment_address_1"].stringValue+","+data["continue"]["order_details"]["payment_postcode"].stringValue+","+data["continue"]["order_details"]["payment_city"].stringValue+"\n"+data["continue"]["order_details"]["payment_zone"].stringValue+","+data["continue"]["order_details"]["payment_country"].stringValue
        
        paymentMethod = data["continue"]["order_details"]["payment_method"].stringValue
        
        shippingAddress = data["continue"]["order_details"]["shipping_firstname"].stringValue+" "+data["continue"]["order_details"]["shipping_lastname"].stringValue+"\n"+data["continue"]["order_details"]["shipping_company"].stringValue+"\n"+data["continue"]["order_details"]["shipping_address_1"].stringValue+","+data["continue"]["order_details"]["shipping_postcode"].stringValue+","+data["continue"]["order_details"]["shipping_city"].stringValue+"\n"+data["continue"]["order_details"]["shipping_zone"].stringValue+","+data["continue"]["order_details"]["shipping_country"].stringValue
        
        shipmentMethod = data["continue"]["order_details"]["shipping_method"].stringValue
        // check the following
        self.paymentURL = data["continue"]["apgsenangpay"]["apgsenangpay_url"].stringValue
        successURL = data["continue"]["apgsenangpay"]["apgsenangpay_success"].stringValue
        failureURL = data["continue"]["apgsenangpay"]["apgsenangpay_cancel"].stringValue
        // end
        
        
        // added
        total = data["continue"]["order_details"]["total"].doubleValue
        orderId = data["continue"]["order_id"].stringValue
        email = data["continue"]["order_details"]["email"].stringValue
        name = data["continue"]["order_details"]["firstname"].stringValue + " " +  data["continue"]["order_details"]["lastname"].stringValue
        
        firstName = data["continue"]["order_details"]["firstname"].stringValue
        secName = data["continue"]["order_details"]["lastname"].stringValue
        
        
        phone =  data["continue"]["order_details"]["telephone"].stringValue
        postalCode = data["continue"]["order_details"]["shipping_postcode"].stringValue   //shipping_postcode
        city = data["continue"]["order_details"]["shipping_city"].stringValue
        zone = data["continue"]["order_details"]["shipping_zone"].stringValue
        

        
     
        
    }
    
    var getTotalProducts:Array<OrderReviewModel>{
        return orderReviewModel
    }
    
    var getTotalAmount:Array <OrderTotalAmount>{
        return orderTotalAmount
    }
    
    var getallAmount:Array <TotallAmount>{
        return totallAmount
    }
    
    var getBillingAddress:String{
        return billingAddress
    }
    var getShippingAdress:String{
        return shippingAddress
    }
    
    var getPaymentMethodData:String{
        return paymentMethod
    }
    var getShipmentMethodData:String{
        return shipmentMethod
    }
}

class TabbyIntegrationData {
    var postalCode : String = ""
    var city : String = ""
    var itemsCount : Int = 0
    var cardId : String = ""
    var clientEmail : String = ""
    var clientPhone : String = ""
    var clientName : String = ""
    var totalAmount : Double = 0.0
    var address : String = ""
    var addedAt : String = ""
    var loyality : Bool = false
    var allItemsString : [String] = []
    var productsArray : [OrderItem] = []
}
