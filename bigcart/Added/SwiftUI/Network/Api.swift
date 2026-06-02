//
//  NetworkManager.swift
//  Tabby
//
//  Created by ilya.kuznetsov on 26.08.2021.
//

import Foundation

var installmentCountTaddy = "0"
var idTaddy = "0"
var responseStringTaddy = ""
final class Api {
    static let shared = Api()
    
    private let createSessionUrlProd = "https://api.tabby.ai/api/v2/checkout"
    private let createSessionUrlStage = "https://api.tabby.dev/api/v2/checkout"
    
    private init() {}
    
    func createSession(payload: TabbyCheckoutPayload, apiKey: String, env: Env, completed: @escaping (Result<CheckoutSession, CheckoutError>) -> Void) {
        var jsonBody: String = ""
        do {
            let jsonData = try JSONEncoder().encode(payload)
            jsonBody = String(data: jsonData, encoding: .utf8)!
        } catch {
            completed(.failure(.invalidData))
            return
        }
        
        let createSessionUrl = env == .prod ? createSessionUrlProd : createSessionUrlStage
        
        guard let url = URL(string: createSessionUrl) else {
            completed(.failure(.invalidUrl))
            return
        }
        
       
     
        var request = URLRequest(url: url)
        
        request.httpMethod = "POST"
        
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        request.httpBody = jsonBody.data(using: String.Encoding.utf8)
        
        print("tabby request : \(request)")
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
        
            
            if let data1 = data {
                print("✈️ tabby response ✈️")
                let data11 = try? JSONSerialization.jsonObject(with: data1 , options: .allowFragments)
                debugPrint(JSON(data11 ?? "🌝"))

                
                
//                let obj =
                
                
                
                responseStringTaddy = extractPaymentObject(from: JSON(data11 ?? "").rawString() ?? "") ?? ""
//                responseStringTaddy = (JSON(data11 ?? "🌝")).rawString() ?? ""
                //data11 as? String ?? ""//self.dataConvertion(data11: data11 as? Data)
                debugPrint(responseStringTaddy)
                if let orderSummary = extractOrderSummary(from: JSON(data11 ?? "").rawValue as! [String : Any]) {
                    
                    idTaddy = "\(orderSummary.orderid)"
                    installmentCountTaddy = "\(orderSummary.installmentCount)"
//                    orderSummary.productItems.forEach { item in
//                        print("Product: \(item.title), Quantity: \(item.quantity), Price per unit: \(item.unitPrice)")
//                    }
                }
            }
            
            
            
            if let _ = error {
                completed(.failure(.unableToComplete))
                return
            }
            
            
            guard let response = response as? HTTPURLResponse, response.statusCode == 200 else {
                completed(.failure(.invalidResponse))
                return
            }
            
            
            
            
            guard let data = data else {
                completed(.failure(.noResponse))
                return
            }
            
   
            
            do {
                
                
                
                
                let decoder = JSONDecoder()
                let decodedResponse = try decoder.decode(CheckoutSession.self, from: data)
                completed(.success(decodedResponse))
            } catch {
                completed(.failure(.unableToDecode))
            }
        }
        task.resume()
    }
    
    
    func dataConvertion(data11: Data?) -> String {
        
        if let validData = data11 {
            let json = JSON(validData)
            if let jsondata = json.rawValue as? [String: Any] {
                do {
                    // Convert the dictionary to JSON data
                    let jsonData = try JSONSerialization.data(withJSONObject: jsondata, options: .prettyPrinted)
                    
                    // Convert JSON data to JSON string
                    if let jsonString = String(data: jsonData, encoding: .utf8) {
                        print("JSON String: \(jsonString)")
                        return jsonString
                    }
                } catch {
                    print("Error converting dictionary to JSON string: \(error.localizedDescription)")
                }
            } else {
                print("Failed to parse JSON")
            }
        } else {
            print("Invalid data")
        }
        return ""
    }
}
