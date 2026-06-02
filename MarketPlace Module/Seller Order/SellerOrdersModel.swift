//
//  SellerOrdersModel.swift
//  OpenCartMpV3
//
//  Created by kunal on 09/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import Foundation

struct SellerOrdersModel{
    var status:String = ""
    var date:String = ""
    var customer:String = ""
    var total:String = ""
    var orderId:String = ""
    var order_status_id: Int
    
    init(data: JSON) {
        self.status = data["orderstatus"].stringValue
        self.date = data["date_added"].stringValue
        self.customer = data["name"].stringValue
        self.total = data["total"].stringValue
        self.orderId = data["order_id"].stringValue
        self.order_status_id = data["order_status_id"].intValue
    }
}

struct ExtraSellerOrderData{
    var totalCount:Int = 0
    
    init(data:JSON) {
        self.totalCount = data["data"]["orderTotals"].intValue
    }
}

struct SellerOrderStatus{
    var name:String!
    var order_status_id:String!
    
    init(data:JSON) {
        self.name = data["name"].stringValue
        self.order_status_id = data["order_status_id"].stringValue
    }
}

class SellerOrdersViewModel:NSObject{
    var sellerOrdersModel = [SellerOrdersModel]()
    var sellerOrderExtraData :ExtraSellerOrderData!
    var sellerOrderStatus = [SellerOrderStatus]()
    
    init(data:JSON){
        if var arrayData = data["data"]["orders"].arrayObject {
            arrayData = (data["data"]["orders"].arrayObject! as NSArray) as! [Any]
            sellerOrdersModel =  arrayData.map({(value) -> SellerOrdersModel in
                return  SellerOrdersModel(data:JSON(value))
            })
        }
        
        if var arrayData = data["data"]["order_statuses"].arrayObject {
            arrayData = (data["data"]["order_statuses"].arrayObject! as NSArray) as! [Any]
            sellerOrderStatus =  arrayData.map({(value) -> SellerOrderStatus in
                return  SellerOrderStatus(data:JSON(value))
            })
        }
        sellerOrderExtraData = ExtraSellerOrderData(data:data)
    }
    
    func setOrdersCollectionData(data:JSON){
        let arrayData = data["data"]["orders"].arrayObject! as NSArray
        sellerOrdersModel = sellerOrdersModel + arrayData.map({(value) -> SellerOrdersModel in
            return  SellerOrdersModel(data:JSON(value))
        })
    }
}
