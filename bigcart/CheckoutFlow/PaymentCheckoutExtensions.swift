//
//  PaymentCheckoutExtensions.swift
//  bigcart
//
//  Created by Muhammad Qasim on 27/12/2024.
//

import Foundation
import TamaraSDK
import PaymentSDK
import SwiftUI
import Alamofire

extension CheckoutMainVC : TamaraCheckoutDelegate {
    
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



extension CheckoutMainVC {
    
    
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
    
}

extension CheckoutMainVC :  PaymentManagerDelegate  {
    
    
    
    //MARK: - AFTER PAYMENT DONE METHODS
    //MARK: -  ERROR MESSAGE
    
    func presentErrorScreen ( error : String) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "paymentErrorVC") as! paymentErrorVC
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.errorLabel =  error == "" ? "Unsuccessful payment transaction.".localized : error
        self.present(vc, animated: true)
        
    }
    
    //MARK: -  SUCCESS MESSAGE
    
    func presentSuccessScreen (message : String, amount: String) {
        //
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "paymentSuccessVC") as! paymentSuccessVC
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        
        self.callingHttppApi(state: 1, message: message, amount: amount ) { orderId in
            
            NotificationCenter.default.post(name: NSNotification.Name( "emptyMyCart"), object: nil)
            
            vc.action = {
                //  GlobalVariables.proceedToCheckOut = true
                
                self.dismiss(animated: true)
                self.dismiss(animated: false)
                //  self.gotoHome()
            }
            
            vc.showOrderDetails = {
                self.dismiss(animated: false )
                self.dismiss(animated: false )
                let storyboard = UIStoryboard(name: "Main", bundle: nil)
                let vc = storyboard.instantiateViewController(withIdentifier: "OrderInfovc") as! OrderInfo
                vc.orderId = orderId //  self.orderReviewViewModel.orderId
                vc.comeFromCompleteOrder = true
                vc.modalPresentationStyle = .overFullScreen
                print("order id come From back end response is :\(orderId) ")
                print("order id from prev. model is : \(self.orderReviewViewModel.orderId)")
                self.present(vc, animated: true )
               
                
            }
            self.present(vc , animated: true)
        }
    }
    
    
    //MARK: -  GO TO HOME METHOD
    
    private func gotoHome () {
        let  window : UIWindow = ((UIApplication.shared.delegate?.window)!)!
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let viewController = storyboard.instantiateViewController(withIdentifier: "rootnav")
        window.rootViewController = viewController
    }
    
    
    
    
    
    //MARK: - PAYTABS INTEGRATION METHODS
    
    func payTabsIntegration (totalCost : Double , orderId : String , clientEmail : String , name : String , phone : String  , postalCode : String , city : String , zone : String , addressLine  : String , items : [String]  ) {
        
        
        //SZJNNMWW9J-J2TW9NTTTG-HH9B2BTLRL // ويب
        //SNJNNMWWZJ-J2TW9NTTKN-RHLGNGDKTZ // موبايل
        // billing details
        let billingDetails = PaymentSDKBillingDetails(name: name ,
                                                      email:  clientEmail ,
                                                      phone: phone ,
                                                      addressLine: addressLine ,
                                                      city:  city ,
                                                      state: zone ,
                                                      countryCode: "SA", // ISO alpha 2
                                                      zip: postalCode )
        
        // configuration
        
        let configuration = PaymentSDKConfiguration(profileID:  "85721" ,
                                                    serverKey:  "SNJNNMWWZJ-J2TW9NTTKN-RHLGNGDKTZ" ,
                                                    clientKey: "C7KMM2-H7M66M-7VPQ77-NPK7VG",
                                                    currency: "SAR",
                                                    amount: totalCost ,
                                                    merchantCountryCode: "SA"
                                                    
        )
            .cartDescription( items.joined(separator: " + "))
            .cartID(orderId)
            .screenTitle("Pay To Bigcart")
            .billingDetails(billingDetails)
           
           // .transactionType(.authorize)
        
        
        let theme = PaymentSDKTheme.default
        theme.logoImage = UIImage(named: "bigcart-logo-(1)_203 1") //Change merchant logo.
        theme.secondaryColor = UIColor(named: "MainColor")
        theme.buttonColor = UIColor(named:  "MainColor" )
        configuration.theme = theme
        
        configuration.expiryTime = 120
        //configuration.isDigitalProduct = true
        
        
        if self.paymentCode == "paytabs_stcpay" {  // stc pay
            print("....... heey i choose stc pay ............")
            configuration.alternativePaymentMethods = [.stcPay]
            PaymentManager.startAlternativePaymentMethod(on: self,
                                                         configuration: configuration,
                                                         delegate: self)
        } else if self.paymentCode  == "paytabs_applepay" { // APPLE PAY
            print("....... heey i choose apple pay ............")
            let APPLEconfiguration = PaymentSDKConfiguration(profileID:  "85721" ,
                                                             serverKey:  "SNJNNMWWZJ-J2TW9NTTKN-RHLGNGDKTZ" ,
                                                             clientKey: "C7KMM2-H7M66M-7VPQ77-NPK7VG",
                                                             currency: "SAR",
                                                             amount: totalCost ,
                                                             merchantCountryCode: "SA")
            
            
                .cartDescription(items.joined(separator: " + "))
                .cartID(orderId)
                .screenTitle("Pay with Card")
                .merchantName("BigCart")
                .merchantAppleBundleID("merchant.merchentBigCart")
                .simplifyApplePayValidation(true)
                .billingDetails(billingDetails)
            APPLEconfiguration.simplifyApplePayValidation = true
            PaymentManager.startApplePayPayment(on: self,
                                                configuration: APPLEconfiguration,
                                                delegate: self)
            
        } else if paymentCode == "paytabs_creditcard" || paymentCode == "paytabs_mada"   { // creatid
            PaymentManager.startPaymentWithSavedCards(on: self,
                                                      configuration: configuration,
                                                      support3DS: true,
                                                      delegate: self)
            
        }
    }
    
    
    //MARK: - AFTER PAYTABS DONE
    
    func paymentManager(didFinishTransaction transactionDetails: PaymentSDKTransactionDetails?, error: Error?) {
        print("=============== payment back with ============")
        if let transactionDetails = transactionDetails {
            print("=============== payment details  ============")
            print("Response Code: " + (transactionDetails.paymentResult?.responseCode ?? ""))
            print("Result: " + (transactionDetails.paymentResult?.responseMessage ?? ""))
            print("Token: " + (transactionDetails.token ?? ""))
            print("Transaction Reference: " + (transactionDetails.transactionReference ?? ""))
            print("Transaction Time: " + (transactionDetails.paymentResult?.transactionTime ?? "" ))
            print("😈😈😈😈😈 baytabs message response ")
            print(transactionDetails.paymentResult?.responseMessage ?? "")
            
            if transactionDetails.isSuccess() {
               // callingHttppApi()
                print("=============== success ============")
                self.presentSuccessScreen(message: transactionDetails.paymentResult?.responseMessage ?? "", amount: transactionDetails.tranTotal ?? "0 SAR")
               
            } else {
                print("=============== pay tabs faileur faileur1  ============")
                self.presentErrorScreen(error: "")
                self.callingHttppApi(state: 0 , message: transactionDetails.paymentResult?.responseMessage ?? "", amount: transactionDetails.tranTotal ?? "0 SAR" ) { orderID in
                    
                }
            }
        } else if let error = error {
            
            print(error)
            print("=============== faileur2 ============")
            self.callingHttppApi(state: 0 , message: transactionDetails?.paymentResult?.responseMessage ?? error.localizedDescription, amount: "0 SAR" ){ orderid in
                
            }
            self.presentErrorScreen(error: "")
            // here call server with error
            
        }
    }
    
}
