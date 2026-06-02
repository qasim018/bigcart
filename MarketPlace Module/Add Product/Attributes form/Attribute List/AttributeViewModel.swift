//
//  AttributeViewModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 03/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation
import UIKit

class AttributeListViewModel : NSObject   {
    
    var delegate: MoveController?
    var attributeListData: AttributeModel!
    
    func getData(jsonData: JSON, completion: ((_ data: Bool) -> Void))  {
        guard let data = AttributeModel(data:jsonData) else {
            return
        }
        
        attributeListData = data
        
        completion(true)
    }
}

extension AttributeListViewModel: UITableViewDelegate, UITableViewDataSource    {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return attributeListData != nil ? attributeListData.product_attributes.count : 0
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier:AttributeListTableViewCell.identifier , for: indexPath) as! AttributeListTableViewCell
        
        cell.attributeName.text = attributeListData.product_attributes[indexPath.row].name
        cell.editBtn.tag = indexPath.row
        cell.delegate = self
        
        cell.selectionStyle = .none
        return cell
    }
}

//MARK:- Custom Delegates
extension AttributeListViewModel: MoveController {
    func moveController(id: String, name: String, dict: [String : Any], jsonData: JSON, index: Int, controller: AllControllers) {
        if controller == .addEditAttributeViewController    {
            delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: index, controller: AllControllers.addEditAttributeViewController)
        }
    }
}
