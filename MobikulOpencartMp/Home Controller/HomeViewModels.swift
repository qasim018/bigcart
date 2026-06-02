//
/**
 * Webkul Software.
 * @package  MobikulOpencartMp
 * @Category Webkul
 * @author Webkul <support@webkul.com>
 * FileName: HomeViewModel.swift
 * @Copyright (c) 2010-2019 Webkul Software Private Limited (https://webkul.com)
 * @license https://store.webkul.com/license.html ASL Licence
 * @link https://store.webkul.com/license.html
 
 */


import Foundation
import UIKit
class HomeViewModel: NSObject {
    var items = [HomeViewModelItem]()
    var cataegoriesCollectionModel = [Categories]()
    var brandProduct = [BrandProducts]()
    var currencyData  = [Currency]()
    var languageData = [Languages]()
    var footerData = [FooterData]()
    var homeViewController:ViewController!
    var guestCheckOut:Bool!
    var cartCount:Int = 0
    var cellHeights = [IndexPath: CGFloat]()
    var tableView : UITableView!
    var titels = [String : Any]()
//    #if HYPERLOCAL
//    var hyperlocalData = HyperlocalData(data: JSON())
//    #endif
    var defaultLanguage: String = ""
  
    func getData(data : JSON  , recentViewData : [Productcollection] , completion:(_ data: Bool) -> Void) {
        guard let data = HomeModal(data: data) else {
            return
        }
        self.titels = data.home_sequence_title
        
        items.removeAll()
   //     self.tableView.reloadData()
        for item in data.home_sequence {
            if item == .banner1 && !data.bannerCollectionModel.isEmpty {
                items.append(
                    HomeViewModelBannerItem(categories: data.bannerCollectionModel , title: data.home_sequence_title["banner1"] as? String ?? ""  )
                )
            }
            else if item == .banner2 && !data.banner2CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner2CollectionModel, title: data.home_sequence_title["banner2"] as? String ?? "")
                )
            }
            
            else if item == .banner3 && !data.banner3CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner3CollectionModel, title: data.home_sequence_title["banner3"] as? String ?? "")
                )
            }
            else if item == .banner4 && !data.banner4CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner4CollectionModel, title: data.home_sequence_title["banner4"] as? String ?? "")
                )
            }
            else if item == .banner5 && !data.banner5CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner5CollectionModel, title: data.home_sequence_title["banner5"] as? String ?? "")
                )
            }
            
            
            else if item == .banner6 && !data.banner6CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner6CollectionModel, title: data.home_sequence_title["banner6"] as? String ?? "")
                )
            }
            
            else if item == .banner7 && !data.banner7CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner7CollectionModel, title: data.home_sequence_title["banner7"] as? String ?? "")
                )
            }
            
            
            else if item == .banner8 && !data.banner8CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner8CollectionModel, title: data.home_sequence_title["banner8"] as? String ?? "")
                )
            }
            else if item == .banner9 && !data.banner9CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner9CollectionModel, title: data.home_sequence_title["banner9"] as? String ?? "")
                )
            }
            
            else if item == .banner10 && !data.banner10CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner10CollectionModel, title: data.home_sequence_title["banner10"] as? String ?? "")
                )
            }
            
            else if item == .banner11 && !data.banner11CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner11CollectionModel, title: data.home_sequence_title["banner11"] as? String ?? "")
                )
            }
            
            else if item == .banner12 && !data.banner12CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner12CollectionModel, title: data.home_sequence_title["banner12"] as? String ?? "")
                )
            }
            
            
            else if item == .banner13 && !data.banner13CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner13CollectionModel, title: data.home_sequence_title["banner13"] as? String ?? "")
                )
            }
            
            else if item == .banner14 && !data.banner14CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner14CollectionModel, title: data.home_sequence_title["banner14"] as? String ?? "")
                )
            }
            
            
            else if item == .banner15 && !data.banner15CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner15CollectionModel, title: data.home_sequence_title["banner15"] as? String ?? "")
                )
            }
            
            else if item == .banner16 && !data.banner16CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner16CollectionModel, title: data.home_sequence_title["banner16"] as? String ?? "")
                )
            }
            
            
            else if item == .banner17 && !data.banner17CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner17CollectionModel, title: data.home_sequence_title["banner17"] as? String ?? "")
                )
            }
            
            else if item == .banner18 && !data.banner18CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner18CollectionModel, title: data.home_sequence_title["banner18"] as? String ?? "")
                )
            }
            
            
            else if item == .banner19 && !data.banner19CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner19CollectionModel, title: data.home_sequence_title["banner19"] as? String ?? "")
                )
            }
            
            else if item == .banner20 && !data.banner20CollectionModel.isEmpty {
                items.append(
                    HomeViewModelAdditionalBannerItem(categories: data.banner20CollectionModel, title: data.home_sequence_title["banner20"] as? String ?? "")
                )
            }
            
            
            
        // ------ new banners end --------
            
            else if item == .category && !data.cataegoriesCollectionModel.isEmpty {
                cataegoriesCollectionModel = data.cataegoriesCollectionModel
                items.append(
                    HomeViewModelCategoryItem(categories: data.cataegoriesCollectionModel)
                )
            } else if item == .best && !data.best_product.isEmpty {
                items.append(
                    HomeViewModelBestItem(products: data.best_product)
                )
            } else if item == .recently && !recentViewData.isEmpty {
                items.append(
                    HomeViewModelRecentViewItem(categories: recentViewData)
                )
            } else if item == .carousel && !data.brandProduct.isEmpty {
                brandProduct = data.brandProduct
                items.append(
                    HomeViewModelBrandItem(categories: data.brandProduct)
                )
            }else if item == .featured && !data.featured_product.isEmpty {
                items.append(
                    HomeViewModelFeatureItem(products: data.featured_product)
                )
            }else if item == .latest && !data.latest_product.isEmpty {
                items.append(
                    HomeViewModelLatestItem(products: data.latest_product)
                )
            }else if item == .popular && !data.popular_product.isEmpty {
                items.append(
                    HomeViewModelPopularItem(products: data.popular_product)
                )
            }
            
            
 //MARK: -  PASS NEW COLLECTIONS
            else if item == .ProductCollection1 && !data.collection1.isEmpty {
                items.append(
                    collection1ViewModel(products: data.collection1, type: .ProductCollection1   , sectionTitle: self.titels["ProductCollection1"] as? String ?? "" )
                )
            }
            
            
            else if item == .ProductCollection2 && !data.collection2.isEmpty {
                items.append(
                    collection1ViewModel(products: data.collection2, type: .ProductCollection2   , sectionTitle:  self.titels["ProductCollection2"] as? String ?? "" )
                )
            }
            
            
            else if item == .ProductCollection3 && !data.collection3.isEmpty {
                items.append(
                    collection1ViewModel(products: data.collection3, type: .ProductCollection3 , sectionTitle:  self.titels["ProductCollection3"] as? String ?? "" )
                )
            }
            
            
            else if item == .ProductCollection4 && !data.collection4.isEmpty {
                items.append(
                    collection1ViewModel(products: data.collection4, type: .ProductCollection4  , sectionTitle: self.titels["ProductCollection4"] as? String ?? "" )
                )
            }
            
            
            
            else if item == .ProductCollection5 && !data.collection5.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection5, type: .ProductCollection5   , sectionTitle:  self.titels["ProductCollection5"] as? String ?? "")
                )
            }
            
            else if item == .ProductCollection6 && !data.collection6.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection6, type: .ProductCollection6   , sectionTitle:  self.titels["ProductCollection6"] as? String ?? "")
                )
            }
            else if item == .ProductCollection7 && !data.collection7.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection5, type: .ProductCollection7   , sectionTitle:  self.titels["ProductCollection7"] as? String ?? "")
                )
            }
            
            else if item == .ProductCollection8 && !data.collection8.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection8, type: .ProductCollection8   , sectionTitle:  self.titels["ProductCollection8"] as? String ?? "")
                )
            }
            else if item == .ProductCollection9 && !data.collection9.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection9, type: .ProductCollection9   , sectionTitle:  self.titels["ProductCollection9"] as? String ?? "")
                )
            }
            else if item == .ProductCollection10 && !data.collection10.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection10, type: .ProductCollection10   , sectionTitle:  self.titels["ProductCollection10"] as? String ?? "")
                )
            }
            else if item == .ProductCollection11 && !data.collection11.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection11, type: .ProductCollection11   , sectionTitle:  self.titels["ProductCollection11"] as? String ?? "")
                )
            }
            
            else if item == .ProductCollection12 && !data.collection12.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection12, type: .ProductCollection12   , sectionTitle:  self.titels["ProductCollection12"] as? String ?? "")
                )
            }
            
            else if item == .ProductCollection13 && !data.collection13.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection13, type: .ProductCollection13   , sectionTitle:  self.titels["ProductCollection13"] as? String ?? "")
                )
            }
            else if item == .ProductCollection14 && !data.collection14.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection14, type: .ProductCollection14   , sectionTitle:  self.titels["ProductCollection14"] as? String ?? "")
                )
            }
            
            else if item == .ProductCollection15 && !data.collection15.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection15, type: .ProductCollection15   , sectionTitle:  self.titels["ProductCollection15"] as? String ?? "")
                )
            }
            
            else if item == .ProductCollection16 && !data.collection16.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection16, type: .ProductCollection16   , sectionTitle:  self.titels["ProductCollection16"] as? String ?? "")
                )
            }
            
            else if item == .ProductCollection17 && !data.collection17.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection17, type: .ProductCollection17   , sectionTitle:  self.titels["ProductCollection17"] as? String ?? "")
                )
            }
           
            else if item == .ProductCollection18 && !data.collection18.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection18, type: .ProductCollection18   , sectionTitle:  self.titels["ProductCollection18"] as? String ?? "")
                )
            }
           
            else if item == .ProductCollection19 && !data.collection19.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection19, type: .ProductCollection19   , sectionTitle:  self.titels["ProductCollection19"] as? String ?? "")
                )
            }
           
            else if item == .ProductCollection20 && !data.collection20.isEmpty {
                items.append(
                    collection1ViewModel (products: data.collection20, type: .ProductCollection20   , sectionTitle:  self.titels["ProductCollection20"] as? String ?? "")
                )
            }
           
            
            
            
            
            
            
            else if item == .partners {
//                #if HYPERLOCAL
//                if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
//                   status {
//                    items.append(
//                        HomeViewModelPartnerList(partners: data.hyperlocalData.partners)
//                    )
//                }
//                #endif
            }
        }
        
        
        if !data.currencyData.isEmpty{
            currencyData = data.currencyData
        }
        if !data.languageData.isEmpty{
            languageData = data.languageData
        }
        if !data.footerData.isEmpty{
            self.footerData = data.footerData
        }
        
        #if HYPERLOCAL
        self.hyperlocalData = data.hyperlocalData
        #endif
        guestCheckOut = data.guestCheckOut
        cartCount = data.cartCount
        self.defaultLanguage = data.defaultLanguage
        
        completion(true)
    }
}

//MARK:- TableView Methods

extension HomeViewModel : UITableViewDelegate , UITableViewDataSource {
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return items.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let item = items[indexPath.section]
        
        switch item.type {
        case .partners:
            #if HYPERLOCAL
            if let partnersAvailable = (item as? HomeViewModelPartnerList)?.isEmpty, !partnersAvailable {
                let cell:TopCategoryTableViewCell = tableView.dequeueReusableCell(withIdentifier: TopCategoryTableViewCell.identifier) as! TopCategoryTableViewCell
                cell.partnersList = ((item as? HomeViewModelPartnerList)?.partnerArr)!
                cell.collectionViewHeight.constant = SCREEN_WIDTH / 3 + 90
                cell.forPartners = true
                cell.partnersCallBack = { [unowned self] in
                    if let vc = self.homeViewController.storyboard?.instantiateViewController(withIdentifier: "SellerProfileController") as? SellerProfileController {
                        vc.sellerId = $0
                        vc.sellerName = $1
                        self.homeViewController.navigationController?.pushViewController(vc, animated: true)
                    }
                }
                cell.categoryCollectionView.reloadData()
                return cell;
            } else {
                let cell:WarningCell = tableView.dequeueReusableCell(withIdentifier: WarningCell.identifier) as! WarningCell
                return cell
            }
            #endif
        case .banner1  :
            
            
            let cell:BannerTableViewCell = tableView.dequeueReusableCell(withIdentifier: BannerTableViewCell.identifier) as! BannerTableViewCell
            cell.delegate = homeViewController
            cell.bannerCollectionModel = ((item as? HomeViewModelBannerItem)?.bannerCollectionModel)!
            cell.bannerTitel.text =   ((item as? HomeViewModelBannerItem)?.title)!
            cell.cellHeight = 150
            cell.cellWidth = 290
            cell.collectionView.reloadData()
            return cell
            
        case .banner2 :
            
            let cell:BannerTableViewCell = tableView.dequeueReusableCell(withIdentifier: BannerTableViewCell.identifier) as! BannerTableViewCell
            cell.delegate = homeViewController
            cell.bannerCollectionModel = ((item as? HomeViewModelAdditionalBannerItem)?.bannerCollectionModel)!
            cell.bannerTitel.text =   ((item as? HomeViewModelAdditionalBannerItem)?.title)!
            cell.cellHeight = 300
            cell.cellWidth = 210
          
            cell.collectionView.reloadData()
            return cell
            
            
        case .category:
            let cell:TopCategoryTableViewCell = tableView.dequeueReusableCell(withIdentifier: TopCategoryTableViewCell.identifier) as! TopCategoryTableViewCell
            cell.featureCategoryCollectionModel = ((item as? HomeViewModelCategoryItem)?.cataegoriesCollectionModel)!
            cell.collectionViewHeight.constant = SCREEN_WIDTH / 5.5 + 40
            cell.forPartners = false
            cell.delegate = homeViewController
            
            cell.categoryCollectionView.reloadData()
            return cell
            
            
        case .best:
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? HomeViewModelBestItem)?.bestProductCollectionModel)!
            // cell.prodcutCollectionView.reloadData()
            
            
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            let productListCount = findNumberofProductCount(count: cell.productCollectionModel.count)
            cell.newProductLabel.text =  titels["best"] as? String //   ((item as? HomeViewModelBestItem)?.sectionTitle)!
            cell.viewAllID = ((item as? HomeViewModelBestItem)?.viewAllID)!
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
           
            cell.prodcutCollectionView.reloadData()
           
          //  cell.layoutIfNeeded()
            
            return cell
            
        case .popular:
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.productCollectionModel = ((item as? HomeViewModelPopularItem)?.popularProductCollectionModel)!
            cell.IamIInhome = true
           
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
           // cell.myCarts = homeViewController.myCartViewModel.cartproductDataModel
            let productListCount = findNumberofProductCount(count:  cell.productCollectionModel.count)
//            cell.productCollectionViewHeight.constant =  340
           
            cell.newProductLabel.text =    titels["popular"] as? String //((item as? HomeViewModelPopularItem)?.sectionTitle)!
            cell.viewAllID = ((item as? HomeViewModelPopularItem)?.viewAllID)!
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            
             cell.prodcutCollectionView.reloadData()
           // cell.layoutIfNeeded()
            return cell;
        case .featured:
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? HomeViewModelFeatureItem)?.featuredProductCollectionModel)!
         //   cell.prodcutCollectionView.reloadData()
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            //cell.myCarts = homeViewController.myCartViewModel.cartproductDataModel
           // cell.frame = tableView.bounds
           // cell.layoutIfNeeded()
          //  cell.prodcutCollectionView.reloadData()
            let productListCount = findNumberofProductCount(count: cell.productCollectionModel.count)
            //cell.productCollectionViewHeight.constant =  340
           // cell.prodcutCollectionView.reloadData()
            cell.newProductLabel.text =  titels["featured"] as? String  //((item as? HomeViewModelFeatureItem)?.sectionTitle)!
            cell.viewAllID = ((item as? HomeViewModelFeatureItem)?.viewAllID)!
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            
            
            cell.prodcutCollectionView.reloadData()
           // cell.layoutIfNeeded()
            
            
            return cell;
        case .latest :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? HomeViewModelLatestItem)?.productCollectionModel)!
           // cell.prodcutCollectionView.reloadData()
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
           // cell.frame = tableView.bounds
            //cell.layoutIfNeeded()
           // cell.prodcutCollectionView.reloadData()
            let productListCount = findNumberofProductCount(count: cell.productCollectionModel.count)
           // cell.productCollectionViewHeight.constant =  340

            cell.newProductLabel.text = titels["latest"] as? String //((item as? HomeViewModelLatestItem)?.sectionTitle)!
            cell.viewAllID = ((item as? HomeViewModelLatestItem)?.viewAllID)!
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
       //     cell.myCarts = homeViewController.myCartViewModel.cartproductDataModel
         
          cell.prodcutCollectionView.reloadData()
         //  cell.layoutIfNeeded()
          //tableView.reloadDataWithAutoSizingCellWorkAround()
            return cell;
            
//            
        case .ProductCollection1 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
         //   cell.prodcutCollectionView.reloadData()
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection1"] as? String
            cell.viewAllID =  ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
        //   ((item as? collection1ViewModel)?.viewAllID)!
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            return cell
            
            
        case .ProductCollection2 :
            
            
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection2"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
        case .ProductCollection3 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection3"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
        case .ProductCollection4 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection4"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
        case .ProductCollection5 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection5"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
        case .ProductCollection6 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection6"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
        case .ProductCollection7 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection7"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
        case .ProductCollection8 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection8"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
    
            
        case .ProductCollection9 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection9"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
        case .ProductCollection10 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection10"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
            
        case .ProductCollection11 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection11"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
            
        case .ProductCollection12:
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection12"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
        case .ProductCollection13 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection13"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
            
        case .ProductCollection14 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection14"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
        case .ProductCollection15 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection15"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
            
        case .ProductCollection16 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection16"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
            
        case .ProductCollection17 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection17"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
        case .ProductCollection18 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection18"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
        case .ProductCollection19 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection19"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
        case .ProductCollection20 :
            let cell:ProductTableViewCell = tableView.dequeueReusableCell(withIdentifier: ProductTableViewCell.identifier) as! ProductTableViewCell
            cell.IamIInhome = true
            cell.productCollectionModel = ((item as? collection1ViewModel)?.CollectionModel)!
            cell.prodcutCollectionView.tag = indexPath.section
            cell.delegate = homeViewController
            cell.homeViewModel = homeViewController.homeViewModel
            cell.newProductLabel.text =  titels["ProductCollection20"] as? String
            cell.viewAllID = ((item as? collection1ViewModel)?.CollectionModel)?.first?.category ?? ""
            cell.items = self.items
            cell.controller = self.homeViewController
            cell.sectionValue = indexPath.section
            cell.prodcutCollectionView.reloadData()
            
            return cell
            
            
            
            
        case .recently:
            let cell:RecentViewTableViewCell = tableView.dequeueReusableCell(withIdentifier: RecentViewTableViewCell.identifier) as! RecentViewTableViewCell
            cell.recentCollectionModel = ((item as? HomeViewModelRecentViewItem)?.recentViewProductData)!
            cell.recentViewCollectionView.reloadData()
            cell.delegate = homeViewController
            
            return cell
     
            
            
            
            
        case .carousel:
            let cell:BrandTableViewCell = tableView.dequeueReusableCell(withIdentifier: BrandTableViewCell.identifier) as! BrandTableViewCell
            cell.brandCollectionModel = ((item as? HomeViewModelBrandItem)?.brandProduct)!
            cell.delegate = homeViewController
            tableView.reloadDataWithAutoSizingCellWorkAround()
            return cell;
        default:
            break
        }
        return UITableViewCell()
    }
    func findNumberofProductCount(count:Int)->CGFloat{
            var numberofProduct:CGFloat = 0
            if count % 2==0{
                numberofProduct = CGFloat(count/2)
            }else if count == 1{
                numberofProduct = 1
            }else{
                numberofProduct = CGFloat((count/2) + 1)
            }
            return numberofProduct
        }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        let item = items[indexPath.section]
        switch item.type {
        case .partners:
            #if HYPERLOCAL
            if let partnersAvailable = (item as? HomeViewModelPartnerList)?.isEmpty, !partnersAvailable {
                return SCREEN_WIDTH / 3 + 90
            } else {
                return UITableView.automaticDimension
            }
            #else
            return UITableView.automaticDimension
            #endif
        case .banner1:
            return 200
        case .banner2:
            return 350
        case .category:
            return SCREEN_WIDTH / 5.5 + 55
        case  .featured, .latest, .popular , .ProductCollection1 , .ProductCollection2 , .ProductCollection3 , .ProductCollection4 , .ProductCollection5 , .ProductCollection6 , .ProductCollection7 , .ProductCollection8 , .ProductCollection9 , .ProductCollection10 , .ProductCollection11  , .ProductCollection12 , .ProductCollection13 , .ProductCollection14 , .ProductCollection15 , .ProductCollection16 , .ProductCollection17 , .ProductCollection18 , .ProductCollection19 , .ProductCollection20 :
            return 350    //SCREEN_WIDTH / 2 + 140
        case .best :
            return 350 // UIScreen.main.bounds.width / 2 + 140
        case .recently:
            return SCREEN_WIDTH / 2 + 140
        case .carousel:
            return 200
        default:
            return 0
        }
    }
    
   

}
