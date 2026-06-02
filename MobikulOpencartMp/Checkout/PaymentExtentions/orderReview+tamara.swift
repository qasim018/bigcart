//
//  orderReview+tamara.swift
//  bigcart
//
//  Created by Reham Ayman on 20/01/2024.
//

import UIKit
import TamaraSDK

var orderidTammara = "0"


extension OrderReview : TamaraCheckoutDelegate {
    
    //MARK: - TAMARA INTEGRATION
    
    
    func tamaraIntegration ( clientFirstName : String ,
                             clientsecName : String ,
                             phone : String ,
                             allItemsString  : [ String] ,
                             email : String ,
                             addressLine : String ,
                             shippingAmmount : String ,
                             city : String ,
                             regon : String ,
                             cartId : String ,
                             shippingAddress : String
                             
    ) {
        //step 1
        
        
        let tamara = TamaraSDKPayment()
        // -- sand box details
        
        
        
        
        
        
        //
        //        // -- live test
        tamara.initialize(token: "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJhY2NvdW50SWQiOiJiZGU5NTkzMC00YzNiLTRjMDUtYWE4MC02OTdlYzUxNDM0MGUiLCJ0eXBlIjoibWVyY2hhbnQiLCJzYWx0IjoiOTkxYjQzOTJjM2Q3Y2NlNzljOTk3ZGE2MDY5MTIzNDQiLCJpYXQiOjE2Nzc2NDQxNzcsImlzcyI6IlRhbWFyYSBQUCJ9.Ssn55EUhYxriIzACIsfHoVJuVYlFLSxvv50NBjZr9XuPv8ki0yueaLNpYvJBabZ91tTGSBM-1GSTkF8mF2P6i3OyRx0tQuw2ZrztRmPMtxlgev21ZyNVbbuCFJ7yIoO1lMeQzjUijmuaYf7c2H4YRLbKdBpqls46SlDP-PrQfOoIP1ynvGqzSLnKzx30d3LPnGu86qNTrpVsE3HYOqzz6yMMWDoRQkxAH25NyzlTYGXWsGyhBn0vnpjfeAmXTcN4oUzvlvm3BgJ51_Ftd5QdCA4IC0dZxn_uLHL7tqA4ftKt32Yvzy6bxng0H9O8nv-vdMveLdydriU20V2Ok66Rew",
                          apiUrl: "https://api.tamara.co",
                          pushUrl: "https://tamara.co/pushnotification",
                          publishKey: "0a763881-f33d-4979-8a1d-bcef407c2b29",
                          notificationToken: "80690f84-47c7-4681-ba99-c1d9ab484952",
                          isSandbox:  false)
        
        tamara.createOrder(orderReferenceId: cartId , description:  allItemsString.joined(separator: " + ") )
        tamara.setInstalments(instalments: 4)
        // tamara.setLocale(locale: "en-US")
        tamara.setPaymentType(paymentType: "PAY_BY_INSTALMENTS")
        tamara.setCustomerInfo(firstName: clientFirstName , lastName: clientsecName  , phoneNumber: phone , email: email )
        tamara.setExpiresInMinutes(expiresInMinutes: 30)
        
        
        // items  ----
        // total cost = itemscost + رسوم بوابة الدفع + shippment fee
        for i in self.orderReviewViewModel.getTotalProducts {
            tamara.addItem(name: i.productName , referenceId: i.productId ?? cartId , sku: "SA-12436", type: "Digital", unitPrice:  i.priceNum   , tax: Double(   i.tax ) ?? 0  , discount: 0 , quantity: Int ( i.quantity ) ?? 1)
        }
        
        for i in self.orderReviewViewModel.getallAmount {
            if i.code == "xpaytotal" {   //"رسوم بوابة الدفع" || i.title == "Payment Fees" {
                tamara.addItem(name: "رسوم بوابة الدفع" , referenceId: cartId , sku: "SA-12436", type: "Digital", unitPrice: Double( i.value ) ?? 0  , tax:  0 , discount: 0 , quantity:  1 )
            }
            if i.code == "shipping" {
                tamara.setShippingAmount(amount: Double( i.value ) ?? 0 )
            }
        }
        // END PASS ITEMS  ----
        
        
        tamara.setShippingAddress(firstName: clientFirstName , lastName: clientsecName , phoneNumber: phone , addressLine1: shippingAddress , addressLine2: "", country: "SA", region: regon , city: city )
        
        
        // billing address
        tamara.setBillingAddress(firstName: clientFirstName , lastName: clientsecName , phoneNumber: phone , addressLine1: addressLine , addressLine2: "", country: "SA", region: regon , city: city )
        
        
        tamara.startPayment() { result in
            do {
                
                switch result {
                case .success(let response):
                    let jsonEncoder = JSONEncoder()
                    let decoder = JSONDecoder()
                    let checkout = try decoder.decode(TamaraCheckoutResponse.self, from: jsonEncoder.encode(response))
                    let strUrl = checkout.checkoutUrl
                    orderidTammara = checkout.orderId ?? "0"
                    let merchantUrl = TamaraMerchantURL(
                        success: "tamara://checkout/success",
                        failure: "tamara://checkout/failure",
                        cancel: "tamara://checkout/cancel",
                        notification: "https://example.com/checkout/notification"
                    )
                    
                    
                    if strUrl != "" {
                        print(strUrl)
                        var tamaraSDK: TamaraSDKCheckout!
                        tamaraSDK = TamaraSDKCheckout(url: strUrl , merchantURL: merchantUrl)
                        tamaraSDK.delegate = self
                        
                        self.present(tamaraSDK, animated: true, completion: nil)
                                                
                        //self.tamaraSDK = TamaraSDKCheckout(url: item.checkoutUrl, merchantURL: merchantUrl, webView: nil)
                        //self.tamaraSDK.delegate = self
                        //self.present(self.tamaraSDK, animated: true, completion: nil)
                        
                    }
                case .failure(let error):
                    print(error)
                    self.callingHttppApi(state: 0, message: error.localizedDescription, amount: "0") { orderid in
                        
                    }
                    self.presentErrorScreen(error: "" )
                    break
                }
            } catch {
                print(error)
            }
        }
        
        
    }
    
    
    
    //MARK: - AFTER TAMARA PAYMENT DONE
    
    
    func onSuccessfull() {
        self.dismiss(animated: true )
        self.presentSuccessScreen(message: "", amount: "\(orderReviewViewModel.total) SAR")
    }
    
    
    func onFailured() {
        print("error  onFailured()  ")
        self.callingHttppApi(state: 0, message: "", amount: "0 SAR") { orderid in
            
        }
        
        self.presentErrorScreen(error: "")
    }
    
    func onCancel() {
        print("cancelled ")
        self.dismiss(animated: true )
    }
    
    func onNotification() {
        
    }
    
    
}
    
    
    
    

struct TamaraCheckoutResponse: Codable {
    var orderId: String?
    var checkoutUrl: String
    
    enum CodingKeys: String, CodingKey {
        case orderId = "order_id"
        case checkoutUrl = "checkout_url"
    }
}


//  tamara.initialize(token: "eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJhY2NvdW50SWQiOiJmY2ZiYzk3ZC0wYmIwLTRkYTItYmY3ZS02MjhlOTRkMzM0M2EiLCJ0eXBlIjoibWVyY2hhbnQiLCJzYWx0IjoiNzQxMmZkZjI1NGZiMWJhNmY5N2FmMmY1N2YxYzA1MDYiLCJpYXQiOjE2Nzc4MzIzNzQsImlzcyI6IlRhbWFyYSJ9.WVn2sf3LrW_YI3c2pNrbcOa--tRDAVm9p2GOBRdn7d671QIuqPvDgI9Gz7MNzBirUDnVLATCrL9uvMxDY_1OzXe3Sn1Gawckw-NE2EfL_Kjnl8GcNqwMcMvcin9XGxGRhbDDusgFCFzxaiEYae3DpA-pO0TpyQbEXl49ZLT4a9sEW75Taxc2ofZ-DJ_ciblImk1aJ6p9YhQowvzAVHz6yG-ZRfosxc96t8BK15bVTvTLnT9hzEnCqifqKO7vSu1e2mKEG8lC46pZHSr-ZpvfjSytrMX2QAZuXqxtlvbg3aRZeGiJ-SKVcbRdlId1wSRTZ5lntrw3pyrLS1dpxcfSOA", apiUrl: "https://api-sandbox.tamara.co", pushUrl: "https://tamara.co/pushnotification", publishKey: "d36c6279-90c2-4239-b4e2-2c91bfda0fe4", notificationToken: "aeae44a2-5f57-475e-a384-0e9b8a802326", isSandbox: true)
        
       
//
//
        
        
//         ---- server ---- eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJhY2NvdW50SWQiOiJiZGU5NTkzMC00YzNiLTRjMDUtYWE4MC02OTdlYzUxNDM0MGUiLCJ0eXBlIjoibWVyY2hhbnQiLCJzYWx0IjoiOTkxYjQzOTJjM2Q3Y2NlNzljOTk3ZGE2MDY5MTIzNDQiLCJpYXQiOjE2NTAxOTM2MDAsImlzcyI6IlRhbWFyYSJ9.f74k1LX61ZkiM9j6KTXhCz14X4bAbYrp8HDr3fY2aluxrkNIwrCTJ02yNlBSuddCOtqQAkypVKaTcx4100XKp91CtQsKun03LGaws9B8sB2CKdxL267wGgqlVsXJcC1yh7jJotVGECQ0WgNw0_Fes8flegdeanWfdexRz_OfKJuRAr0OI_Iy4GIARfaseBbCQMFHN4Xc9xxhQi9uSWUy8leBkHzQHG94vReFj09wmh443H-Kh8-EsuwNERHc0w8f_6VnQoawY6aI6vbcFtbi-_ZBmQuV0jbGI3HMNxeAsOlhi2RvmHcr3QGQm7g_SdzE2bQ_4EsHqyPEedF0hU9abw
     
        
        // ----- tamara email ------
        
//eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJhY2NvdW50SWQiOiJiZGU5NTkzMC00YzNiLTRjMDUtYWE4MC02OTdlYzUxNDM0MGUiLCJ0eXBlIjoibWVyY2hhbnQiLCJzYWx0IjoiOTkxYjQzOTJjM2Q3Y2NlNzljOTk3ZGE2MDY5MTIzNDQiLCJpYXQiOjE2Nzc2NDQxNzcsImlzcyI6IlRhbWFyYSBQUCJ9.Ssn55EUhYxriIzACIsfHoVJuVYlFLSxvv50NBjZr9XuPv8ki0yueaLNpYvJBabZ91tTGSBM-1GSTkF8mF2P6i3OyRx0tQuw2ZrztRmPMtxlgev21ZyNVbbuCFJ7yIoO1lMeQzjUijmuaYf7c2H4YRLbKdBpqls46SlDP-PrQfOoIP1ynvGqzSLnKzx30d3LPnGu86qNTrpVsE3HYOqzz6yMMWDoRQkxAH25NyzlTYGXWsGyhBn0vnpjfeAmXTcN4oUzvlvm3BgJ51_Ftd5QdCA4IC0dZxn_uLHL7tqA4ftKt32Yvzy6bxng0H9O8nv-vdMveLdydriU20V2Ok66Rew
        
//Merchant Key
//eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJhY2NvdW50SWQiOiJiZGU5NTkzMC00YzNiLTRjMDUtYWE4MC02OTdlYzUxNDM0MGUiLCJ0eXBlIjoibWVyY2hhbnQiLCJzYWx0IjoiOTkxYjQzOTJjM2Q3Y2NlNzljOTk3ZGE2MDY5MTIzNDQiLCJpYXQiOjE2Nzc2NDQxNzcsImlzcyI6IlRhbWFyYSBQUCJ9.Ssn55EUhYxriIzACIsfHoVJuVYlFLSxvv50NBjZr9XuPv8ki0yueaLNpYvJBabZ91tTGSBM-1GSTkF8mF2P6i3OyRx0tQuw2ZrztRmPMtxlgev21ZyNVbbuCFJ7yIoO1lMeQzjUijmuaYf7c2H4YRLbKdBpqls46SlDP-PrQfOoIP1ynvGqzSLnKzx30d3LPnGu86qNTrpVsE3HYOqzz6yMMWDoRQkxAH25NyzlTYGXWsGyhBn0vnpjfeAmXTcN4oUzvlvm3BgJ51_Ftd5QdCA4IC0dZxn_uLHL7tqA4ftKt32Yvzy6bxng0H9O8nv-vdMveLdydriU20V2Ok66Rew
//
//Notification Token
//80690f84-47c7-4681-ba99-c1d9ab484952
//
//Public Key
//0a763881-f33d-4979-8a1d-bcef407c2b29
