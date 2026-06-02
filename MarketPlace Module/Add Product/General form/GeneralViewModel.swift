//
//  GeneralViewModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 30/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation
import UIKit

class GeneralViewModel: NSObject  {
    
    var generalVC : GeneralFormViewController!
    var generalDelegate : MoveController?
    var generalDataModel : GeneralDataModel!
    var isEdit = false
    var saveDataDelegate : HitAPI?
    var name: String = ""
    
    func getData(jsonData: JSON, completion : ((_ data: Bool)-> Void))  {
        
        guard let data = GeneralDataModel(data: jsonData) else {
            return
        }
        
        self.generalDataModel = data
        
        if !isEdit   {
            generalDataModel.createProductDescription()
        }
        
        completion(true)
    }
}

//MARK:- Menu Collection View
extension GeneralViewModel: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout    {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
       
        if generalDataModel == nil  {
            return 0
        }
        name = generalDataModel.languageData[0].name
        return generalDataModel.languageData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: GeneralCollectionViewCell.identifier, for: indexPath) as! GeneralCollectionViewCell
        cell.langName.text = generalDataModel.languageData[indexPath.row].name
        cell.langName.tag = indexPath.row
        cell.selectedIndex = generalDataModel.menuIndexSelection
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 140 , height: 60)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        generalDataModel.menuIndexSelection = indexPath.row
        name = generalDataModel.languageData[indexPath.row].name
        generalVC.menuCollectionView.reloadData()
        generalVC.generalDataTblView.reloadData()
    }
}

extension GeneralViewModel : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if generalDataModel == nil  {
            return 0
        }
        
        return 7
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.row == 6   {
            let btncell = tableView.dequeueReusableCell(withIdentifier: ButtonTableViewCell.identifier, for: indexPath) as! ButtonTableViewCell
            btncell.bottomBtn.setTitle("saveandcontinue".localised, for: .normal)
            btncell.delegate = self
            
            btncell.selectionStyle = .none
            return btncell
        }else{
            let cell = tableView.dequeueReusableCell(withIdentifier: GeneralFieldTableCell.identifier, for: indexPath) as! GeneralFieldTableCell
            cell.value.tag = indexPath.row
            cell.generalProductDescription = generalDataModel.product_description[generalDataModel.menuIndexSelection]
            
            switch indexPath.row {
            case 0:
                cell.value.label.text =  "productname".localised + " *"
            case 1:
                cell.value.label.text = "description".localised
            case 2:
                cell.value.label.text =  "metatagtitle".localised+" *"
            case 3:
                cell.value.label.text = "metatagdescription".localised
            case 4:
                cell.value.label.text = "metatagkeywords".localised
            case 5:
                cell.value.label.text = "producttags".localised
            default:
                print("")
            }
            
            cell.selectionStyle = .none
            return cell
        }
    }
}

extension GeneralViewModel: HitAPI  {
    func callAPI(apiName: ApiName) {
        
        saveDataDelegate?.callAPI(apiName: apiName)
    }
}
