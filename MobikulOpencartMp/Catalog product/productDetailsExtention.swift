//
//  productCategoryExtention.swift
//  bigcart
//
//  Created by Reham Ayman on 26/02/2024.
//

import UIKit
import SafariServices
import SwiftUI




extension CatalogProduct  : SFSafariViewControllerDelegate {
    
//MARK: - HANDEL MAIN TABS
    
    func handleMainTabs () {
        self.handelTabbyTab()
        self.handelTamaraTab()
    }
    

    
//MARK: - HANDEL TABBY TAB
    
   private func handelTabbyTab () {
        let tap = UITapGestureRecognizer(target: self, action: #selector(self.tabbyTouchTapped(_:)))
            self.tabbySecView.addGestureRecognizer(tap)
    }

    @objc private func tabbyTouchTapped(_ sender: UITapGestureRecognizer) {
        let  ammount  = self.getTheTotalPrice()
        let lang : String =  UserDefaults.standard.string(forKey: "language") == "ar" ? "ar" : "en"
        let swiftUIView =  SafariView(customUrl: "https://checkout.tabby.ai/promos/product-page/installments/\(lang)/?price=\(ammount)&currency=SAR&source=sdk")

        let hostingController = UIHostingController(rootView: swiftUIView)
        present(hostingController, animated: true, completion: nil)
    }
    
    
    
    
//MARK: - HANDEL TAMARA VIEW  TAB
    
    private func handelTamaraTab () {
         let tap = UITapGestureRecognizer(target: self, action: #selector(self.tamaraTouchTapped(_:)))
             self.tamaraSecView.addGestureRecognizer(tap)
     }
    
    
    @objc private func tamaraTouchTapped(_ sender: UITapGestureRecognizer) {
        print("present tamara  webview ")
        let  ammount  = self.getTheTotalPrice()
        let lang : String =  UserDefaults.standard.string(forKey: "language") == "ar" ? "ar" : "en"
        let tamraUrl = "https://cdn.tamara.co/widget/tamara-introduction.html?lang=\(lang)&price=\(ammount)&currency=SAR&countryCode=SA&colorType=default&showBorder=true&paymentType=installment&publicKey=%20let%20safariVC%20=%20SFSafariViewController(url:%20URL(string:%20%22yourLink%22)%20%20%20%20%20let%20vc%20=%20PresentVC(safariVC:%20safariVC)%20%20%20%20%20present(vc,%20animated:%20true)&numberOfInstallments=4&disableInstallment=false&disablePaylater=true&widgetType=product-widget"

        
        if let url = URL(string: tamraUrl ) {
            let safariVC = SFSafariViewController(url: url )
               let vc = PresentVC(safariVC: safariVC)
               present(vc, animated: true)
        }

    }
    
    
    
//MARK: - GET THE TOTAL PRICE
    
    
   private func getTheTotalPrice () -> String {
        if self.catalogProductViewModel.getSpecialprice != 0 && self.catalogProductViewModel.getSpecialprice  > 0 { // mean i have discount
            let ammount : Double =   Double(self.catalogProductViewModel.getSpecialprice)
            return String (  ammount )
        } else { // means that no discount
            let ammount : Double  =   ( self.catalogProductViewModel.getPrice.replacingOccurrences(of: ",", with: "").onlyNumbers().first as? Double ?? 0.0 )
            
            return String ( ammount  )
        }

    }
    
//MARK: - HANDEL CHANGE ITEM COLOR
    
    func colorAction (itemId : String ) {
        print("======= cell action item id  =====")
        print(itemId)
        self.optionDictionary.removeAll()
        self.whichApiToProcess = "changeColor"
        self.productId = itemId
        for view in self.optionView.subviews {
            view.removeFromSuperview()
        }
        self.callingHttppApi()
       
        
    }
    
    
    
    
    
//MARK: - HANDEL OFFERS FROM ANOTHER SELLERS

    
    
    
    
}



struct SafariView: UIViewControllerRepresentable {
    
    
   
    let customUrl: URL?
    
    init( customUrl: String ) {

        self.customUrl = URL(string: customUrl )
    }
    
    func makeUIViewController(context: UIViewControllerRepresentableContext<SafariView>) -> SFSafariViewController {
        let vc = SFSafariViewController(url: customUrl!)
        return vc
    }
    
    func updateUIViewController(_ uiViewController: SFSafariViewController, context:  UIViewControllerRepresentableContext<SafariView>) {}
}






