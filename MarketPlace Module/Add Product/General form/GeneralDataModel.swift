//
//  GeneralDataModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 31/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

class GeneralDataModel  {
    
    var languageData = [GeneralLanguageDataModel]()
    var product_description = [GeneralProductDescription]()
    
    var menuIndexSelection : Int = 0
    
    init?(data: JSON) {
        
        if let arrObj = data["tab"]["general"]["languages"]["languages"].arrayObject    {
            languageData = arrObj.map({(val) -> GeneralLanguageDataModel in
                return GeneralLanguageDataModel(data: JSON(val))
            })
        }
        
        if let arrObj = data["tab"]["general"]["product_description"].arrayObject    {
            product_description = arrObj.map({(val) -> GeneralProductDescription in
                return GeneralProductDescription(data: JSON(val))
            })
        }
    }
    
    //return the language count array
    func createProductDescription() {
        for i in 0..<languageData.count   {
            //In case of edit the product_description already contains the data so need to add a product_description
            if product_description.count < languageData.count   {
                self.product_description.append(GeneralProductDescription())
                self.product_description[i].language_id = languageData[i].language_id
            }
        }
    }
}

class GeneralLanguageDataModel  {
    
    var name: String = ""
    var image: String = ""
    var code: String = ""
    var language_id: String = ""
    
    init(data: JSON) {
        name = data["name"].stringValue
        image = data["image"].stringValue
        code = data["code"].stringValue
        language_id = data["language_id"].stringValue
    }
}

class GeneralProductDescription {
    
    var code : String = ""
    var description : String = ""
    var language_id : String = ""
    var language_name : String = ""
    var meta_description : String = ""
    var meta_keyword : String = ""
    var meta_title : String = ""
    var name : String = ""
    var tag : String = ""
    
    init() {
        code = ""
        description = ""
        language_id = ""
        language_name = ""
        meta_description = ""
        meta_keyword = ""
        meta_title = ""
        name = ""
        tag = ""
    }
    
    init(data: JSON) {
        code = data["code"].stringValue
        description = data["description"].stringValue
        language_id = data["language_id"].stringValue
        language_name = data["language_name"].stringValue
        meta_description = data["meta_description"].stringValue
        meta_keyword = data["meta_keyword"].stringValue
        meta_title = data["meta_title"].stringValue
        name = data["name"].stringValue
        tag = data["tag"].stringValue
    }
}
