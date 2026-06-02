//
//  ReviewListModel.swift
//  MobikulOpencartMp
//
//  Created by kunal on 19/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import Foundation


struct ReviewListModel{
    var customer_name: String
    var date: String
    var review_id: String
    var status: Int
    var isCheck: Bool = false
    var description: String
    
    init(data:JSON) {
        self.customer_name = data["customer_name"].stringValue
        self.date = data["date"].stringValue
        self.review_id = data["review_id"].stringValue
        self.status = data["status"].intValue
        self.description = data["description"].stringValue
    }
}

struct ReviewSortData{
    var text: String
    var order: String
    var value: String
    
    init(data:JSON) {
        self.text = data["text"].stringValue
        self.order = data["order"].stringValue
        self.value = data["value"].stringValue
    }
}

class ReviewListViewModel {
    var  review_edit_delete_status:Int = 0
    var reviewListModel = [ReviewListModel]()
    var reviewSortData = [ReviewSortData]()
    var totalNumber:Int = 0
    
    init(data:JSON) {
        self.review_edit_delete_status = data["review_edit_delete_status"].intValue
        if let result = data["reviews"].array{
            self.reviewListModel = result.map({ (value) -> ReviewListModel  in
                ReviewListModel(data: value)
            })
        }
        if let result = data["sorts"].array{
            self.reviewSortData = result.map({ (value) -> ReviewSortData  in
                ReviewSortData(data: value)
            })
        }
        self.totalNumber = data["total"].intValue
    }
    
    func addnewReviewList(data:JSON){
        if let result = data["reviews"].array{
            self.reviewListModel = self.reviewListModel + result.map({ (value) -> ReviewListModel  in
                ReviewListModel(data: value)
            })
        }
    }
}
