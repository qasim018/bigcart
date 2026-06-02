//
//  ReviewEditingModel.swift
//  MobikulOpencartMp
//
//  Created by kunal on 25/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import Foundation


struct Fields{
    
    var field_id: String
    var field_name: String
    var field_status: Int
    var field_value: CGFloat
    
    init(data:JSON) {
        self.field_id = data["field_id"].stringValue
        self.field_name = data["field_name"].stringValue
        self.field_status = data["field_status"].intValue
        self.field_value = CGFloat(data["field_value"].floatValue)
    }
}


class ReviewEditingViewModel{
    
    var customer_id: String
    var customer_name: String
    var text: String
    var fields = [Fields]()
    var status:Bool = false
    
    init(data:JSON) {
        self.customer_id = data["customer_id"].stringValue
        self.customer_name = data["customer_name"].stringValue
        self.text = data["text"].stringValue
        self.status = data["status"].intValue == 1 ? true : false
        
        if let result = data["fields"].array{
            self.fields = result.map({ (value) -> Fields in
                Fields(data:value)
            })
        }
    }
}
