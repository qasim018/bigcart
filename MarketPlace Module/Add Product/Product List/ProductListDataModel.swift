//
//  ProductListDataModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 11/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

struct ProductListDataModel{
    
    var product_id : String = ""
    var thumb : String = ""
    var name : String = ""
    var quantity : String = ""
    var sold : String = ""
    var totalearn : String = ""
    var price : String = ""
    var model : String = ""
    var status : Bool = false
    
    init(data: JSON) {
        product_id = data["product_id"].stringValue
        thumb = data["thumb"].stringValue
        name = data["name"].stringValue
        quantity = data["quantity"].stringValue
        sold = data["sold"].stringValue
        totalearn = data["totalearn"].stringValue
        price = data["price"].stringValue
        model = data["model"].stringValue
        if data["status"].intValue == 1{
          status = true
        }
    }
}
