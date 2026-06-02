//
//  DBManager.swift
//  RealmDatabase
//
//  Created by kunal on 22/03/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import Foundation
import RealmSwift
import UIKit

class DBManager {
    
    public var database:Realm?
    static let sharedInstance = DBManager()
    
    private init() {
        do{
            database = try Realm()
        }catch{
            print(error)
        }
    }
    
    func storeDataToDataBase(data:String,ApiName:String,dataBaseObject:AllDataCollection) {
        // Realm DB Location:
        print(Realm.Configuration.defaultConfiguration.fileURL ?? "")
        
        let result =  DBManager.sharedInstance.database?.object(ofType: AllDataCollection.self, forPrimaryKey: ApiName)
       // DBManager.sharedInstance.database?.beginWrite()
       
        if let previousData = result {
            try? DBManager.sharedInstance.database?.write {
                previousData.data = data
            }
        } else {
            
            try? DBManager.sharedInstance.database?.write {
                dataBaseObject.data = data
                dataBaseObject.ApiName = ApiName
                DBManager.sharedInstance.database?.add(dataBaseObject, update: .all)
            }
        }
    }
    func storeDataToDataBase1(data: String, eTag: String, hashKey: String) {
        let dataBaseObject = GetHashKey.sharedInstance.getDataBaseObject()
        
        if dataBaseObject.hashKey == "" {
            dataBaseObject.hashKey = hashKey
        }
        
        do {
            //Realm().beginWrite()
           // realm.commitWrite()
            try DBManager.sharedInstance.database?.write {
                dataBaseObject.data = data
                dataBaseObject.eTag = eTag
                DBManager.sharedInstance.database?.add(dataBaseObject, update: .all)
            }
        } catch {
            print("Error occurred \(error)")
        }
        
    }
    func convertToDictionary(hashKey: String) -> [String: Any]? {
        
        
        var resultData = [String:Any]()
        
        do {
            try DBManager.sharedInstance.database?.write {
                let result =  DBManager.sharedInstance.database?.object(ofType: AllDataCollection.self, forPrimaryKey: hashKey)
                if let data = result?.data {
                    if let data1 = data.data(using: .utf8) {
                        do {
                            resultData = try JSONSerialization.jsonObject(with: data1, options: []) as? [String: Any] ?? [:]
                        } catch {
                            print(error.localizedDescription)
                        }
                    }

//                    resultData = JSON(NetworkManager.sharedInstance.convertToDictionary(text: data) ?? [:])
                }
            }
        } catch {
            print("Error occurred \(error)")
        }
        
        return resultData
        
        
    }
    func deleteSpecificFromDatabase(hashKey: String) {
        do {
            _ =  try database?.write {
                if let result =  DBManager.sharedInstance.database?.object(ofType: AllDataCollection.self, forPrimaryKey: hashKey) {
                database?.delete(result)
                }
                
                
            }
        } catch let error as NSError {
            print("ss", error)
        }
        
    }
    func getJSONDatafromDatabase(ApiName:String , taskCallback: @escaping (Bool,
        JSON?) -> Void) {
        var resultData:JSON = []
        do {
            try DBManager.sharedInstance.database?.write {
                let result =  DBManager.sharedInstance.database?.object(ofType: AllDataCollection.self, forPrimaryKey: ApiName)
                if result?.data != nil {
                    resultData = JSON(NetworkManager.sharedInstance.convertToDictionary(text: (result?.data)!) ?? [:])
                }
            }
        } catch {
            print(error)
        }
        if resultData.isEmpty {
            taskCallback(false,resultData)
        } else {
            taskCallback(true,resultData)
        }
    }
    
    func deleteAllFromDatabase() {
        do{
            try DBManager.sharedInstance.database?.write {
                database?.deleteAll()
            }
        } catch let error as NSError {
            print("ss", error)
        }
    }
}
extension Object {
    static func deleteAll(`in` realm: Realm) throws {
        let allObjects = realm.objects(self)
        try! realm.write {
            realm.delete(allObjects)
        }
    }
}
