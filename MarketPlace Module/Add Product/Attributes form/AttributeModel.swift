//
//  AttributeModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 03/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

class AttributeModel    {
    
    var languages = [AttributeLanguageDataModel]()
    var product_attributes = [ProductAttributesDataModel]()
    
    init?(data: JSON) {
        
        if let arrObj = data["tab"]["attribute"]["languages"]["languages"].arrayObject  {
            languages = arrObj.map({(val) -> AttributeLanguageDataModel in
                return AttributeLanguageDataModel(data: JSON(val))
            })
        }
        
        if let arrObj = data["tab"]["attribute"]["product_attributes"].arrayObject  {
            product_attributes = arrObj.map({(val) -> ProductAttributesDataModel in
                return ProductAttributesDataModel(data: JSON(val))
            })
        }
    }
}

struct AttributeLanguageDataModel   {
    var code: String
    var image: String
    var name: String
    var language_id: String
    
    init(data: JSON) {
        code = data["code"].stringValue
        image = data["image"].stringValue
        name = data["name"].stringValue
        language_id = data["language_id"].stringValue
    }
}

class ProductAttributesDataModel    {
    
    var attribute_id : String = ""
    var name : String = ""
    var product_attribute_description = [ProductAttributeDescription]()
    
    init() {
        attribute_id = ""
        name = ""
    }
    
    init(data: JSON) {
        attribute_id = data["attribute_id"].stringValue
        name = data["name"].stringValue
        
        if let arrObj = data["product_attribute_description"].arrayObject  {
            product_attribute_description = arrObj.map({(val) -> ProductAttributeDescription in
                return ProductAttributeDescription(data: JSON(val))
            })
        }
    }
}

class ProductAttributeDescription {
    
    var language_id : String = ""
    var name : String = ""
    var text : String = ""
    
    init() {
        language_id = ""
        name = ""
        text = ""
    }
    
    init(data: JSON) {
        language_id = data["language_id"].stringValue
        name = data["name"].stringValue
        text = data["text"].stringValue
    }
}
