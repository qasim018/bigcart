//
//  mycard+extention.swift
//  bigcart
//
//  Created by Reham Ayman on 27/02/2024.
//

import UIKit
import SwiftUI
import SafariServices



extension MyCart {
    
    
    //MARK: - HANDEL MAIN TABS
        
    func handleMainTabs ( tabby : UIView , tamara : UIView) {
        self.handelTabbyTab(tabbyView: tabby)
        self.handelTamaraTab(tamaraView: tamara)
        }
        
    //MARK: - HANDEL TABBY TAB
        
    private func handelTabbyTab ( tabbyView : UIView ) {
            let tap = UITapGestureRecognizer(target: self, action: #selector(self.tabbyTouchTapped(_:)))
               tabbyView.addGestureRecognizer(tap)
        }

        @objc private func tabbyTouchTapped(_ sender: UITapGestureRecognizer) {
            let  ammount  = self.totalCost.withFormattedAmount
           
            let swiftUIView =  SafariView(customUrl: "https://checkout.tabby.ai/promos/product-page/installments/en/?price=\(ammount)&currency=SAR&source=sdk")

            let hostingController = UIHostingController(rootView: swiftUIView)
            present(hostingController, animated: true, completion: nil)
        }
        
        
        
        
    //MARK: - HANDEL TAMARA VIEW  TAB
        
    private func handelTamaraTab (tamaraView : UIView ) {
             let tap = UITapGestureRecognizer(target: self, action: #selector(self.tamaraTouchTapped(_:)))
                 tamaraView.addGestureRecognizer(tap)
         }
        
        
        @objc private func tamaraTouchTapped(_ sender: UITapGestureRecognizer) {
            print("present tamara  webview ")
            let  ammount  = self.totalCost.withFormattedAmount
            let tamraUrl = "https://cdn.tamara.co/widget/tamara-introduction.html?lang=en&price=\(ammount)&currency=SAR&countryCode=SA&colorType=default&showBorder=true&paymentType=installment&publicKey=%20let%20safariVC%20=%20SFSafariViewController(url:%20URL(string:%20%22yourLink%22)%20%20%20%20%20let%20vc%20=%20PresentVC(safariVC:%20safariVC)%20%20%20%20%20present(vc,%20animated:%20true)&numberOfInstallments=4&disableInstallment=false&disablePaylater=true&widgetType=product-widget"

            
            if let url = URL(string: tamraUrl ) {
                let safariVC = SFSafariViewController(url: url )
                   let vc = PresentVC(safariVC: safariVC)
                   present(vc, animated: true)
            }

        }
        
     
}
