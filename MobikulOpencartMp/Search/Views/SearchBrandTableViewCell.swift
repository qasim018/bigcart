//
//  SearchBrandTableViewCell.swift
//  Opencart
//
//  Created by kunal on 30/07/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SearchBrandTableViewCell: UITableViewCell {
    
    @IBOutlet var collectionView: UICollectionView!
    
    var brandCollectionModel = [BrandProducts]()
    var delegate:BrandViewControllerHandlerDelegate!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        collectionView.register(UINib(nibName: "SearchBrandImageCell", bundle: nil), forCellWithReuseIdentifier: "SearchBrandImageCell")
        collectionView.register(UINib(nibName: "EmtyCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "EmtyCollectionViewCell")
        collectionView.delegate = self
        collectionView.dataSource = self
        
        
        
        
        print(" ☎️☎️☎️☎️☎️☎️☎️☎️☎️☎️☎️☎️☎️")
        print(brandCollectionModel)
        
    }
}

extension SearchBrandTableViewCell: UICollectionViewDelegate, UICollectionViewDataSource , UICollectionViewDelegateFlowLayout{
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return brandCollectionModel.count + 1
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if indexPath.row == 0{
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "EmtyCollectionViewCell", for: indexPath) as! EmtyCollectionViewCell
            return cell
        }else{
            
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SearchBrandImageCell", for: indexPath) as! SearchBrandImageCell
            cell.productImage.loadImageFrom(url:brandCollectionModel[indexPath.row - 1].image , dominantColor: brandCollectionModel[indexPath.row - 1].dominant_color)
            cell.title.text =    brandCollectionModel[indexPath.row - 1].title
            cell.productImage.layer.addBasicShadow(cornerRadius: 4)
            
            
            cell.layoutIfNeeded()
            cell.layer.cornerRadius = 10
            cell.layer.masksToBounds = true
            return cell
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 120 , height: 90)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // Ensure indexPath.row is greater than 0 and within the bounds of the array
        let adjustedIndex = indexPath.row - 1
        if adjustedIndex >= 0 && adjustedIndex < brandCollectionModel.count {
            let brand = brandCollectionModel[adjustedIndex]
            delegate.brandProductClick(name: brand.title, ID: brand.link)
        } else {
            print("Index out of bounds or invalid row")
        }
    }

}
