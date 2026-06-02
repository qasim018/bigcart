//
/**
YukCatering
@Category Webkul
@author Webkul <support@webkul.com>
FileName: ViewAllLatestProductViewModel.swift
Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
@license   https://store.webkul.com/license.html
*/

import Foundation


class ViewAllLatestProductViewModel{
    var latestProduct = [LatestProducts]()
    var totalCount:Int = 0
    
    
    init(data:JSON) {
        if let result = data["products"].array{
            self.latestProduct = result.map({ (value) -> LatestProducts in
                LatestProducts(data:value)
            })
            
        }
        
        self.totalCount = data["total"].intValue
    }
    
    
    
    func setNewLatestProduct(data:JSON){
        if let result = data["products"].array{
            self.latestProduct = self.latestProduct+result.map({ (value) -> LatestProducts in
                LatestProducts(data:value)
            })
            
        }
        
    }
    
}
