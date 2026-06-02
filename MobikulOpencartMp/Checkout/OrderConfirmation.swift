//
//  OrderConfirmation.swift
//  OpenCartApplication
//
//  Created by Kunal Parsad on 04/09/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit
import FirebaseAnalytics

class OrderConfirmation: UIViewController {
   
    @IBOutlet weak var messageLabel: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    
    var successMessage:String!
    var status: Bool = true
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tabBarController?.tabBar.isHidden = true
        navigationItem.setHidesBackButton(true, animated:true)
        navigationController?.isNavigationBarHidden = false
        navigationItem.title = NetworkManager.sharedInstance.language(key: "orderplaced")
        
        messageLabel.text = successMessage
        
        continueButton.initializeBtn(with: "continue".localized)
        
        Analytics.logEvent(AnalyticsEventEcommercePurchase, parameters: nil)
        Analytics.logEvent("ECOMMERCE_PURCHASE", parameters: nil)
    }
    
    @IBAction func continueClick(_ sender: Any) {
        GlobalVariables.proceedToCheckOut = status
        self.dismiss(animated: true) {
            NotificationCenter.default.post(
                name: Notification.Name(rawValue: "paymentCompleteUpdateStatus"),
                object: nil
            )
        }
    }
}
