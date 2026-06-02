//
//  SellerTransactionViewModel.swift
//  MobikulOpencartMp
//
//  Created by kunal on 26/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import Foundation


struct SellerTransaction {
    var amount: String
    var date: String
    var details: String
    var id: String
    
    init(data:JSON) {
        self.amount = data["amount"].stringValue
        self.date = data["date"].stringValue
        self.details = data["details"].stringValue
        self.id = data["id"].stringValue
    }
    
}


class SellerTransactionViewModel {
    var transactionSortData = [ReviewSortData]()
    var sellerTransaction = [SellerTransaction]()
    var totalCount:Int = 0
    
    init(data:JSON) {
        if let result = data["transaction"].array{
            self.sellerTransaction = result.map({ (value) -> SellerTransaction  in
                SellerTransaction(data: value)
            })
        }
        if let result = data["sorts"].array{
            self.transactionSortData = result.map({ (value) -> ReviewSortData  in
                ReviewSortData(data: value)
            })
        }
        self.totalCount = data["total"].intValue
    }
    
    func addNewTransaction(data:JSON){
        if let result = data["transaction"].array{
            self.sellerTransaction = self.sellerTransaction + result.map({ (value) -> SellerTransaction  in
                SellerTransaction(data: value)
            })
        }
    }
}
