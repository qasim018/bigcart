//
/**
DondoloMarket
@Category Webkul
@author Webkul <support@webkul.com>
FileName: SellerCollectionFilterModel.swift
Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
@license   https://store.webkul.com/license.html
*/

import Foundation


class SellerCollectionFilterModel{
    var filterCategory = [FilterCategory]()
    
    init(data:JSON) {
        if let  result = data["categories"].array{
            self.filterCategory = result.map({ (value) -> FilterCategory in
                FilterCategory(data:value)
            })
        }
    }
    
}
