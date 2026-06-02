//
//  TabbyCheckout.swift
//  Tabby
//
//  Created by ilya.kuznetsov on 26.08.2021.
//

import SwiftUI
import UIKit
import Foundation

public final class TabbySDK {
    public typealias SessionCompletion = Result<( status:PaymentStatus,sessionId: String, paymentId: String, tabbyProductTypes: [TabbyProductType] , rejectionReson : String? ), CheckoutError>
    
    public static var shared = TabbySDK()
    
    fileprivate var apiKey: String = ""
    fileprivate var env: Env = .prod
    fileprivate var session: CheckoutSession?
    
    public func setup(withApiKey apiKey: String, forEnv env: Env = .prod) {
        self.apiKey = apiKey
        self.env = env
    }
    
    public func configure(forPayment payload: TabbyCheckoutPayload, completion: @escaping (SessionCompletion) -> ()) {
        Api.shared.createSession(payload: payload, apiKey: TabbySDK.shared.apiKey, env: self.env, completed: { result in
            DispatchQueue.main.async {
           
              
                switch result {
                case .success(let s):
                    
                    print("👀👀👀👀👀👀")
                    print(s)
                    self.session = s
                    var tabbyProductTypes: [TabbyProductType] = []
                    
                    for key in TabbyProductType.allCases {
                        if s.configuration.availableProducts[key.rawValue] != nil {
                            tabbyProductTypes.append(key)
                        }
                    }
                 
                    
                    
                    
                    
                    
                    
                    
                    let res: (status:PaymentStatus , sessionId: String, paymentId: String , tabbyProductTypes: [TabbyProductType] , rejectionReson: String? ) = (
                        status: s.status,
                        sessionId: s.id,
                        paymentId: s.payment.id,
                        tabbyProductTypes: tabbyProductTypes ,
                        rejectionReson : s.rejection_reason_code
                    )
                    
                    completion(.success(res))
                    
                case .failure(let error):
                    print("👀👀👀 tabby error 👀👀👀")
                     print(error)
                     print(payload)
                    print(result)
                    completion(.failure(error))
                }
            }
        })
    }
}

@available(iOS 14.0, *)
public struct TabbyCheckout: View {
    @StateObject var checkout = TabbyCheckoutViewModel()
    
    public var productType: TabbyProductType
    public var onResult: (TabbyResult) -> ()
    
    public init(productType: TabbyProductType, onResult: @escaping (TabbyResult) -> ()) {
        self.productType = productType
        self.onResult = onResult
    }
    
    func checkForProducts () {
        if let s = checkout.session {
            for type in s.configuration.availableProducts.keys {
                switch type {
                case "installments":
                    guard let products = s.configuration.availableProducts["installments"] else {
                        checkout.installmentsURL = ""
                        break
                    }
                    guard let product = products.first else {
                        checkout.installmentsURL = ""
                        break
                    }
                    guard let webUrl = product.webUrl as String? else {
                        checkout.installmentsURL = ""
                        break
                    }
                    checkout.installmentsURL = webUrl
                    
                case "credit_card_installments":
                    guard let products = s.configuration.availableProducts["credit_card_installments"] else {
                        checkout.creditCardInstallmentsURL = ""
                        break
                        
                    }
                    guard let product = products.first else {
                        checkout.creditCardInstallmentsURL = ""
                        break
                    }
                    guard let webUrl = product.webUrl as String? else {
                        checkout.creditCardInstallmentsURL = ""
                        break
                    }
                    checkout.creditCardInstallmentsURL = webUrl
                    
                default:
                    break
                }
            }
        }
    }
    
    public var body: some View {
        HStack {
            if (productType == .installments) {
                CheckoutWebView(
                    productType: .installments,
                    url: self.checkout.installmentsURL,
                    vc: self.checkout
                )
            }  else if (productType == .credit_card_installments) {
                CheckoutWebView(
                    productType: .credit_card_installments,
                    url: self.checkout.creditCardInstallmentsURL,
                    vc: self.checkout
                )
            }
            else {
                ActivityIndicator(style: .medium)
            }
        }
        .valueChanged(value: checkout.result, onChange: { val in
            guard let v = val else {
                return
            }
            onResult(v)
        })
        .onAppear() {
            if let s = TabbySDK.shared.session {
                checkout.session = s
                self.checkForProducts()
            }
        }
    }
}



func extractPaymentObject(from jsonResponse: String) -> String? {
    do {
        // Convert the JSON response string to Data
        guard let jsonData = jsonResponse.data(using: .utf8) else {
            print("Invalid JSON string.")
            return nil
        }
        
        // Parse JSON data into a dictionary
        if let jsonDictionary = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: Any],
           let paymentObject = jsonDictionary["payment"] {
            
            // Convert the payment object back to JSON data
            let paymentData = try JSONSerialization.data(withJSONObject: paymentObject, options: .prettyPrinted)
            
            // Convert JSON data to a JSON string
            return String(data: paymentData, encoding: .utf8)
        } else {
            print("Payment object not found.")
            return nil
        }
    } catch {
        print("Error parsing JSON: \(error)")
        return nil
    }
}



//func extractOrderSummary(from json: [String: Any]) -> OrderSummary? {
func extractOrderSummary(from json: [String: Any]) -> OrderSummaryDetailOnly? {
//    guard
//        let customerData = json["customer"] as? [String: Any],
//        let customerEmail = customerData["email"] as? String,
//        let customerPhone = customerData["phone"] as? String,
//        let id = customerData["id"] as? String,
//        let paymentData = json["payment"] as? [String: Any],
//        let orderData = paymentData["order"] as? [String: Any],  // Cast `order` to `[String: Any]`
//        let productItems = orderData["items"] as? [[String: Any]],  // Access `items` after casting
//        let totalAmount = paymentData["amount"] as? String,
        let configurationData = json["configuration"] as? [String: Any]
    let availableProducts = configurationData?["available_products"] as? [String: Any]
    let installmentDataArray = availableProducts?["installments"] as? [[String: Any]]
//        let nextPaymentDate = installmentDataArray.first?["next_payment_date"] as? String  // Get first installment’s date
//    else {
//        return nil
//    }

    // Map to ProductItem structs
//    let products = productItems.compactMap { item -> ProductItem? in
//        guard
//            let title = item["title"] as? String,
//            let quantity = item["quantity"] as? Int,
//            let unitPrice = Double(item["unit_price"] as? String ?? "0"),
//            let category = item["category"] as? String
//        else {
//            return nil
//        }
//        return ProductItem(title: title, quantity: quantity, unitPrice: unitPrice, category: category)
//    }
    let id = json["id"] as? String
    // Get installment plan details from the first installment dictionary in the array
    let firstInstallment = installmentDataArray?.first
    let count = firstInstallment?["installments_count"] as? Int ?? 3
//    let installmentPlan = InstallmentPlan(
//        downpayment: Double(firstInstallment?["downpayment_total"] as? String ?? "0") ?? 0,
//        installmentAmount: Double(firstInstallment?["pay_per_installment"] as? String ?? "0") ?? 0,
//        dueDate: nextPaymentDate,
//        installmentCount: firstInstallment?["installments_count"] as? Int ?? 0
//    )
    
    
    return OrderSummaryDetailOnly(orderid: id ?? "0", installmentCount: "\(count)")

//    return OrderSummary(
//        id: id,
//        customer: Customer(email: customerEmail, phone: customerPhone, name: customerData["name"] as? String),
//        productItems: products,
//        installmentPlan: installmentPlan,
//        totalAmount: Double(totalAmount) ?? 0,
//        nextPaymentDate: nextPaymentDate
//    )
}





struct Customer {
    let email: String
    let phone: String
    let name: String?
}

struct ProductItem {
    let title: String
    let quantity: Int
    let unitPrice: Double
    let category: String
}

struct InstallmentPlan {
    let downpayment: Double
    let installmentAmount: Double
    let dueDate: String
    let installmentCount: Int
}

struct OrderSummary {
    let id : String
    let customer: Customer
    let productItems: [ProductItem]
    let installmentPlan: InstallmentPlan
    let totalAmount: Double
    let nextPaymentDate: String
}

struct OrderSummaryDetailOnly {
    let orderid : String
    let installmentCount: String
}
