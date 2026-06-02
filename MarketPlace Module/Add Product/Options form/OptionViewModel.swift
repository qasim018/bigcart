//
//  OptionViewModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 18/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation
import UIKit
class OptionViewModel  : NSObject {
    
    var optionsDataModel : OptionsDataModel!
    
    func getValue(jsonData: JSON, completion : ((_ data: Bool) -> Void)) {
        
        guard let data = OptionsDataModel(data: jsonData)  else {
            return
        }
        
        optionsDataModel = data
        
        completion(true)
    }
    
    //MARK:- Add option
    @IBAction func removeOptionBtnClicked(_ sender: UIButton)    {
        
    }
}

extension OptionViewModel : UITableViewDelegate, UITableViewDataSource  {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: SearchOptionAddTableViewCell.identifier, for: indexPath) as! SearchOptionAddTableViewCell
        cell.title.text = ""
        cell.addBtn.tag = indexPath.row
        cell.addBtn.addTarget(self, action: #selector(removeOptionBtnClicked(_:)), for: .touchUpInside)
        cell.addBtn.setImage(#imageLiteral(resourceName: "ic_delete"), for: .normal)
        cell.selectionStyle = .none
        return cell
    }
}
