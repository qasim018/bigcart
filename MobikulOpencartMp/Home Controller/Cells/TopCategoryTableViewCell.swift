//
//  TopCategoryTableViewCell.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 01/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit

@objc protocol CategoryViewControllerHandlerDelegate: AnyObject {
    func categoryProductClick(name:String,ID:String,isChild:Bool,thumbnail:String)
}


class TopCategoryTableViewCell: UITableViewCell {
    
    var delegate:CategoryViewControllerHandlerDelegate!
    @IBOutlet weak var categoryCollectionView: UICollectionView!
    @IBOutlet weak var collectionViewHeight: NSLayoutConstraint!
    var featureCategoryCollectionModel = [Categories]()
    #if HYPERLOCAL
    var partnersList = [SellModel]()
    #endif
    var forPartners = false
    var partnersCallBack: ((String, String) -> Void)?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
//        self.collectionViewHeight.constant = 150
        categoryCollectionView.register(UINib(nibName: "CategoryCell", bundle: nil), forCellWithReuseIdentifier: "categorycell")
        categoryCollectionView.register(HomeCategoryCollectionViewCell.nib, forCellWithReuseIdentifier: HomeCategoryCollectionViewCell.identifier)
        #if HYPERLOCAL
        categoryCollectionView.register(UINib(nibName: "PartnersListCVC", bundle: nil), forCellWithReuseIdentifier: "PartnersListCVC")
        #endif
        categoryCollectionView.delegate = self
        categoryCollectionView.dataSource = self
        categoryCollectionView.reloadData()
    }
    
    static var nib:UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    static var identifier: String {
        return String(describing: self)
    }
    
}

extension TopCategoryTableViewCell: UICollectionViewDelegate, UICollectionViewDataSource , UICollectionViewDelegateFlowLayout{
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        #if HYPERLOCAL
        if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
           status,
           forPartners {
            return partnersList.count
        }
        #endif
        return featureCategoryCollectionModel.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        #if HYPERLOCAL
        if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
           status,
           forPartners {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PartnersListCVC", for: indexPath) as! PartnersListCVC
            cell.data = partnersList[indexPath.row]
            return cell
        }
        #endif
        if let cell = collectionView.dequeueReusableCell(withReuseIdentifier: HomeCategoryCollectionViewCell.identifier, for: indexPath as IndexPath) as? HomeCategoryCollectionViewCell {
            cell.categoryItem = featureCategoryCollectionModel[indexPath.row]
            cell.clipsToBounds = true
            cell.layer.masksToBounds = false
            return cell
        }
        return UICollectionViewCell()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if forPartners {
            return CGSize(width: collectionView.frame.size.width/3 + 10 , height: SCREEN_WIDTH / 3 + 80)
        }
        return CGSize(width: SCREEN_WIDTH / 5.5, height: (SCREEN_WIDTH / 5.5) + 40)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if forPartners {
            #if HYPERLOCAL
            if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
               status {
                partnersCallBack?(partnersList[indexPath.row].customerId, partnersList[indexPath.row].name)                
            }
            #endif
        } else {
            delegate.categoryProductClick(name:featureCategoryCollectionModel[indexPath.row].name , ID: featureCategoryCollectionModel[indexPath.row].id, isChild: featureCategoryCollectionModel[indexPath.row].isChild, thumbnail: featureCategoryCollectionModel[indexPath.row].thumbnail)
        }
    }
}
