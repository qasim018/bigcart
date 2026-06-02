//
//  OptionsDataModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 18/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

class OptionsDataModel  {
    
    var product_options = [ProductOptionsData]()
    var option_values = [OptionValuesData]()
    
    init?(data : JSON) {
        if let arrObj = data["tab"]["options"]["product_options"].arrayObject    {
            product_options = arrObj.map({(val) -> ProductOptionsData in
                return ProductOptionsData(data: JSON(val))
            })
        }
        
        if let arrObj = data["tab"]["options"]["option_values"].arrayObject    {
            option_values = arrObj.map({(val) -> OptionValuesData in
                return OptionValuesData(data: JSON(val))
            })
        }
    }
    
    func getOptionValues(option_id: String) -> [SubOptionsValuesData]{
        
        var subOptionsValuesDataArr = [SubOptionsValuesData]()
        
        if let index = option_values.firstIndex(where:{$0.option_id == option_id}){
            subOptionsValuesDataArr = option_values[index].option_values
        }else{}
        
        return subOptionsValuesDataArr
    }
    
    func getOptionName(option_id : String, option_value_id: String) -> String   {
        
        if let index = option_values.firstIndex(where:{$0.option_id == option_id}){
            if let subIndex = option_values[index].option_values.firstIndex(where: {$0.option_value_id == option_value_id}){
                return option_values[index].option_values[subIndex].name
            }
        }
        
        return ""
    }
    
}

struct OptionValuesData {
    var option_id : String = ""
    var option_values = [SubOptionsValuesData]()
    
    init() {
    }
    
    init(data: JSON) {
        option_id = data["option_id"].stringValue
        
        if let arrObj = data["option_values"].arrayObject    {
            option_values = arrObj.map({(val) -> SubOptionsValuesData in
                return SubOptionsValuesData(data: JSON(val))
            })
        }
    }
}

struct SubOptionsValuesData {
    var image : String = ""
    var name : String = ""
    var option_value_id : String = ""
    
    init() {
    }
    
    init(data: JSON) {
        image = data["image"].stringValue
        name = data["name"].stringValue
        option_value_id = data["option_value_id"].stringValue
    }
}

struct ProductOptionsData {
    var name : String = ""
    var option_id : String = ""
    var product_option_id : String = ""
    var required : Bool = false
    var type : String = ""
    var product_option_value = [ProductOptionValueData]()
    
    //in case of date/datetime/time/text/textarea
    var option_value : String = ""
    
    init() {
    }
    
    init(data: JSON) {
        name = data["name"].stringValue
        option_id = data["option_id"].stringValue
        product_option_id = data["product_option_id"].stringValue
        let status = data["required"].stringValue
        required = status == "1" || status == "true"
        type = data["type"].stringValue
        option_value = data["option_value"].stringValue
        
        if let arrObj = data["product_option_value"].arrayObject    {
            product_option_value = arrObj.map({(val) -> ProductOptionValueData in
                return ProductOptionValueData(data: JSON(val))
            })
        }
    }
}

struct ProductOptionValueData {
    
    var option_value_id : String = ""
    var points : String = ""
    var points_prefix : String = ""
    var price : String = ""
    var price_prefix : String = ""
    var product_option_value_id : String = ""
    var quantity : String = ""
    var subtract : Bool = false
    var weight : String = ""
    var weight_prefix : String = ""
    
    init() {
    }
    
    init(data: JSON) {
        option_value_id = data["option_value_id"].stringValue
        points = data["points"].stringValue
        points_prefix = data["points_prefix"].stringValue
        price = data["price"].stringValue
        price_prefix = data["price_prefix"].stringValue
        product_option_value_id = data["product_option_value_id"].stringValue
        quantity = data["quantity"].stringValue
        subtract = data["subtract"].boolValue
        weight = data["weight"].stringValue
        weight_prefix = data["weight_prefix"].stringValue
    }
}
