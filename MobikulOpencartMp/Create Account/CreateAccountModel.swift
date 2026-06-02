//
//  CreateAccountModel.swift
//  OpenCartApplication
//
//  Created by shobhit on 19/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class CreateAccountModel: NSObject {
    var agreeText : String!
    var areeInfoDescription:String = ""
    var defaultCountryCode:String = ""
    var become_seller:Bool
  
    init(data: JSON) {
        agreeText = data["agreeInfo"]["text"].stringValue
        areeInfoDescription = data["agreeInfo"]["data"]["description"].stringValue
        defaultCountryCode = data["store_country_id"].stringValue
        become_seller = data["become_seller"].intValue == 1 ? true : false
    }
    
}

class CountryDataModel {
    var countryId: String
    var countryName: String
    var zone = [Zone]()

    init(data: JSON) {
        self.countryId = data["country_id"].stringValue
        self.countryName = data["name"].stringValue
        if let array = data["zone"].array {
            zone = array.map {
                Zone(data: $0)
            }
        }
    }
    
    class Zone {
        var name: String
        var zone_id: String
        
        init(data: JSON) {
            name = data["name"].stringValue
            zone_id = data["zone_id"].stringValue
        }
    }
}


class CreateAccountViewModel {
    var createAccountModel:CreateAccountModel!
    var countryDataModel = [CountryDataModel]()

    init(data:JSON) {
//        for i in 0..<data["countryData"].count{
//            let dict = data["countryData"][i];
//            countryDataModel.append(CountryDataModel(data: dict))
//        }
        createAccountModel = CreateAccountModel(data:data);
    }
    
    var getCountryData:Array<CountryDataModel>{
        return countryDataModel
    }
    
    var getAgreetext:String{
        return createAccountModel.agreeText;
    }
    
    var getAgreeDescription:String{
        return createAccountModel.areeInfoDescription
    }
}
