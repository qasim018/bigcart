//
//  ImagesDataModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 05/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

class ImagesDataModel   {
    
    var product_images = [ProductImageDataModel]()
    var no_image : String = ""
    
    init?(data: JSON) {
        
        no_image = data["no_image"].stringValue
        
        if let arrObj = data["tab"]["images"]["product_images"].arrayObject    {
            product_images = arrObj.map({(val) -> ProductImageDataModel in
                return ProductImageDataModel(data: JSON(val))
            })
        }
    }
}

class ProductImageDataModel {
    
    var image : String = ""
    var sort_order : String = ""
    var thumb : String = ""
    var image_data : Data!
    
    init() {
        image = ""
        thumb = ""
        sort_order = ""
    }
    
    init(data: JSON) {
        image = data["image"].stringValue
        sort_order = data["sort_order"].stringValue
        thumb = data["thumb"].stringValue
    }
}
