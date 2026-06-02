//
//  ImagesViewModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 05/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation
import UIKit
class ImagesViewModel : NSObject  {
    
    var delegate : MoveController?
    var imagesDataModel : ImagesDataModel!
    
    func getValue(jsonData: JSON, completion : ((_ data: Bool)-> Void)) {
        guard let data = ImagesDataModel(data: jsonData) else {
            return
        }
        imagesDataModel = data
        completion(true)
    }
}

extension ImagesViewModel: UITableViewDelegate, UITableViewDataSource   {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return imagesDataModel != nil ? imagesDataModel.product_images.count : 0
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: ImagesListTableViewCell.identifier, for: indexPath) as! ImagesListTableViewCell
        cell.selectionStyle = .none
        cell.item = imagesDataModel.product_images[indexPath.row]
        cell.imagesDataModel = imagesDataModel
        cell.replaceBtn .tag = indexPath.row
        cell.removeBtn.tag = indexPath.row
        cell.delegate = self
        
        return cell
    }
}

//MARK:- Custom Delegates
extension ImagesViewModel: MoveController {
    
    func moveController(id: String, name: String, dict: [String : Any], jsonData: JSON, index: Int, controller: AllControllers) {
        
        if controller == .deleteImagePopUp || controller == .chooseImagesViewController  {
            delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: index, controller: controller)
        }
    }
}
