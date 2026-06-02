//
//  SpecialViewModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 04/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation
import  UIKit

class SpecialViewModel: NSObject {
    
    var specialDataModel : SpecialDataModel!
    var delegate: MoveController?
    
    func getValue(jsondata: JSON, completion: ((_ data: Bool)-> Void)) {
        guard let data = SpecialDataModel(data: jsondata) else {
            return
        }
        
        specialDataModel = data
        
        completion(true)
    }
}

//MARK:- UITableViewDelegate, UITableViewDataSource
extension SpecialViewModel: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return specialDataModel != nil ? specialDataModel.product_special.count : 0
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: DiscountListTableViewCell.identifier, for: indexPath) as! DiscountListTableViewCell
        
        cell.customerGroupVal.tag = indexPath.row
        cell.specialDataModel = specialDataModel
        cell.qtyTitle.isHidden = true
        cell.qtyVal.isHidden = true
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: indexPath.row, controller: .specialAddEditViewController)
    }
}
