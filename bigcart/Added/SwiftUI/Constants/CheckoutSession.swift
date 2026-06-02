//
//  CheckoutSession.swift
//  Tabby
//
//  Created by ilya.kuznetsov on 26.08.2021.
//

import Foundation

struct CheckoutSession: Codable {
    var id: String
    var configuration: Configuration
    var payment: CheckoutPayment
    var status :PaymentStatus
    var rejection_reason_code :String?  // "not_available //  order_amount_too_high // order_amount_too_low
}

struct CheckoutPayment: Codable {
    var id: String
}

struct Configuration: Codable {
    var availableProducts: [String: [Product]]
    
    enum CodingKeys: String, CodingKey {
        case availableProducts = "available_products"
    }
}


struct Product: Codable {
    var webUrl: String
    
    enum CodingKeys: String, CodingKey {
        case webUrl = "web_url"
    }
}



public enum TabbyResult: String {
    case close = "close"
    case authorized = "authorized"
    case rejected = "rejected"
    case expired = "expired"
}




public enum TabbyProductType: String, Codable, CaseIterable {
    case installments = "installments"
    case credit_card_installments = "credit_card_installments"
}

public struct TabbyCheckoutPayload: Codable {
    public let merchant_code: String
    public let lang: String  // Lang
    public let payment: Payment
    
    public init(merchant_code: String, lang: String , payment: Payment) {
        self.merchant_code = merchant_code
        self.lang = lang
        self.payment = payment
    }
}

struct PaymentResult: Decodable {
    var status: PaymentStatus
    
    enum CodingKeys: String, CodingKey {
        case status = "status"
    }
}

public enum PaymentStatus: String, Codable, CaseIterable {
    case authorized = "authorized"
    case rejected = "rejected"
    case closed = "closed"
    case created = "created"
}
