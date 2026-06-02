//
//  paymentErrorVC.swift
//  bigcart
//
//  Created by Mac on 27/12/2023.
//

import UIKit
import Lottie

class paymentErrorVC: UIViewController {

    @IBOutlet weak var paymentErrorLabel: UILabel!
    @IBOutlet weak var paymentErrorView: UIView!
    @IBOutlet weak var lottieView: LottieAnimationView!
    @IBOutlet weak var cancelOutlet: UIButton!
    
    
    
    var errorLabel : String = ""
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.paymentErrorLabel.text = self.errorLabel
        self.paymentErrorView.layer.addBasicShadow(cornerRadius: 20)
        self.cancelOutlet.layer.addBasicShadow(cornerRadius: 20)
        lottieView.loopMode = .loop
        lottieView.contentMode = .scaleAspectFit
        lottieView.play()
    }
    


    @IBAction func cancelAction(_ sender: UIButton) {
        self.dismiss(animated: true)
    }
    
}
