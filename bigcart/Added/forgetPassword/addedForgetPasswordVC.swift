//
//  addedForgetPasswordVC.swift
//  bigcart
//
//  Created by Reham Ayman on 30/09/2023.
//

import UIKit
import MaterialComponents

class addedForgetPasswordVC: UIViewController {
    @IBOutlet weak var email: MDCOutlinedTextField!
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var buttonCancel: UIButton!
    
    
    var okActaion : ((_ email:String)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.initialPresentScreen()
        self.mainView.layer.cornerRadius = 20
        self.mainView.clipsToBounds = true
        self.mainView.layer.applySketchShadow()
        self.email.label.text = "email".localized
    }
    
    
    
    @IBAction func cancel(_ sender: Any) {
        self.dismiss(animated: true)
    }
    @IBAction func done(_ sender: UIButton) {
        
        
        if((email.text?.count)! < 2){
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "enteremail".localized)
        }
        else{
            if !email.text!.isValidEmail(){
                NetworkManager.sharedInstance.showWarningSnackBar(msg: NetworkManager.sharedInstance.language(key:"invalidemail"));
            }else{
                self.dismiss(animated: true)
                self.okActaion?(self.email.text!)
            }}
    }
}
    
    
    
    
    
   
