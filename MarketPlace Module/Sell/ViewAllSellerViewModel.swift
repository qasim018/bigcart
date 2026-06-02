//
/**
YukCatering
@Category Webkul
@author Webkul <support@webkul.com>
FileName: ViewAllSellerViewModel.swift
Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
@license   https://store.webkul.com/license.html
*/

import Foundation


class ViewAllSellerViewModel{
    var sellModel = [SellModel]()
    var totalCount:Int = 0
    
    
    init(data:JSON) {
        if let result = data["partners"].array{
            self.sellModel = result.map({ (value) -> SellModel in
                SellModel(data:value)
            })
            
        }
        
        self.totalCount = data["total"].intValue
    }
    
    
    func setNewSellerData(data:JSON){
        if let result = data["partners"].array{
            self.sellModel = self.sellModel+result.map({ (value) -> SellModel in
                SellModel(data:value)
            })
            
        }
        
        
        
    }
    
    
    
    
}
