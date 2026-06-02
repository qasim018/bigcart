//
/**
DondoloMarket
@Category Webkul
@author Webkul <support@webkul.com>
FileName: SellerCollectionProductModel.swift
Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
@license   https://store.webkul.com/license.html
*/

import Foundation


struct FilterCategory{
    var children:Int = 0
    var name:String = ""
    var path:String = ""
    
    init(data:JSON) {
        self.children = data["children"].intValue
        self.name = data["name"].stringValue
        self.path = data["path"].stringValue
    }
}

class SellerCollectionProductViewModel{
    var productCollectionModel = [ProductCollectionModel]()
    var totalProduct:Int = 0
    var sortCollectionModel = [SortingData]();
    var filterCategory = [FilterCategory]()
    
    
    init(data:JSON) {
        if let result = data["products"].array{
            self.productCollectionModel = result.map({ (value) -> ProductCollectionModel in
                ProductCollectionModel(data:value)
            })
        }
        
        if let result = data["sorts"].array{
            self.sortCollectionModel = result.map({ (value) -> SortingData in
                SortingData(data:value)
            })
        }
        
        if let result = data["categories"].array{
            self.filterCategory = result.map({ (value) -> FilterCategory in
                FilterCategory(data:value)
            })
        }
        
        
        self.totalProduct = data["product_total"].intValue
    }
    
    func setNewProductCollectionData(data:JSON){
        if let result = data["products"].array{
            self.productCollectionModel = self.productCollectionModel + result.map({ (value) -> ProductCollectionModel in
                ProductCollectionModel(data:value)
            })
        }
    }
    
    class SortingData {
        var order: String
        var label: String
        var value: String
        
        init(data: JSON) {
            self.order = data["order"].stringValue
            self.label = data["text"].stringValue.html2String
            self.value = data["sort"].stringValue
            
        }
    }
}
