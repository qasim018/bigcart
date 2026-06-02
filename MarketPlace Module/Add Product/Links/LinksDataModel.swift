//
//  LinksDataModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 15/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

class LinksDataModel    {
   
    var manufacturer :  String = ""
    var manufacturer_id : String = ""
    var is_category: Bool
    var product_categories = [ProductCategoriesData]()
    var product_filter = [ProductFilterData]()
    var product_related = [ProductRelatedData]()
    var product_downloads = [ProductDownloadData]()
    
    init(data: JSON) {
        manufacturer = data["tab"]["links"]["manufacturer"].stringValue
        manufacturer_id = data["tab"]["links"]["manufacturer_id"].stringValue
        is_category = data["tab"]["links"]["is_category"].boolValue
        
        if let arr = data["tab"]["links"]["product_categories"].arrayObject {
            product_categories = arr.map({(val) -> ProductCategoriesData in
                return ProductCategoriesData(data: JSON(val))
            })
        }
        
        if let arr = data["tab"]["links"]["product_filters"].arrayObject {
            product_filter = arr.map({(val) -> ProductFilterData in
                return ProductFilterData(data: JSON(val))
            })
        }
        
        if let arr = data["tab"]["links"]["product_relateds"].arrayObject {
            product_related = arr.map({(val) -> ProductRelatedData in
                return ProductRelatedData(data: JSON(val))
            })
        }
        
        if let arr = data["tab"]["links"]["product_downloads"].arrayObject {
            product_downloads = arr.map({(val) -> ProductDownloadData in
                return ProductDownloadData(data: JSON(val))
            })
        }
    }
    
    func checkExistence(from : fromVC, id : String) -> Bool {
        switch from {
        case .links:
            if let _ = product_filter.firstIndex(where: {$0.filter_id == id}){
                return true
            }else{
                return false
            }
        case .downloads:
            if let _ = product_downloads.firstIndex(where: {$0.download_id == id}){
                return true
            }else{
                return false
            }
        case .related:
            if let _ = product_related.firstIndex(where: {$0.product_id == id}){
                return true
            }else{
                return false
            }
        default:
            return false
        }
    }
    
    func getIdArr(from : fromVC) -> [String] {
        var idArr = [String]()
        
        switch from {
        case .links:
            for val in product_filter {
                idArr.append(val.filter_id)
            }
        case .downloads:
            for val in product_downloads {
                idArr.append(val.download_id)
            }
        case .related:
            for val in product_related {
                idArr.append(val.product_id)
            }
        case .category:
            for val in product_categories {
                idArr.append(val.category_id)
            }
        default:
            print("")
        }
        
        return idArr
    }
}

struct ProductCategoriesData {
    var category_id: String = ""
    var name: String = ""
    
    init() {
        category_id = ""
        name = ""
    }
    
    init(data: JSON) {
        category_id = data["category_id"].stringValue
        name = data["name"].stringValue
    }
}

struct ProductFilterData {
    var filter_id: String = ""
    var name: String = ""
    
    init() {
        filter_id = ""
        name = ""
    }
    
    init(data: JSON) {
        filter_id = data["filter_id"].stringValue
        name = data["name"].stringValue
    }
    
    
}

struct ProductDownloadData {
    var download_id: String = ""
    var name: String = ""
    
    init() {
        download_id = ""
        name = ""
    }
    
    init(data: JSON) {
        download_id = data["download_id"].stringValue
        name = data["name"].stringValue
    }
}

struct ProductRelatedData {
    var product_id: String = ""
    var name: String = ""
    
    init() {
        product_id = ""
        name = ""
    }
    
    init(data: JSON) {
        product_id = data["product_id"].stringValue
        name = data["name"].stringValue
    }
}

struct LinksCategoriesData  {
    
    var category_id : String = ""
    var name : String = ""
    var count : String = ""
    
    init(data: JSON) {
        category_id = data["category_id"].stringValue
        name = data["name"].stringValue
        count = data["count"].stringValue
    }
}
