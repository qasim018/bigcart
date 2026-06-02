//
//  DataFormModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 31/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

class DataFormModel {
    
    var auto_relist : String = ""
    var date_available : String = ""
    var ean : String = ""
    var expiry_date : String = ""
    var height : String = ""
    var image : String = ""
    var isbn : String = ""
    var jan : String = ""
    var length : String = ""
    var length_class_id : String = ""
    var length_class_title : String = ""
    var length_classes = [LengthClassData]()
    var location : String = ""
    var manufacturer_id : String = ""
    var minimum : String = ""
    var model : String = ""
    var mpn : String = ""
    var points : String = ""
    var price : String = ""
    var quantity : String = ""
    var relist_duration : String = ""
    var shipping : String = ""
    var sku : String = ""
    var sort_order : String = ""
    var stock_status_id : String = ""
    var stock_class_name : String = ""
    var stock_statuses = [StockStatuses]()
    var subtract : String = ""
    var tax_class_id : String = ""
    var tax_class_title : String = ""
    var tax_classes = [TaxClasses]()
    var thumb : String = ""
    var thumb_img : String = ""
    var image_data : Data!
    var upc : String = ""
    var weight : String = ""
    var weight_class_id : String = ""
    var weight_class_title : String = ""
    var weight_classes = [WeightClasses]()
    var width : String = ""
    var status:Int = 0
    
    var is_date_available: Bool
    var is_ean: Bool
    var is_height: Bool
    var is_image: Bool
    var is_isbn: Bool
    var is_jan: Bool
    var is_length: Bool
    var is_length_class_id: Bool
    var is_location: Bool
    var is_manufacturer_id: Bool // ?
    var is_minimum: Bool
    var is_mpn: Bool
    var is_points: Bool //?
    var is_price: Bool
    var is_quantity: Bool
    var is_shipping: Bool
    var is_sku: Bool
    var is_sort_order: Bool
    var is_stock_status_id: Bool
    var is_subtract: Bool
    var is_tax_class_id: Bool
    var is_upc: Bool
    var is_weight: Bool
    var is_weight_class_id: Bool
    var is_width: Bool
    
    init?(data: JSON) {
        
        auto_relist = data["tab"]["data"]["auto_relist"].stringValue
        date_available = data["tab"]["data"]["date_available"].stringValue
        ean = data["tab"]["data"]["ean"].stringValue
        expiry_date = data["tab"]["data"]["expiry_date"].stringValue
        height = data["tab"]["data"]["height"].stringValue
        image = data["tab"]["data"]["image"].stringValue
        isbn = data["tab"]["data"]["isbn"].stringValue
        jan = data["tab"]["data"]["jan"].stringValue
        length = data["tab"]["data"]["length"].stringValue
        length_class_id = data["tab"]["data"]["length_class_id"].stringValue
        location = data["tab"]["data"]["location"].stringValue
        manufacturer_id = data["tab"]["data"]["manufacturer_id"].stringValue
        minimum = data["tab"]["data"]["minimum"].stringValue
        model = data["tab"]["data"]["model"].stringValue
        mpn = data["tab"]["data"]["mpn"].stringValue
        points = data["tab"]["data"]["points"].stringValue
        price = data["tab"]["data"]["price"].stringValue
        quantity = data["tab"]["data"]["quantity"].stringValue
        relist_duration = data["tab"]["data"]["relist_duration"].stringValue
        shipping = data["tab"]["data"]["shipping"].stringValue
        sku = data["tab"]["data"]["sku"].stringValue
        sort_order = data["tab"]["data"]["sort_order"].stringValue
        stock_status_id = data["tab"]["data"]["stock_status_id"].stringValue
        subtract = data["tab"]["data"]["subtract"].stringValue
        tax_class_id = data["tab"]["data"]["tax_class_id"].stringValue
        thumb = data["tab"]["data"]["thumb"].stringValue
        thumb_img = data["tab"]["data"]["thumb_img"].stringValue
        upc = data["tab"]["data"]["upc"].stringValue
        weight = data["tab"]["data"]["weight"].stringValue
        weight_class_id = data["tab"]["data"]["weight_class_id"].stringValue
        width = data["tab"]["data"]["width"].stringValue
        status = data["tab"]["data"]["status"].intValue
        
        // Data use for toggle
        is_date_available = data["tab"]["data"]["is_date_available"].intValue == 0 ? false : true
        is_ean = data["tab"]["data"]["is_ean"].intValue == 0 ? false : true
        is_height = data["tab"]["data"]["is_height"].intValue == 0 ? false : true
        is_image = data["tab"]["data"]["is_image"].intValue == 0 ? false : true
        is_isbn = data["tab"]["data"]["is_isbn"].intValue == 0 ? false : true
        is_length = data["tab"]["data"]["is_length"].intValue == 0 ? false : true
        is_length_class_id = data["tab"]["data"]["is_length_class_id"].intValue == 0 ? false : true
        is_location = data["tab"]["data"]["is_location"].intValue == 0 ? false : true
        is_manufacturer_id = data["tab"]["data"]["is_manufacturer_id"].intValue == 0 ? false : true
        is_minimum = data["tab"]["data"]["is_minimum"].intValue == 0 ? false : true
        is_points = data["tab"]["data"]["is_points"].intValue == 0 ? false : true
        is_price = data["tab"]["data"]["is_price"].intValue == 0 ? false : true
        is_quantity = data["tab"]["data"]["is_quantity"].intValue == 0 ? false : true
        is_shipping = data["tab"]["data"]["is_shipping"].intValue == 0 ? false : true
        is_sort_order = data["tab"]["data"]["is_sort_order"].intValue == 0 ? false : true
        is_stock_status_id = data["tab"]["data"]["is_stock_status_id"].intValue == 0 ? false : true
        is_subtract = data["tab"]["data"]["is_subtract"].intValue == 0 ? false : true
        is_tax_class_id = data["tab"]["data"]["is_tax_class_id"].intValue == 0 ? false : true
        is_weight = data["tab"]["data"]["is_weight"].intValue == 0 ? false : true
        is_weight_class_id = data["tab"]["data"]["is_weight_class_id"].intValue == 0 ? false : true
        is_width = data["tab"]["data"]["is_width"].intValue == 0 ? false : true
        is_jan = data["tab"]["data"]["is_jan"].intValue == 0 ? false : true
        is_mpn = data["tab"]["data"]["is_mpn"].intValue == 0 ? false : true
        is_sku = data["tab"]["data"]["is_sku"].intValue == 0 ? false : true
        is_upc = data["tab"]["data"]["is_upc"].intValue == 0 ? false : true
        
        if let arrObj = data["tab"]["data"]["length_classes"].arrayObject    {
            length_classes = arrObj.map({(val) -> LengthClassData in
                return LengthClassData(data: JSON(val))
            })
        }
        for i in length_classes {
            if i.length_class_id == length_class_id {
                length_class_title = i.title
                break
            }
        }
        if let arrObj = data["tab"]["data"]["stock_statuses"].arrayObject    {
            stock_statuses = arrObj.map({(val) -> StockStatuses in
                return StockStatuses(data: JSON(val))
            })
        }
        for i in stock_statuses {
            if i.stock_status_id == stock_status_id {
                stock_class_name = i.name
                break
            }
        }
        if let arrObj = data["tab"]["data"]["tax_classes"].arrayObject    {
            tax_classes = arrObj.map({(val) -> TaxClasses in
                return TaxClasses(data: JSON(val))
            })
        }
        for i in tax_classes {
            if i.tax_class_id == tax_class_id {
                tax_class_title = i.title
                break
            }
        }
        if let arrObj = data["tab"]["data"]["weight_classes"].arrayObject    {
            weight_classes = arrObj.map({(val) -> WeightClasses in
                return WeightClasses(data: JSON(val))
            })
        }
        for i in weight_classes {
            if i.weight_class_id == weight_class_id {
                weight_class_title = i.title
                break
            }
        }

    }
}

struct LengthClassData {
    var language_id: String = ""
    var length_class_id: String = ""
    var title: String = ""
    var unit: String = ""
    var value: String = ""
    
    init(data: JSON) {
        language_id = data["language_id"].stringValue
        length_class_id = data["length_class_id"].stringValue
        title = data["title"].stringValue
        unit = data["unit"].stringValue
        value = data["value"].stringValue
    }
}

struct StockStatuses    {
    
    var name: String = ""
    var stock_status_id: String = ""
    
    init(data: JSON) {
        name = data["name"].stringValue
        stock_status_id = data["stock_status_id"].stringValue
    }
}

struct TaxClasses {
    
    var date_added: String = ""
    var date_modified: String = ""
    var description: String = ""
    var tax_class_id: String = ""
    var title: String = ""
    
    init(data: JSON) {
        date_added = data["date_added"].stringValue
        date_modified = data["date_modified"].stringValue
        description = data["description"].stringValue
        tax_class_id = data["tax_class_id"].stringValue
        title = data["title"].stringValue
    }
}

struct WeightClasses {
    
    var language_id : String = ""
    var title : String = ""
    var unit : String = ""
    var value : String = ""
    var weight_class_id : String = ""
    
    init(data: JSON) {
        language_id = data["language_id"].stringValue
        title = data["title"].stringValue
        unit = data["unit"].stringValue
        value = data["value"].stringValue
        weight_class_id = data["weight_class_id"].stringValue
    }
}
