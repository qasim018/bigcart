//
//  paymentSuccessVC.swift
//  bigcart
//
//  Created by Mac on 27/12/2023.
//

import UIKit
import Lottie

class paymentSuccessVC: UIViewController {
    
    
    
    @IBOutlet weak var successLabel: UILabel!
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var gotoHomeOutlet: UIButton!
    @IBOutlet weak var animatedView: LottieAnimationView!
    
    @IBOutlet weak var orderDetailsOutlet: UIButton!
    
    
    
    var action: (() -> Void)?
    var showOrderDetails : (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.mainView.layer.addBasicShadow(cornerRadius: 20)
        self.gotoHomeOutlet.layer.addBasicShadow(cornerRadius: 15)
        self.orderDetailsOutlet.layer.addBasicShadow(cornerRadius: 15)
        animatedView.loopMode = .loop
        
        animatedView.play()
        
        // Do any additional setup after loading the view.
    }
    

    
    
    @IBAction func gotoHomeAction(_ sender: UIButton) {
        self.action?()
    
    }
    
    
    @IBAction func orderDetails(_ sender: UIButton) {
        self.showOrderDetails?()
    }
    
    
}
