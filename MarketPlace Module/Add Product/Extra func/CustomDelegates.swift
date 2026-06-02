//
//  CustomDelegates.swift
//  Pickandgoshopping
//
//  Created by himanshu on 17/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation

protocol MoveController: NSObjectProtocol {
    func moveController(id: String, name: String, dict: [String: Any], jsonData: JSON, index: Int, controller: AllControllers)
}

protocol RefreshCall: NSObjectProtocol {
    func refreshTblView()
}

protocol HitAPI : NSObjectProtocol {
    func callAPI(apiName: ApiName)
}
