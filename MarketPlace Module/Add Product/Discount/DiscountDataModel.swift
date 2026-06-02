//
//  DiscountDataModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 04/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

class DiscountDataModel {
    
    var customer_groups = [CustomerGroupsDiscount]()
    var product_discounts = [ProductDiscountsData]()
    
    init?(data:JSON) {
        
        if let arrObj = data["tab"]["discount"]["customer_groups"].arrayObject    {
            customer_groups = arrObj.map({(val) -> CustomerGroupsDiscount in
                return CustomerGroupsDiscount(data: JSON(val))
            })
        }
        
        if let arrObj = data["tab"]["discount"]["product_discounts"].arrayObject    {
            product_discounts = arrObj.map({(val) -> ProductDiscountsData in
                return ProductDiscountsData(data: JSON(val))
            })
        }
    }
    
    
    func getCustomerGroupNameFromId(customerGroupId: String) -> String  {
        
        if let index = customer_groups.firstIndex(where:{$0.customer_group_id == customerGroupId}){
            return customer_groups[index].name
        }else{
            return ""
        }
    }
}

class ProductDiscountsData  {
    var customer_group_id : String = ""
    var customer_group_name : String = ""
    var date_end : String = ""
    var date_start : String = ""
    var price : String = ""
    var priority : String = ""
    var product_discount_id : String = ""
    var product_id : String = ""
    var quantity : String = ""
    
    init() {
        customer_group_id = ""
        customer_group_name = ""
        date_end = ""
        date_start = ""
        price = ""
        priority = ""
        product_discount_id = ""
        product_id = ""
        quantity = ""
    }
    
    init(data: JSON) {
        customer_group_id = data["customer_group_id"].stringValue
        date_end = data["date_end"].stringValue
        date_start = data["date_start"].stringValue
        price = data["price"].stringValue
        priority = data["priority"].stringValue
        product_discount_id = data["product_discount_id"].stringValue
        product_id = data["product_id"].stringValue
        quantity = data["quantity"].stringValue
    }
}


struct CustomerGroupsDiscount {
    
    var approval : String = ""
    var customer_group_id : String = ""
    var description : String = ""
    var language_id : String = ""
    var name : String = ""
    var sort_order : String = ""
    
    init(data: JSON) {
        approval = data["approval"].stringValue
        customer_group_id = data["customer_group_id"].stringValue
        description = data["description"].stringValue
        language_id = data["language_id"].stringValue
        name = data["name"].stringValue
        sort_order = data["sort_order"].stringValue
    }
}
