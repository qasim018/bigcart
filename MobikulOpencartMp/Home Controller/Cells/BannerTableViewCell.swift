//
//  BannerTableViewCell.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 04/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

@objc protocol bannerViewControllerHandlerDelegate: AnyObject {
    func bannerProductClick(type:String,image:String,id:String,title:String)
}

import UIKit


class BannerTableViewCell: UITableViewCell {
    
    @IBOutlet weak var bannerTitel: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!
    
    var delegate:bannerViewControllerHandlerDelegate!
    var bannerCollectionModel = [BannerData]()
    var index:Int = 0
    var cellHeight : CGFloat = 150
    var cellWidth : CGFloat = 290
    var topBanner : Bool = false
    
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        collectionView.register(UINib(nibName: "addedBannerItemViewCell", bundle: nil), forCellWithReuseIdentifier: "addedBannerItemViewCell")
        
        
        
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        self.collectionView.reloadData()

    }
    
    
   
    
    static var nib:UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    static var identifier: String {
        return String(describing: self)
    }
}

extension BannerTableViewCell: UICollectionViewDelegate , UICollectionViewDataSource , UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return bannerCollectionModel.count
    }
    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        
        guard let cell: addedBannerItemViewCell = collectionView.dequeueReusableCell(withReuseIdentifier: "addedBannerItemViewCell", for: indexPath) as?  addedBannerItemViewCell else {
            return UICollectionViewCell()
        }
        
        cell.bannerImage.loadImageFrom(url:bannerCollectionModel[indexPath.row].imageUrl , dominantColor: bannerCollectionModel[indexPath.row].dominant_color)
        
        cell.viewResturantBlur.layer.cornerRadius = 12
        if bannerCollectionModel[indexPath.row].isRestaurantOpen {
            cell.viewResturantBlur.isHidden = true
            cell.labelResturantText.text = ""
        } else {
            cell.viewResturantBlur.isHidden = false
            cell.labelResturantText.text = bannerCollectionModel[indexPath.row].isRestaurantText
        }
        
        cell.bannerImage.layer.cornerRadius = 12
        cell.mainView.layer.addBasicShadow(cornerRadius: 12)
        return cell
    }
    

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        if !bannerCollectionModel[index].bannerLink.isEmpty {
            delegate.bannerProductClick(type: bannerCollectionModel[indexPath.row].bannerType, image: bannerCollectionModel[indexPath.row].imageUrl, id: bannerCollectionModel[indexPath.row].bannerLink,title:bannerCollectionModel[indexPath.row].bannerName)
        }
       
    }
    

    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: cellWidth , height: cellHeight )
    }
   
}
extension UIImage {

    public static func loadFrom(url: URL, completion: @escaping (_ image: UIImage?) -> ()) {
        DispatchQueue.global().async {
            if let data = try? Data(contentsOf: url) {
                DispatchQueue.main.async {
                    completion(UIImage(data: data))
                }
            } else {
                DispatchQueue.main.async {
                    completion(nil)
                }
            }
        }
    }

}
