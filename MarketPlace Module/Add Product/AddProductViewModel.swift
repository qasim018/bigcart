//
//  AddProductViewModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 17/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class AddProductViewModel : NSObject  {
    
    weak var delegate : MoveController?
    var managingIndex = [String : Int]()
    var addProductData : AddProductDataModel!
    var addProductError : AddProductError!
    
    func getData(jsonData: JSON, completion : ((_ data: Bool) -> Void))  {
        guard let data = AddProductDataModel(data: jsonData) else {
            return
        }
        self.addProductData = data
        
        completion(true)
    }
    
    func getErroData(jsonData: JSON, completion: ((_ data: Bool) -> Void)) {
        guard let data = AddProductViewModel.AddProductError(data: jsonData) else {
             return
         }
         self.addProductError = data
         
         completion(true)
    }
    
    struct AddProductError {
        var data: Bool
        var error: Bool
        var general: Bool
        var links: Bool
        var message: String
        
        init?(data: JSON) {
            self.data = data["data"].boolValue
            self.error = data["error"].boolValue
            self.general = data["general"].boolValue
            self.links = data["links"].boolValue
            self.message = data["message"].stringValue
        }
    }
    
    class IndexCollection {
        private var indexes = Set<Int>()
        var addIndex: Int = 0 {
            didSet {
                indexes.insert(addIndex)
            }
        }
        var count : Int {
            return indexes.count
        }
        var allElements: Set<Int> {
            return indexes
        }
        func removeAll() {
            indexes.removeAll()
        }
    }
}

extension AddProductViewModel : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout    {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        if self.addProductData != nil   {
            return self.addProductData.sections().count
        }
        
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: AddProductCollectionCell.identifier, for: indexPath) as! AddProductCollectionCell
//        cell.contentView.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.BACKGROUND_CELL, defaultColor: Colors.ACCENT_COLOR)
        cell.isRequried = false
        switch self.addProductData.sections()[indexPath.row] {
        case ProductsMenu.general.rawValue :
            managingIndex[ProductsMenu.general.rawValue] = indexPath.row
            cell.title.text = "general".localised
            cell.imgView.image = #imageLiteral(resourceName: "General")
        case ProductsMenu.data.rawValue :
            managingIndex[ProductsMenu.data.rawValue] = indexPath.row
            cell.title.text = "data".localised
            cell.imgView.image = #imageLiteral(resourceName: "data")
        case ProductsMenu.links.rawValue :
            managingIndex[ProductsMenu.links.rawValue] = indexPath.row
            cell.title.text = "links".localised
            cell.imgView.image = #imageLiteral(resourceName: "links")
        case ProductsMenu.attributes.rawValue :
            managingIndex[ProductsMenu.attributes.rawValue] = indexPath.row
            cell.title.text = "attributes".localised
            cell.imgView.image = #imageLiteral(resourceName: "attribute")
        case ProductsMenu.option.rawValue :
            managingIndex[ProductsMenu.option.rawValue] = indexPath.row
            cell.title.text = "option".localised
            cell.imgView.image = #imageLiteral(resourceName: "option")
        case ProductsMenu.discount.rawValue :
            managingIndex[ProductsMenu.discount.rawValue] = indexPath.row
            cell.title.text = "discount".localised
            cell.imgView.image = #imageLiteral(resourceName: "discount")
        case ProductsMenu.special.rawValue :
            managingIndex[ProductsMenu.special.rawValue] = indexPath.row
            cell.title.text = "special".localised
            cell.imgView.image = #imageLiteral(resourceName: "special")
        case ProductsMenu.images.rawValue :
            managingIndex[ProductsMenu.images.rawValue] = indexPath.row
            cell.title.text = "images".localised
            cell.imgView.image = #imageLiteral(resourceName: "image")
        case ProductsMenu.customfield.rawValue:
            managingIndex[ProductsMenu.customfield.rawValue] = indexPath.row
            cell.title.text = "customfield".localised
            cell.imgView.image = #imageLiteral(resourceName: "custom")
        default:
            break;
        }
        cell.setNeedsLayout()
        cell.setNeedsDisplay()
        cell.layoutIfNeeded()
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.frame.size.width/2 - 5, height: 120)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        switch self.addProductData.sections()[indexPath.row] {
        case ProductsMenu.general.rawValue :
            delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: 0, controller: .generalFormViewController)
        case ProductsMenu.data.rawValue :
            delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: 0, controller: .dataFormViewController)
        case ProductsMenu.links.rawValue :
            delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: 0, controller: .linksViewController)
        case ProductsMenu.attributes.rawValue :
            delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: 0, controller: .attributesFormViewController)
        case ProductsMenu.option.rawValue :
            delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: 0, controller: .optionsViewController)
        case ProductsMenu.discount.rawValue :
            delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: 0, controller: .discountListViewController)
        case ProductsMenu.special.rawValue :
            delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: 0, controller: .specialViewController)
        case ProductsMenu.images.rawValue :
            delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: 0, controller: .imagesViewController)
        case ProductsMenu.customfield.rawValue:
            break;
        default:
            break;
        }
    }
}

enum ProductsMenu : String {
    case general = "general"
    case data = "data"
    case links = "links"
    case attributes = "attributes"
    case option = "option"
    case discount = "discount"
    case special = "special"
    case images = "images"
    case customfield = "customfield"
}

enum HomeType {
    case header
    case latestorder
}
