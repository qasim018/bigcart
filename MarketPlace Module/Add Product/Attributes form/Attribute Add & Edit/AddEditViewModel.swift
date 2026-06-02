//
//  AddEditViewModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 03/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation
import UIKit
class AddEditViewModel: NSObject {
    var delegate : MoveController?
    var addEditVC : AddEditAttributeViewController!
    var attributeDataModel : AttributeModel!
    var index : Int = 0
}

extension AddEditViewModel: UITableViewDelegate, UITableViewDataSource  {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 0 ? 1 : attributeDataModel.languages.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.section == 0   {
            let cell = tableView.dequeueReusableCell(withIdentifier: FieldCell.identifier, for: indexPath) as! FieldCell
            cell.selectionStyle = .none
            cell.value.label.text = "attribute".localised
            
       
            cell.value.placeholder = "attribute".localised
            cell.fromVC = "attribute"
            cell.productAttributesDataModel = attributeDataModel.product_attributes[index]
            
            return cell
        }else{
            let cell = tableView.dequeueReusableCell(withIdentifier: LanguageTableViewCell.identifier, for: indexPath) as! LanguageTableViewCell
            cell.selectionStyle = .none
            cell.langTxt.superview?.tag = index
            cell.langTxt.tag = indexPath.row
            cell.attributeDataModel = attributeDataModel
            
            return cell
        }
    }
}
