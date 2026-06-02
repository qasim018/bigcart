//
//  BillingAddressModel.swift
//  OpenCartApplication
//
//  Created by Kunal Parsad on 31/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class BillingAddressModel: NSObject {
    var addressId:String!
    var addressData:String!
    var addressWithoutSpace:String?
    var postcode:String!
    var city:String
    var clientName :String
    
    init(data:JSON) {
        self.addressId = data["address_id"].stringValue
        self.addressData = data["address"]["firstname"].stringValue+" "+data["address"]["lastname"].stringValue+"\n"+data["address"]["company"].stringValue+"\n"+data["address"]["address_1"].stringValue+","+data["address"]["postcode"].stringValue+","+data["address"]["city"].stringValue+"\n"+data["address"]["zone"].stringValue+","+data["address"]["country"].stringValue
        
        self.addressWithoutSpace =  data["address"]["company"].stringValue+" "+data["address"]["address_1"].stringValue+","+data["address"]["postcode"].stringValue+","+data["address"]["city"].stringValue+" "+data["address"]["zone"].stringValue+","+data["address"]["country"].stringValue
        self.postcode = data["address"]["postcode"].stringValue
        self.city = data["address"]["city"].stringValue
        self.clientName =  data["address"]["firstname"].stringValue+" "+data["address"]["lastname"].stringValue

    }
    
    
    
}

class BillingCountryModel: NSObject {
    var countryId:String = ""
    var countryName:String = ""
    var zoneArr:Array<Any>!
    
    
    init(data: JSON) {
        self.countryId = data["country_id"].stringValue
        self.countryName = data["name"].stringValue
        self.zoneArr = data["zone"].arrayObject!
        
        
    }
}





class BillingAddressViewModel:NSObject{
    var biilingAddressModel = [BillingAddressModel]()
    var billingCountryData = [BillingCountryModel]()
    var isShippingRequired:Int = 1
    var countryID:String = ""
    var address_id: String
    var defaultSelectedIndex = 0
    
    init(data:JSON){
        for i in 0..<data["paymentAddress"]["addresses"].count{
            let dict = data["paymentAddress"]["addresses"][i];
            biilingAddressModel.append(BillingAddressModel(data: dict))
        }
        
        for i in 0..<data["guest"]["countryData"].count{
            let dict = data["guest"]["countryData"][i];
            billingCountryData.append(BillingCountryModel(data: dict))
        }
        
        isShippingRequired = data["shipping_required"].intValue
        self.countryID = data["guest"]["country_id"].stringValue
        address_id = data["paymentAddress"]["address_id"].stringValue
        
        for (indx, ba) in biilingAddressModel.enumerated() {
            if ba.addressId == address_id {
                defaultSelectedIndex = indx
                break
            }
        }
    }
    
    var getBillingAddressData:Array<BillingAddressModel>{
        return biilingAddressModel;
    }
    
    var getCountryData:Array<BillingCountryModel>{
        return billingCountryData
    }
    
}

