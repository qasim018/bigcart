//
//  orderReview+paymentExtentions.swift
//  bigcart
//
//  Created by Reham Ayman on 20/01/2024.
//

import UIKit
import PaymentSDK


extension OrderReview :  PaymentManagerDelegate  {
    
    
    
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
