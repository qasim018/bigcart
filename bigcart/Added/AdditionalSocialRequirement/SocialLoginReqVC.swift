//
//  SocialLoginReqVC.swift
//  bigcart
//
//  Created by Reham Ayman on 29/03/2024.
//

import UIKit

class SocialLoginReqVC: UIViewController {
    
    //MARK: - VARS
    
    
    
    
    //MARK: - OUTLETS
    @IBOutlet weak var topView: UIView!
    
   
    
    @IBOutlet weak var mainView: UIView!
    
    //MARK: - MAIN VIEW CYCYLE
    
    
  


    override func viewDidLoad() {
        super.viewDidLoad()

     
    }
    //MARK: - ACTIONS
    
    
    
    
    //MARK: - FUNCTIONS
    func setUpMainView () {
        self.mainView.layer.addBasicShadow(cornerRadius: 20 )
        self.topView.layer.addBasicShadow(cornerRadius: 4)
    }


}
