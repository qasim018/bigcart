//
//  addedExtraPointVC.swift
//  bigcart
//
//  Created by Reham Ayman on 24/10/2023.
//

import UIKit
import MaterialComponents

class addedExtraPointVC: UIViewController {
    
    
    @IBOutlet weak var maintextFiels: MDCOutlinedTextField!
    
    @IBOutlet weak var codeLabel: UILabel!
    @IBOutlet weak var mainView: UIView!
    
    var action: (() -> Void)?
    
    var textFieldTitle = "Code"
    var labelTitle = ""
    override func viewDidLoad() {
        super.viewDidLoad()

        mainView.layer.addBasicShadow(cornerRadius: 20)
        self.maintextFiels.label.text = textFieldTitle
        self.codeLabel.text = labelTitle 
    }
 
    @IBAction func done(_ sender: Any) {
        self.action?()
    }
    @IBAction func cancel(_ sender: Any) {
        self.dismiss(animated: true )
    }
}
