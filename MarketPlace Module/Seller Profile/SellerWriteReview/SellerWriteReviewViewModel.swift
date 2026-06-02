//
//  SellerWriteReviewViewModel.swift
//  MobikulOpencartMp
//
//  Created by kunal on 26/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import Foundation




class SellerWriteReviewViewModel{
    
    var name:String = ""
    var comment:String = ""
    var fields = [Fields]()
    
    
    init(data:JSON) {
        if let result = data["fields"].array{
            self.fields = result.map({ (value) -> Fields in
                Fields(data:value)
            })
        }
    }
    
    
}
