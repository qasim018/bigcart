//
//  ShipmentMethodModel.swift
//  OpenCartApplication
//
//  Created by Kunal Parsad on 01/09/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class ShipmentMethodModel: NSObject {
    var shipmentCode:String!
    var shipmentTitle:String!
    var shipmentCost:String!
    var shipNewTitle : String?
    var shipSeellerId : String?
    var selected : Bool = false
    
    init(data:JSON) {
        shipmentCode = data["code"].stringValue
        shipmentTitle = data["title"].stringValue
        shipmentCost = data["text"].stringValue
        shipNewTitle = data["products"].stringValue
        shipSeellerId = data["seller_id"].stringValue
    }
}

class ShipmentMethodViewModel:NSObject{
    
    var shipmentMethodModel = [ShipmentMethodModel]()
   
    var errorMessage : String = ""
    var commentMessage:String = ""
    
    init(data:JSON) {
        
        //        for i in 0..<data["shippingMethods"]["shipping_methods"].count{
        //            var dict = data["shippingMethods"]["shipping_methods"][i]
        //            for (key,_):(String,JSON) in dict["quote"]{
        //                shipmentMethodModel.append(ShipmentMethodModel(data:dict["quote"][key]))
        //            }
        //        }
        
        
        
        for i in 0..<data["shippingMethods"]["shipping_methods"].count{
            let dict = data["shippingMethods"]["shipping_methods"][i]
            errorMessage = dict["error"].stringValue
            for j in 0..<dict["quote"].count{
                shipmentMethodModel.append(ShipmentMethodModel(data:dict["quote"][j]))
            }
        }
    }
    var getShipmentMethod:Array<ShipmentMethodModel>{
        
        return shipmentMethodModel
    }
}

