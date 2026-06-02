//
//  orderReview+tabby.swift
//  bigcart
//
//  Created by Reham Ayman on 20/01/2024.
//

import UIKit
import SwiftUI
import Alamofire


extension OrderReview {
    
    
    //MARK: - TABBY INTEGRATION METHODS
    
    func tabbyIntegration (postalCode : String , city : String , itemsCount : Int , cardId : String , clientEmail : String , clientPhone : String  , clientName : String  , totalAmount : Double  , address : String  , allItemsString : [String]  ) {
        

        
        
        var itemss : [OrderItem] = []
        
        for i in self.orderReviewViewModel.getTotalProducts {
            let item = OrderItem(quantity: Int ( i.quantity ) ?? 1  , reference_id: i.productId ?? cardId  , title: i.productName , unit_price: String( i.priceNum ) , category: i.model)
            
            itemss.append(item)
        }
        
        
        
        let customerPayment = Payment(
            amount: totalAmount.removeZerosFromEnd() ,
            currency: "SAR",
            description:  allItemsString.joined(separator: " + ") ,
            buyer: Buyer(
                email: clientEmail ,
                phone: clientPhone ,
                name: clientName ,
                dob: nil
            ),
            // "2022-08-24T14:15:22Z
            buyer_history: BuyerHistory(registered_since: MyCart.tabbyData.addedAt , loyalty_level: MyCart.tabbyData.loyality == false ? 0 : 1 ),
            order: Order(
                reference_id: cardId ,
                items: itemss
                //,
                //  shipping_amount: "50",
                // tax_amount: "100"
            ),
            
            order_history:[OrderHistoryTabby(purchased_at: Date().iso8601withFractionalSeconds , amount: totalAmount.removeZerosFromEnd(),
            payment_method: nil, status: .new, buyer: Buyer(
            email: clientEmail ,
            phone: clientPhone ,
            name: clientName ,
            dob: nil),
            items: nil, shipping_address: ShippingAddress(
                              address: address ,
                              city: city ,
                              zip: postalCode
                          )
                        )
            ],
            
            shipping_address: ShippingAddress(
                address: address ,
                city: city ,
                zip: postalCode
            )
        )
        guard let lang =  UserDefaults.standard.string(forKey: "language") else { return }
        let myTestPayment = TabbyCheckoutPayload(merchant_code: "bigcartapp", lang: lang.contains("ar")  ? "ar" : "en" , payment: customerPayment )
        TabbySDK.shared.configure(forPayment: myTestPayment ) { result in
            
            print(result)
            
            switch result {
            case .success(let s):
                // 1. Do something with sessionId (this step is optional)
                print("sessionId: \(s.sessionId)")
                self.tabbySesstionId = s.sessionId
                // 2. Do something with paymentId (this step is optional)
                print("paymentId: \(s.paymentId)")
                self.tabbyPaymentId = s.paymentId
                
                
                // 2. Grab avaibable products from session and enable proper
                // payment method buttons in your UI (this step is required)
                print("tabby available products: \(s.tabbyProductTypes)")
                if s.status == .created  {
                    if (s.tabbyProductTypes.contains(.installments)) {
                        self.presentTappySheet(ammount : totalAmount, paymentId: s.paymentId)
                    }
                }
                
                
                
            case .failure(let error):
                // Do something when Tabby checkout session POST requiest failed
                print(" ❌tabby error ❌")
                print(error)
                print(customerPayment)
                self.presentErrorScreen(error: "")
            }
        }
    }
    
    
    
    
    
    
    private func checkRetriveRequest () {
        self.retriveRequest()
        if  self.returnedStatus != "authorized"  {
            DispatchQueue.global(qos: DispatchQoS.QoSClass.default).async {
                self.timer =  Timer.scheduledTimer(timeInterval: 120  , target: self, selector: #selector(self.retriveRequest), userInfo: nil, repeats: true)
                RunLoop.current.add(self.timer, forMode: .common)
                RunLoop.current.run()
            }
        }
    

    }
    
    
    @objc func retriveRequest()  {
        NSLog("hello World")
        print("✈️✈️✈️✈️✈️✈️")
        
        // tabby retrive request
        let url =  "https://api.tabby.ai/api/v2/payments/\(self.tabbyPaymentId)"
        let headers = [
               "Authorization": "Bearer sk_caf5c27b-9c31-4abe-b382-35b5f19826db",
               "Content-Type": "application/json"
           ]
        
        
        Alamofire.request(url, method: .get, parameters: nil , encoding: JSONEncoding.default, headers: headers).responseJSON
        { response in
            print("🚨🚨url🚨🚨\( url)")
            print ( "----- result data after decoding ----- ")
            if let responseData = response.data,
               let data = try? JSONSerialization.jsonObject(with: responseData, options: .allowFragments) {
                debugPrint(JSON(data))
                
                let json = try? JSONSerialization.jsonObject(with:responseData, options :[]) as? [String:Any]
                let status = json?["status"] as? String
                if status == "AUTHORIZED" || status == "authorized"   || status == "CLOSED"   || status == "closed"   { // add if close !!1
                    print("stop timer authorized  request ✅ ")
                    self.returnedStatus = "authorized"
                    self.timer.invalidate()
                   
                } else {
                    print("not authorized  request ")
                }
                
            }
         
            
            
            
        
            switch response.result {
            case .success(let resultData):
                print ( "----- success retrive req result data ----- ")
                print(resultData)
                
               
            case .failure(let error):
                print(error)
            @unknown default:
                print("def")
                
            }
        }
        
        
        
        
        
//        
//        DispatchQueue.global(qos: DispatchQoS.QoSClass.default).asyncAfter(wallDeadline: .now() + 3 ) {
//            print("stop timeer ")
//            self.timer.invalidate()
//        }
        
    }
    
    
    //MARK: - PRESENT TABBY SWIFTUI SHEET
    
    
    private func presentTappySheet (ammount : Double, paymentId: String) {
        if #available(iOS 14.0, *) {
            let hostingController = UIHostingController(rootView:
                                                            TabbyCheckout(productType: .installments , onResult: { [self] result in
                print("TABBY RESULT: \(result) !")
                
                let sessionId = self.defaults.object(forKey:"wk_token")
                var requstParams = [String:Any]()
                requstParams["wk_token"] = sessionId
                requstParams["source"] = "checkout"
                requstParams["payment_id"] = paymentId
                requstParams["amount"] = "\(ammount.withFormattedAmount) SAR"
                
                switch result {
                case .authorized:
                    // Do something else when Tabby authorized customer
                    // probably navigation back to Home screen, refetching, etc.
                    print(".authorized:")
                    
                    requstParams["status"] = "authorized"
                    requstParams["res"] = responseStringTaddy
                    
                    NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname: "checkout/addTransactionTabby" , cuurentView: self)
                    { success,responseObject in
                    }

                    self.tabbyCaptureRequest(paymentId: self.tabbyPaymentId, amount: ammount) { success,response  in
                        
                        requstParams["status"] = "captured"
                        requstParams["res"] = response
                        
                        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname: "checkout/addTransactionTabby" , cuurentView: self)
                        { success,responseObject in
                        }
                    }
//                    self.tabbyCaptureRequest(paymentId: self.tabbyPaymentId, ammount: ammount)
                                        
                    self.dismiss(animated: true) { [self] in
                        self.presentSuccessScreen(message: "authorized", amount: "\(ammount)  SAR")
                    }
                    
                    break
                case .rejected:
                    // Do something else when Tabby rejected customer
                    print("rejected")
                    
                    requstParams["status"] = "rejected"
                    requstParams["res"] = responseStringTaddy
                    
                    NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname: "checkout/addTransactionTabby" , cuurentView: self)
                    { success,responseObject in
                    }

                    
                    self.dismiss(animated: true)
                    self.callingHttppApi(state: 0, message: "rejected", amount: "\(ammount) SAR" ) { orderId in
                    }
                    self.presentErrorScreen(error: "rejected")
                    break
                case .close:
                    

                    requstParams["status"] = "closed"
                    requstParams["res"] = responseStringTaddy
                    
                    NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname: "checkout/addTransactionTabby" , cuurentView: self)
                    { success,responseObject in
                    }
                    
                    // Do something else when customer closed Tabby checkout
                    self.dismiss(animated: true)
                    break
                case .expired:
                    // Do something else when session expired
                    // We strongly recommend to create new session here by calling
                    // TabbySDK.shared.configure(forPayment: myTestPayment) { result in ... }
                    
                    requstParams["status"] = "expired"
                    requstParams["res"] = responseStringTaddy
                    
                    NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname: "checkout/addTransactionTabby" , cuurentView: self)
                    { success,responseObject in
                        print(responseObject)
                    }

                    
                    self.dismiss(animated: true)
                    print(".expired:")
                    break
                }
            })
            )
            self.present(hostingController, animated: true, completion: nil)
        } else {
            // Fallback on earlier versions
        }
    }
    
    
    private func tabbyCaptureRequest(paymentId: String, amount: Double, completion: @escaping (Bool, String?) -> Void) {
        let url = "https://api.tabby.ai/api/v2/payments/\(paymentId)/captures"
        let params: [String: Any] = ["amount": (amount).withFormattedAmount]
        let headers = [
            "Authorization": "Bearer sk_caf5c27b-9c31-4abe-b382-35b5f19826db",
            "Content-Type": "application/json"
        ]
        
        Alamofire.request(url, method: .post, parameters: params, encoding: JSONEncoding.default, headers: headers)
            .responseJSON { response in
                print("🚨🚨url🚨🚨\(url)")
                print("🚨🚨params🚨🚨\(params)")

                switch response.result {
                case .success(let value):
                    do {
                        // Convert the response to JSON string
                        let jsonData = try JSONSerialization.data(withJSONObject: value, options: .prettyPrinted)
                        let jsonString = String(data: jsonData, encoding: .utf8)
                        
                        print("🚨🚨response JSON String🚨🚨: \n\(jsonString ?? "nil")")
                        completion(true, jsonString) // Pass the JSON string to the completion handler
                    } catch {
                        print("Error serializing JSON: \(error)")
                        completion(false, nil) // Handle serialization failure
                    }
                case .failure(let error):
                    print("Request failed with error: \(error)")
                    completion(false, nil) // Indicate failure
                @unknown default:
                    print("Unexpected case.")
                    completion(false, nil) // Handle unexpected cases
                }
            }
    }


    
    
//    private func tabbyCaptureRequest (paymentId : String  , ammount : Double ) {
//        
//        let url = "https://api.tabby.ai/api/v2/payments/\(paymentId)/captures"
//        let params : [String : Any] =  ["amount" :  (ammount).withFormattedAmount ]
//        let headers = [
//               "Authorization": "Bearer sk_caf5c27b-9c31-4abe-b382-35b5f19826db",
//               "Content-Type": "application/json"
//           ]
//        Alamofire.request(url, method: .post, parameters: params, encoding: JSONEncoding.default, headers: headers).responseJSON
//        { response in
//            print("🚨🚨url🚨🚨\( url)")
//            print("🚨🚨params🚨🚨\( params)")
//            print ( "----- result data after decoding ----- ")
//            if let responseData = response.data,
//               let data = try? JSONSerialization.jsonObject(with: responseData, options: .allowFragments) {
//                debugPrint(JSON(data))
//            }
//        
//            switch response.result {
//            case .success(let resultData):
//               
//              
//                self.checkRetriveRequest()
//               
//            case .failure(let error):
//                print(error)
//            @unknown default:
//                print("def")
//                
//            }
//        }
//    }
    
}
