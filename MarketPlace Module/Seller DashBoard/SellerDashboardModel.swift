//
//  SellerDashboardModel.swift
//  OpenCartApplication
//
//  Created by shobhit on 30/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit


class SellerLatestOrders {
    
    var customerName:String!
    var date:String!
    var status:String!
    var total:String!
    var orderid:String!
    
    init(data:JSON) {
        self.customerName = data["customer"].stringValue
        self.date = data["date_added"].stringValue
        self.orderid = data["order_id"].stringValue
        self.status = data["status"].stringValue
        self.total = data["total"].stringValue
    }
}

struct CustomerChartData{
    var value:Float = 0.0
    
    init(data:Float) {
        self.value = data
    }
}

struct OrdersChartData{
    var value:Float = 0
    
    init(data:Float) {
        self.value = data
    }
}

struct ChartMapTitle{
    var name:String = ""
    
    init(data:String) {
        self.name = data
    }
}

class SellerDashboardCountryDataModel: NSObject {
    var countryName:String!
    init(data:JSON) {
        countryName = data["country"].stringValue
    }
}

class SellerDashboardViewModel{
    var sellerDashBoardCountryData = [SellerDashboardCountryDataModel]()
    var sellerLatestOrder = [SellerLatestOrders]()
    var sellerTotalOrderTitle:String = ""
    var sellerTotalOrderValue:String = ""
    var sellerTotalSalesTitle:String = ""
    var sellerTotalSalesValue:String = ""
    var sellerTotalBuyersTitle:String = ""
    var sellerTotalBuyersValue:String = ""
    var customerChartData = [CustomerChartData]()
    var ordersChartData = [OrdersChartData]()
    var chartMapTitle = [ChartMapTitle]()
    
    init(data : JSON){
        
        for i in 0..<data["data"]["orders"].count {
            let value = data["data"]["orders"][i]
            sellerLatestOrder.append(SellerLatestOrders(data: value))
        }
        
        sellerTotalOrderTitle = data["data"]["order"]["heading_title"].stringValue
        sellerTotalOrderValue = data["data"]["order"]["total"].stringValue
        
        sellerTotalSalesTitle = data["data"]["sale"]["heading_title"].stringValue
        sellerTotalSalesValue = data["data"]["sale"]["total"].stringValue
        
        sellerTotalBuyersTitle = data["data"]["customer"]["heading_title"].stringValue
        sellerTotalBuyersValue = data["data"]["customer"]["total"].stringValue
        
        for i in 0..<data["data"]["chartdata"]["customer"]["data"].count{
            let t = data["data"]["chartdata"]["customer"]["data"][i][1].floatValue
            customerChartData.append(CustomerChartData(data: t))
        }
        for i in 0..<data["data"]["chartdata"]["order"]["data"].count{
            let t = data["data"]["chartdata"]["order"]["data"][i][1].floatValue
            ordersChartData.append(OrdersChartData(data: t))
        }
        for i in 0..<data["data"]["chartdata"]["xaxis"].count{
            let t = data["data"]["chartdata"]["xaxis"][i][1].stringValue
            chartMapTitle.append(ChartMapTitle(data: t))
        }
        for i in 0..<data["data"]["mapdata"].count{
            let t = data["data"]["mapdata"][i]
            sellerDashBoardCountryData.append(SellerDashboardCountryDataModel(data: t))
        }
    }
}
