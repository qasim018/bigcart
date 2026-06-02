//
//  HomeModel.swift
//  OpenCartMpV3
//
//  Created by kunal on 11/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//

import Foundation

class HomeModal {
    // ---- newbanners -----
    var bannerCollectionModel = [BannerData]()
    var banner2CollectionModel = [BannerData]()
    var banner3CollectionModel = [BannerData]()
    var banner4CollectionModel = [BannerData]()
    var banner5CollectionModel = [BannerData]()
    var banner6CollectionModel = [BannerData]()
    var banner7CollectionModel = [BannerData]()
    var banner8CollectionModel = [BannerData]()
    var banner9CollectionModel = [BannerData]()
    var banner10CollectionModel = [BannerData]()
    var banner11CollectionModel = [BannerData]()
    var banner12CollectionModel = [BannerData]()
    var banner13CollectionModel = [BannerData]()
    var banner14CollectionModel = [BannerData]()
    var banner15CollectionModel = [BannerData]()
    var banner16CollectionModel = [BannerData]()
    var banner17CollectionModel = [BannerData]()
    var banner18CollectionModel = [BannerData]()
    var banner19CollectionModel = [BannerData]()
    var banner20CollectionModel = [BannerData]()
    
    // ---------end new banners ----------
    
    // ---- new product collections  -----
    
    var collection1 = [Products]()
    var collection2 = [Products]()
    var collection3 = [Products]()
    var collection4 = [Products]()
    var collection5 = [Products]()
    var collection6 = [Products]()
    var collection7 = [Products]()
    var collection8 = [Products]()
    var collection9 = [Products]()
    var collection10 = [Products]()
    
    var collection11 = [Products]()
    var collection12 = [Products]()
    var collection13 = [Products]()
    var collection14 = [Products]()
    var collection15 = [Products]()
    var collection16 = [Products]()
    var collection17 = [Products]()
    var collection18 = [Products]()
    var collection19 = [Products]()
    var collection20 = [Products]()
    
    // ---------end new product collections  ----------
    
    
    
    var cataegoriesCollectionModel = [Categories]()
    var latestProductCollectionModel = [Products]()
    var best_product = [Products]()
    var featured_product = [Products]()
    var latest_product = [Products]()
    var popular_product = [Products]()
    var brandProduct = [BrandProducts]()
    
    var currencyData  = [Currency]()
    var languageData = [Languages]()
    var footerData = [FooterData]()
    var cartCount: Int = 0
    var defaultLanguage: String
    var guestCheckOut: Bool
    var home_sequence = [HomeModelSequence]()
    var home_sequence_title = [String : Any]()
        
 //   var home_titles : [homeTitles]? = [homeTitles(title: "Rehame 1", type: <#T##String#>)]
    #if HYPERLOCAL
    var hyperlocalData: HyperlocalData
    #endif
    
    
    
    
    init?(data : JSON) {
        
        
    //MARK: - NEW BANNERS ----------
       
        if let arrayData = data["banner1"].array{
            bannerCollectionModel =  arrayData.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner2Data = data["banner2"].array {
            
            banner2CollectionModel = banner2Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner3Data = data["banner3"].array {
            
            banner3CollectionModel = banner3Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner4Data = data["banner4"].array {
            
            banner4CollectionModel = banner4Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        if let banner5Data = data["banner5"].array {
            
            banner5CollectionModel = banner5Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner6Data = data["banner6"].array {
            
            banner6CollectionModel = banner6Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        if let banner7Data = data["banner7"].array {
            
            banner7CollectionModel = banner7Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner8Data = data["banner8"].array {
            
            banner8CollectionModel = banner8Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        if let banner9Data = data["banner9"].array {
            
            banner9CollectionModel = banner9Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        if let banner10Data = data["banner10"].array {
            
            banner10CollectionModel = banner10Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        
        if let banner11Data = data["banner11"].array {
            
            banner11CollectionModel = banner11Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner12Data = data["banner12"].array {
            
            banner12CollectionModel = banner12Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner13Data = data["banner13"].array {
            
            banner13CollectionModel = banner13Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner14Data = data["banner14"].array {
            
            banner14CollectionModel = banner14Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        
        if let banner15Data = data["banner15"].array {
            
            banner15CollectionModel = banner15Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        
        if let banner16Data = data["banner16"].array {
            
            banner16CollectionModel = banner16Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner17Data = data["banner17"].array {
            
            banner17CollectionModel = banner17Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner18Data = data["banner18"].array {
            
            banner18CollectionModel = banner18Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        
        if let banner19Data = data["banner19"].array {
            
            banner19CollectionModel = banner19Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
        if let banner20Data = data["banner20"].array {
            
            banner20CollectionModel = banner20Data.map({(value) -> BannerData in
                return  BannerData(data:value)
            })
        }
        
// END BANNERS MAPPING -----------------
        
        
// start new collection mapping -----------------
        if let array1 = data["ProductCollection1"].array {
            collection1 = array1.map {
                Products(data: $0)
            }
        }
        if let array2 = data["ProductCollection2"].array {
            collection2 = array2.map {
                Products(data: $0)
            }
        }
        
        
        if let array3 = data["ProductCollection3"].array {
            collection3 = array3.map {
                Products(data: $0)
            }
        }
        
        
        if let array4 = data["ProductCollection4"].array {
            collection4 = array4.map {
                Products(data: $0)
            }
        }
        
        
        if let array5 = data["ProductCollection5"].array {
            collection5 = array5 .map {
                Products(data: $0)
            }
        }
        
        
        if let array6 = data["ProductCollection6"].array {
            collection6 = array6.map {
                Products(data: $0)
            }
        }
        
        
        if let array7 = data["ProductCollection7"].array {
            collection7 = array7 .map {
                Products(data: $0)
            }
        }
        
  
        if let array8 = data["ProductCollection8"].array {
            collection8 = array8.map {
                Products(data: $0)
            }
        }
        
        
        if let array9 = data["ProductCollection9"].array {
            collection9 = array9.map {
                Products(data: $0)
            }
        }
        
        
        if let array10 = data["ProductCollection10"].array {
            collection10 = array10.map {
                Products(data: $0)
            }
        }
        if let array11 = data["ProductCollection11"].array {
            collection11 = array11.map {
                Products(data: $0)
            }
        }
        if let array12 = data["ProductCollection12"].array {
            collection12 = array12.map {
                Products(data: $0)
            }
        }
        if let array13 = data["ProductCollection13"].array {
            collection13 = array13.map {
                Products(data: $0)
            }
        }
        
        if let array14 = data["ProductCollection14"].array {
            collection14 = array14.map {
                Products(data: $0)
            }
        }
        
        if let array15 = data["ProductCollection15"].array {
            collection15 = array15.map {
                Products(data: $0)
            }
        }
        if let array16 = data["ProductCollection16"].array {
            collection16 = array16.map {
                Products(data: $0)
            }
        }
        
        if let array17 = data["ProductCollection17"].array {
            collection17 = array17.map {
                Products(data: $0)
            }
        }
        if let array18 = data["ProductCollection18"].array {
            collection18 = array18.map {
                Products(data: $0)
            }
        }
        if let array19 = data["ProductCollection19"].array {
            collection19 = array19.map {
                Products(data: $0)
            }
        }
        if let array20 = data["ProductCollection20"].array {
            collection20 = array20.map {
                Products(data: $0)
            }
        }
//-------   end  ---------
        
        
        if let arrayData1 = data["categories"].array{
            cataegoriesCollectionModel =  arrayData1.map({(value) -> Categories in
                return  Categories(data:value)
            })
        }
        
        if let arrayData = data["best_product"].array {
            best_product = arrayData.map {
                Products(data: $0)
            }
        }
        // ---
        if let arrayData = data["featured_product"].array {
            featured_product = arrayData.map {
                Products(data: $0)
            }
        }
        
     
        
        
        
        
        if let arrayData = data["latest_product"].array {
            latest_product = arrayData.map {
                Products(data: $0)
            }
        }
        
        if let arrayData = data["popular_product"].array {
            popular_product = arrayData.map {
                Products(data: $0)
            }
        }
        
        if let arrayData4 = data["carousel"].array{
            brandProduct =  arrayData4.map({(value) -> BrandProducts in
                return  BrandProducts(data:value)
            })
        }
        
        if let arrayData5 = data["currencies"]["currencies"].array{
            currencyData =  arrayData5.map({(value) -> Currency in
                return  Currency(data:value)
            })
        }
        
        if let arrayData6 = data["languages"]["languages"].array{
            languageData =  arrayData6.map({(value) -> Languages in
                return  Languages(data:value)
            })
        }
        
        if let arrayData6 = data["footerMenu"].arrayObject{
            footerData =  arrayData6.map({(value) -> FooterData in
                return  FooterData(data:JSON(value))
            })
        }
        
        guestCheckOut =  data["guest_status"].boolValue
        sharedPrefrence.set(data["languages"]["code"].stringValue, forKey: "language")
        sharedPrefrence.set(data["currencies"]["code"].stringValue, forKey: "currency")
        sharedPrefrence.synchronize()
        cartCount = data["cart"].intValue
        defaultLanguage = data["languages"]["code"].stringValue
        #if HYPERLOCAL
        hyperlocalData = HyperlocalData(data: data["location"])
        defaults.set(data["hyperlocal_status"].boolValue, forKey: "hyperlocal_status")
        #endif
        if defaults.object(forKey: "partner") != nil{
            if data["partner"].intValue  == 1{
                defaults.set("true", forKey: "partner")
            }else{
                defaults.set("false", forKey: "partner")
            }
            if data["partner_approve_required"].intValue  == 0{
                defaults.set("true", forKey: "partnerapprove")
            }else{
                defaults.set("false", forKey: "partnerapprove")
            }
            defaults.synchronize()
        }
        // -----
        
        
        if let titels  = data["home_sequence_title"].object as? [String : Any]  {
            self.home_sequence_title = titels
   
        }
        
        
        
        if let array = data["home_sequence"].array {
            home_sequence = array.map {
                if $0 == "banner1" {
                    
                    return .banner1
                } else if $0 == "banner2" {
                    return.banner2
                }
                
                else if $0 == "banner3" {
                    return .banner3
                }
                
                else if $0 == "banner4" {
                    return .banner4
                }
                else if $0 == "banner5" {
                    return .banner5
                }
                
                else if $0 == "banner6" {
                    return .banner6
                }
                else if $0 == "banner7" {
                    return .banner7
                }
                else if $0 == "banner8" {
                    return .banner8
                }
                else if $0 == "banner9" {
                    return .banner9
                }
                else if $0 == "banner10" {
                    return .banner10
                }
                else if $0 == "banner11" {
                    return .banner11
                }
                else if $0 == "banner12" {
                    return .banner12
                }
                else if $0 == "banner13" {
                    return .banner13
                }
                else if $0 == "banner14" {
                    return .banner14
                }
                else if $0 == "banner15" {
                    return .banner15
                }
                else if $0 == "banner16" {
                    return .banner16
                }
                else if $0 == "banner17" {
                    return .banner17
                }
                else if $0 == "banner18" {
                    return .banner18
                }
                else if $0 == "banner19" {
                    return .banner19
                }
                else if $0 == "banner20" {
                    return .banner20
                }
                
                
                
                else if $0 == "ProductCollection1" {
                    return .ProductCollection1
                }
                else if $0 == "ProductCollection2" {
                    return .ProductCollection2
                }
                else if $0 == "ProductCollection3" {
                    return .ProductCollection3
                }
                else if $0 == "ProductCollection4" {
                    return .ProductCollection4
                }
                else if $0 == "ProductCollection5" {
                    return .ProductCollection5
                }
                else if $0 == "ProductCollection6" {
                    return .ProductCollection6
                }
                else if $0 == "ProductCollection7" {
                    return .ProductCollection7
                }
                else if $0 == "ProductCollection8" {
                    return .ProductCollection8
                }
                else if $0 == "ProductCollection9" {
                    return .ProductCollection9
                }
                else if $0 == "ProductCollection10" {
                    return .ProductCollection10
                }
                else if $0 == "ProductCollection11" {
                    return .ProductCollection11
                }
                else if $0 == "ProductCollection12" {
                    return .ProductCollection12
                }
                else if $0 == "ProductCollection13" {
                    return .ProductCollection13
                }
                else if $0 == "ProductCollection14" {
                    return .ProductCollection14
                }
                else if $0 == "ProductCollection15" {
                    return .ProductCollection15
                }
                else if $0 == "ProductCollection16" {
                    return .ProductCollection16
                }
                else if $0 == "ProductCollection17" {
                    return .ProductCollection17
                }
                else if $0 == "ProductCollection18" {
                    return .ProductCollection18
                }
                else if $0 == "ProductCollection19" {
                    return .ProductCollection19
                }
                else if $0 == "ProductCollection20" {
                    return .ProductCollection20
                }
                
                
                else if $0 == "category" {
                    return .category
                } else if $0 == "best" {
                    return .best
                } else if $0 == "carousel" {
                    return .carousel
                } else if $0 == "featured" {
                    return .featured
                } else if $0 == "latest" {
                    return .latest
                } else if $0 == "popular" {
                    return .popular
                } else if $0 == "recently" {
                    return .recently
                } else if $0 == "partners" {
                    return .partners
                } else {
                    return .none
                }
            }
        }

        
    print("---home_sequence_title ----")
    print(data["home_sequence_title"])
    print("------home_sequence ------ ")
    print(data["home_sequence"])
        
    }

    
    
    enum HomeModelSequence {
        case partners, banner1, category, best, carousel, featured, latest, popular, recently, banner2 , banner3 , banner4 , banner5 , banner6 , banner7 , banner8 , banner9 , banner10 , banner11 , banner12 , banner13 , banner14 , banner15 , banner16 , banner17 , banner18 , banner19 , banner20 , ProductCollection1 , ProductCollection2 , ProductCollection3 , ProductCollection4 , ProductCollection5 , ProductCollection6 , ProductCollection7 , ProductCollection8 , ProductCollection9 , ProductCollection10 , ProductCollection11 , ProductCollection12 , ProductCollection13 , ProductCollection14 , ProductCollection15 , ProductCollection16 , ProductCollection17 , ProductCollection18 , ProductCollection19 , ProductCollection20  ,none
    }
    
    
    
}

#if MARKETPLACE || HYPERLOCAL
struct HyperlocalData {
    var session_location: Bool
    var partners = [SellModel]()
    var location: String
    var latitude: Double
    var longitude: Double
    
    init(data: JSON) {
        session_location = data["session_location"].boolValue
        if let arr = data["partners"].array {
            partners = arr.map { SellModel(data: $0) }
        }
        location = data["location"].stringValue
        latitude = data["latitude"].doubleValue
        longitude = data["longitude"].doubleValue
        
    }
}
#endif

struct FooterData{
    var information_id: String
    var title: String
    
    init(data:JSON) {
        self.information_id = data["information_id"].stringValue
        self.title = data["title"].stringValue.html2String
    }
}






struct BannerData{
    var bannerType: String
    var imageUrl: String
    var bannerLink: String
    var bannerName: String
    var dominant_color: String
    var isRestaurantOpen: Bool
    var isRestaurantText: String
    
    init(data:JSON){
        bannerType = data["type"].stringValue
        imageUrl  = data["image"].stringValue
        bannerLink = data["link"].stringValue
        bannerName = data["title"].stringValue
        isRestaurantOpen = data["isRestaurantOpen"].boolValue
        isRestaurantText = data["isRestaurantText"].stringValue
        self.dominant_color = data["dominant_color"].stringValue
    }
}

struct Categories{
    var id: String
    var name: String
    var image: String
    var thumbnail: String
    var dominant_color: String
    var dominant_color_icon: String
    var isChild: Bool
    
    init(data:JSON){
        if let splitedName = data["name"].stringValue.split(separator: "(").first?.description {
            name = splitedName
        } else {
            name = ""
        }
        id = data["path"].stringValue
        image = data["icon"].stringValue
        self.thumbnail = data["image"].stringValue
        self.dominant_color = data["dominant_color"].stringValue
        self.dominant_color_icon = data["dominant_color_icon"].stringValue
        isChild = data["child_status"].boolValue
    }
}

class Products{
    var hasOption: Int
    var name: String
    var price: String
    var productID: String
    var rating: String
    var ratingValue: Double
    var specialPrice: Float
    var image: String
    var formatted_special: String
    var isInWishList: Int = 0
    var dominant_color: String
    var is_ar: Bool = false
    var quantity: String
    var description: String
    var cart_already_status: Int = 0
    var cart_quantity : Int
    var catalog_price : Int
    var category : String = ""
    var options:OptionsObj
    
    init(data:JSON) {
        self.hasOption = data["hasOption"].intValue
        self.name = data["name"].stringValue
        self.price = data["price"].stringValue
        self.options = OptionsObj(data: data["options"])
        self.productID = data["product_id"].stringValue
        self.rating = data["rating"].stringValue
        self.ratingValue = data["rating"].doubleValue
        self.specialPrice = data["special"].floatValue
        self.image = data["thumb"].stringValue
        self.formatted_special = data["formatted_special"].stringValue
        self.isInWishList = data["wishlist_status"].intValue
        self.dominant_color = data["dominant_color"].stringValue
        self.cart_already_status = data["cart_already_status"].intValue
        self.cart_quantity = data["cart_quantity"].intValue
        self.category =  data["category"].stringValue
        self.catalog_price = data["catalog_price"].intValue
        quantity = data["quantity"].stringValue
        
        if data["is_ar"].intValue == 1{
            self.is_ar = true
        }
        description = data["description"].stringValue
    }
}


class OptionsObj  {
    
    var required : String?
    var product_option_value : [Product_option_value_Obj]?
    var value : String?
    var type : String?
    var product_option_id : String?
    var option_id : String?
    var name : String?


    init(data:JSON) {

        required = data["required"].stringValue
        product_option_value = [Product_option_value_Obj(data: data["product_option_value"])]
        value = data["value"].stringValue
        type = data["type"].stringValue
        product_option_id = data["product_option_id"].stringValue
        option_id = data["option_id"].stringValue
        name = data["name"].stringValue
    }
}


class Product_option_value_Obj {
    var seller_name : String?
    var price_new : String?
    var product_option_value_id : String?
    var seller_feedback_total : String?
    var companylogo : String?
    var link : String?
    var companybanner : String?
    var option_value_id : String?
    var image : String?
    var price : String?
    var price_prefix : String?
    var seller_avatar : String?
    var price_float : Int?
    var price_float_new : Int?
    var name : String?
    var seller_id : String?

    init(data:JSON) {

        seller_name = data["seller_name"].stringValue
        price_new = data["price_new"].stringValue
        product_option_value_id = data["product_option_value_id"].stringValue
        seller_feedback_total = data["seller_feedback_total"].stringValue
        companylogo = data["companylogo"].stringValue
        link = data["link"].stringValue
        companybanner = data["companybanner"].stringValue
        option_value_id = data["option_value_id"].stringValue
        image = data["image"].stringValue
        price = data["price"].stringValue
        price_prefix = data["price_prefix"].stringValue
        seller_avatar = data["seller_avatar"].stringValue
        price_float = data["price_float"].intValue
        price_float_new = data["price_float_new"].intValue
        name = data["name"].stringValue
        seller_id = data["seller_id"].stringValue
    }

}


struct BrandProducts{
    var image: String
    var  link: String
    var title: String
    var dominant_color: String
    
    init(data:JSON) {
        self.image = data["image"].stringValue
        self.link = data["link"].stringValue
        self.title = data["title"].stringValue
        self.dominant_color = data["dominant_color"].stringValue
    }
}

struct Currency {
    var code: String
    var title: String
    
    init(data:JSON) {
        self.code = data["code"].stringValue
        self.title = data["title"].stringValue
    }
}

struct Languages {
    var code: String
    var title: String
    
    init(data:JSON){
        self.code = data["code"].stringValue
        self.title = data["name"].stringValue
    }
}

//MARK:- HomeViewModelIten

protocol HomeViewModelItem {
    var type: HomeModal.HomeModelSequence { get }
    var sectionTitle: String { get }
    var rowCount: Int { get }
}
#if MARKETPLACE || HYPERLOCAL
class HomeViewModelPartnerList: HomeViewModelItem {
    var type: HomeModal.HomeModelSequence {
        return .partners
    }
    
    var sectionTitle: String {
        return ""
    }
    
    var rowCount: Int {
        return partnerArr.count
    }
    
    var partnerArr = [SellModel]()
    var isEmpty: Bool
    
    init(partners: [SellModel]) {
        self.partnerArr = partners
        isEmpty = self.partnerArr.isEmpty
    }
    
}
#endif
class HomeViewModelBannerItem: HomeViewModelItem {
    var type: HomeModal.HomeModelSequence {
        return .banner1
    }
    
    var sectionTitle: String {
        return ""
    }
 
    var title : String = ""
    
    var rowCount: Int {
        return bannerCollectionModel.count
    }
    
    var bannerCollectionModel = [BannerData]()
    
    init(categories: [BannerData] , title : String) {
        self.bannerCollectionModel = categories
        self.title = title
    }

}


class HomeViewModelAdditionalBannerItem: HomeViewModelItem {
    var type: HomeModal.HomeModelSequence {
        return .banner2
    }
    
    var sectionTitle: String {
        return ""
    }
 
    var title : String = ""
    
    var rowCount: Int {
        return bannerCollectionModel.count
    }
    
    var bannerCollectionModel = [BannerData]()
    
    init(categories: [BannerData] , title : String) {
        self.bannerCollectionModel = categories
        self.title = title
    }

}


class HomeViewModelLatestItem: HomeViewModelItem {
    var type: HomeModal.HomeModelSequence {
        return .latest
    }
    
    var sectionTitle: String {
        return "Latest Product".localized
    }
    
    var viewAllID: String {
        return "latestProduct"
    }

    var rowCount: Int {
        return productCollectionModel.count
    }
    
    var productCollectionModel = [Products]()
    
    init(products: [Products]) {
        productCollectionModel = products
    }
    
}




class collection1ViewModel : HomeViewModelItem {
    
    var type: HomeModal.HomeModelSequence
    var sectionTitle: String
    var viewAllID: String {
        return "358"
    }
    var rowCount: Int {
        return CollectionModel.count
    }
    
    var CollectionModel = [Products]()
    
    init(products: [Products] , type : HomeModal.HomeModelSequence , sectionTitle : String  ) {
        self.CollectionModel = products
        self.type = type
        self.sectionTitle = sectionTitle
        
    }
    
    
}







class HomeViewModelFeatureItem: HomeViewModelItem {
    var type: HomeModal.HomeModelSequence {
        return .featured
    }
    
    var sectionTitle: String {
        return "Feature Product".localized
    }

    var viewAllID: String {
        return "featured"
    }
    
    var rowCount: Int {
        return featuredProductCollectionModel.count
    }
    
    var featuredProductCollectionModel = [Products]()
    
    init(products: [Products]) {
        self.featuredProductCollectionModel = products
    }
}

class HomeViewModelBestItem: HomeViewModelItem {
    var type: HomeModal.HomeModelSequence {
        return .best
    }
    
    var sectionTitle: String {
        return   "Best Product".localized
    }
  
    
    var viewAllID: String {
        return "getBestProducts"
    }
    
    var rowCount: Int {
        return bestProductCollectionModel.count
    }
    
    var bestProductCollectionModel = [Products]()
    
    init(products: [Products]) {
        self.bestProductCollectionModel = products
    }
}

class HomeViewModelPopularItem: HomeViewModelItem {
    var type: HomeModal.HomeModelSequence {
        return .popular
    }
    
    var sectionTitle: String {
        return "Popular Product".localized
    }
    
    var viewAllID: String {
        return "getPopularProducts"
    }

    var rowCount: Int {
        return popularProductCollectionModel.count
    }
    
    var popularProductCollectionModel = [Products]()
    
    init(products: [Products]) {
        self.popularProductCollectionModel = products
    }
}




class HomeViewModelRecentViewItem: HomeViewModelItem    {
    var type: HomeModal.HomeModelSequence {
        return .recently
    }
    
    var sectionTitle: String {
        return "Recent Product".localized
    }
    
    var rowCount: Int {
        return recentViewProductData.count
    }
    
    var recentViewProductData = [Productcollection]()
    
    init(categories: [Productcollection]) {
        self.recentViewProductData = categories
    }
}

class HomeViewModelBrandItem: HomeViewModelItem {
    var type: HomeModal.HomeModelSequence {
        return .carousel
    }
    
    var sectionTitle: String {
        return ""
    }
    
    var rowCount: Int {
        return brandProduct.count
    }
    
    var brandProduct = [BrandProducts]()
    
    init(categories: [BrandProducts]) {
        self.brandProduct = categories
    }
}

class HomeViewModelCategoryItem: HomeViewModelItem {
    var type: HomeModal.HomeModelSequence {
        return .category
    }
    
    var sectionTitle: String {
        return ""
    }
    
    var rowCount: Int {
        return cataegoriesCollectionModel.count
    }
    
    var cataegoriesCollectionModel = [Categories]()
    
    init(categories: [Categories]) {
        self.cataegoriesCollectionModel = categories
    }
}
