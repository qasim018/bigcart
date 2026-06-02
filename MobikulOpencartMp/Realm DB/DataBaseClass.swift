/*
 Mobikul_Magento2V3_App
 @Category Webkul
 @author Webkul
 Created by: kunal on 16/07/18
 FileName: DataBaseClass.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license https://store.webkul.com/license.html
 */
import RealmSwift

class AllDataCollection: Object {
    @objc dynamic var ApiName:String = ""
    @objc dynamic var hashKey: String = ""
    @objc dynamic var data:String = ""
    @objc dynamic var eTag: String = ""
    @objc dynamic var timeStamp: String = String(Date().ticks)
    
    override static func primaryKey() -> String? {
        return "hashKey"
    }
   
}
//class AllDataCollection: Object {
//
//    @objc dynamic var data: String = ""
//    @objc dynamic var eTag: String = ""
//
//
//    override static func primaryKey() -> String? {
//        return "hashKey"
//
//    }
//
//}
class GetHashKey {
    private init() {
        
    }
    
    static let sharedInstance = GetHashKey()
    
    func getDataBaseObject() -> AllDataCollection {
        return AllDataCollection()
    }
    
    func getHashKey(controllerName: String) -> String {
        let defaults = UserDefaults.standard;
        
        let sessionId = defaults.object(forKey:"wk_token");
        var valueForHashKey = [String]()
        
        valueForHashKey.append(sessionId as! String)
      //  valueForHashKey.append(Defaults.customerToken ?? "")
        ///valueForHashKey.append(Defaults/
        valueForHashKey.append(defaults.object(forKey:"currency") as! String)
        
        return NetworkManager.sharedInstance.getHashKey(forView: controllerName, keys: valueForHashKey)
        
    }
    
    //    var dataBaseObject = AllDataCollection()
}
