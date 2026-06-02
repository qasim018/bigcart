//
//  PaymentController.swift
//  OpenCartMpV3
//
//  Created by kunal on 20/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//

import UIKit

class PaymentController: UIViewController {
    //MARK:- @IBOutlets
    @IBOutlet weak var ParentView: UIView!
    @IBOutlet weak var billingView: UIView!
    @IBOutlet weak var line1: UILabel!
    
    @IBOutlet weak var shippingView: UIView!
    @IBOutlet weak var line2: UILabel!
    @IBOutlet weak var line3: UILabel!
    @IBOutlet weak var shipmentView: UIView!
    @IBOutlet weak var line4: UILabel!
    @IBOutlet weak var line5: UILabel!
    @IBOutlet weak var paymentView: UIView!
    @IBOutlet weak var line6: UILabel!
    @IBOutlet weak var line7: UILabel!
    @IBOutlet weak var reviewView: UIView!
    @IBOutlet weak var line8: UILabel!
    
    @IBOutlet weak var billingLabel: UILabel!
    @IBOutlet weak var shippingLabel: UILabel!
    @IBOutlet weak var shipmentLabel: UILabel!
    @IBOutlet weak var paymentLabel: UILabel!
    @IBOutlet weak var reviewLabel: UILabel!
    
    
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var view3: UIView!
    @IBOutlet weak var view4: UIView!
    @IBOutlet weak var view5: UIView!
    
    @IBOutlet weak var paymentTableView: UITableView!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    //MARK:- Properties
    var paymentMethodViewModel :PaymentMethodViewModel!
    var orderReviewViewModel:OrderReviewViewModel!
    var paymentId:String = ""
    let defaults = UserDefaults.standard;
    var isShippingRequired:Bool = false
    var isAgree:Bool = true
    var isPulse:Bool = false
    var isTabbyAvailable = true
    var tabbyMessageKey : String = ""
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "payment".localized
        
        setUpView()
        settingUpTableView()
        
        billingLabel.text = "billingadd".localized
        shippingLabel.text = "shippingadd".localized
        paymentLabel.text = "payment".localized
        shipmentLabel.text = "shipment".localized
        reviewLabel.text = "reviews".localized
        isPulse = false
    }
    
    override func viewDidAppear(_ animated: Bool) {
        if !isPulse{
            NetworkManager.sharedInstance.ApplyPulseAnimation(parentView: self.view4, childView: self.paymentView)
            isPulse = true
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        tabBarController?.tabBar.items?[4].isEnabled = false
        if 4 < GlobalVariables.CurrentIndex{
            GlobalVariables.CurrentIndex = 4;
            self.view.isUserInteractionEnabled = true
        }
        else{
            let billingNavigationController = self.tabBarController?.viewControllers?[0]
            let nav = billingNavigationController as! UINavigationController;
            let billingViewController = nav.viewControllers[0] as! BillingInformation
            if billingViewController.billingAddressViewModel.isShippingRequired == 1{
                let shipmentNavigationController = self.tabBarController?.viewControllers?[2]
                let nav = shipmentNavigationController as! UINavigationController;
                let shipmentViewController = nav.viewControllers[0] as! ShipmentController
                paymentMethodViewModel = shipmentViewController.paymentMethodViewModel;
                isShippingRequired = true
            }else{
                paymentMethodViewModel = billingViewController.paymentMethodViewModel;
                isShippingRequired = false
            }
            
            
            self.doFurtherWork()
            self.isTabbyAvailable = self.paymentMethodViewModel.isTabbyAvilable
            self.tabbyMessageKey = self.paymentMethodViewModel.TabbyRejectionKey

        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        billingView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        billingView.layer.backgroundColor =  UIColor(named: "MainColor")?.cgColor
        
        shippingView.layer.backgroundColor =  UIColor(named: "MainColor")?.cgColor
        shippingView.layer.borderColor =  UIColor(named: "MainColor")?.cgColor
        
        shipmentView.layer.backgroundColor =  UIColor(named: "MainColor")?.cgColor
        shipmentView.layer.borderColor =  UIColor(named: "MainColor")?.cgColor
        
        paymentView.layer.borderColor =  UIColor(named: "MainColor")?.cgColor
    }
    
    private func setUpView() {
        line1.backgroundColor = UIColor(named: "select")
        line2.backgroundColor =  UIColor(named: "select")
        line3.backgroundColor =  UIColor(named: "select")
        line4.backgroundColor =  UIColor(named: "select")
        line5.backgroundColor =  UIColor(named: "select")
        line6.backgroundColor =  UIColor(named: "select")
        line7.backgroundColor =  UIColor(named: "select")
        line8.backgroundColor = UIColor(named: "select")
        applyCorner(views: [
            billingView,
            shippingView,
            shipmentView,
            paymentView,
            reviewView
        ])
        
        billingView.layer.borderWidth = 2.0
        billingView.layer.backgroundColor =  UIColor(named: "MainColor")?.cgColor
        billingView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        
        shippingView.layer.borderWidth = 2.0
        shippingView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        shippingView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        
        shipmentView.layer.borderWidth = 2.0
        shipmentView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        shipmentView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        
        paymentView.layer.borderWidth = 2.0
        paymentView.layer.backgroundColor = UIColor.white.cgColor
        paymentView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        continueButton.layer.addBasicShadow(cornerRadius: 15 )
        continueButton.initializeBtn(with: "continue".localized)
    }
    
    fileprivate func applyCorner(views: [UIView]) {
        if views.isEmpty { return }
        for view in views {
            view.layer.cornerRadius = 10
            view.layer.masksToBounds = true
        }
    }
    
    private func settingUpTableView() {
        paymentTableView.register(UINib(nibName: "PaymentTableViewCell", bundle: nil), forCellReuseIdentifier: "PaymentTableViewCell")
        paymentTableView.register(UINib(nibName: "CommentCell", bundle: nil), forCellReuseIdentifier: "CommentCell")
        paymentTableView.register(UINib(nibName: "PrivacyTableViewCell", bundle: nil), forCellReuseIdentifier: "PrivacyTableViewCell")
        paymentTableView.rowHeight = UITableView.automaticDimension
        self.paymentTableView.estimatedRowHeight = 50
        paymentTableView.separatorColor = UIColor.clear
    }
    
    //MARK:- IBActions
    @IBAction func closeController(_ sender: UIBarButtonItem) {
        GlobalVariables.proceedToCheckOut = false
        self.dismiss(animated: true)
    }
    
    @IBAction func billingClick(_ sender: UITapGestureRecognizer) {
        self.tabBarController!.selectedIndex = 0
    }
    
    @IBAction func shippingClick(_ sender: UITapGestureRecognizer) {
        if isShippingRequired{
            self.tabBarController!.selectedIndex = 1
        }
    }
    
    @IBAction func shipmentClick(_ sender: UITapGestureRecognizer) {
        if isShippingRequired{
            self.tabBarController!.selectedIndex = 2
        }
    }
    
    @IBAction func continueClick(_ sender: UIButton) {
        if paymentId  == ""{
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "selectpaymentmethod".localized)
        }else if isAgree == false{
            NetworkManager.sharedInstance.showWarningSnackBar(msg: NetworkManager.sharedInstance.language(key: "pleasecheckprivacypolicy"))
        } else{
            callingHttppApi()
            
        }
    }
    
    //MARK:- Network Calls
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        self.activityIndicator.startAnimating()
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["function"] = "confirm"
        requstParams["payment_method"] = self.paymentId
        requstParams["comment"] = self.paymentMethodViewModel.commentMessage
        requstParams["wallet"] = false
        requstParams["agree"] = "1"
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self){success,responseObject in
            if success == 1 {
                let dict = responseObject as! NSDictionary;
                if let errorKey = dict.object(forKey: "fault") as? Bool,
                   errorKey {
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                } else {
                    self.view.isUserInteractionEnabled = true
                    self.activityIndicator.stopAnimating()
                    self.orderReviewViewModel = OrderReviewViewModel(data:JSON(responseObject as! NSDictionary))
                    self.tabBarController?.tabBar.items?[4].isEnabled = true
                    GlobalVariables.CurrentIndex = 5;
                    self.tabBarController!.selectedIndex = 4
                }
            }else if success == 2{
                self.activityIndicator.stopAnimating()
                self.callingHttppApi();
            }
        }
    }
    
    @objc func showPrivacyMessage(sender: UIButton){
        self.performSegue(withIdentifier: "privacy", sender: self)
    }
    
    @objc func switchClick(sender: UISwitch){
        if sender.isOn{
            isAgree = true
        }else{
            isAgree = false
        }
    }
    
    @objc func writeComment(textField: UITextField) {
        paymentMethodViewModel.commentMessage = textField.text!
    }
    
    func doFurtherWork(){
        if paymentMethodViewModel.getPaymentMethod.count > 0{
            paymentTableView.dataSource = self
            paymentTableView.delegate = self
            paymentTableView.reloadData()
        }else{
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "message"), message: NetworkManager.sharedInstance.language(key: "nopayment"), preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                self.tabBarController!.selectedIndex = 0
            })
            AC.addAction(okBtn)
            self.present(AC, animated: true, completion: nil)
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "privacy") {
            let viewController:PrivacyPolicy = segue.destination as UIViewController as! PrivacyPolicy
            viewController.titleString = "termandcondition".localised
            viewController.privacyMessage = paymentMethodViewModel.getTermandCondition
        }
    }
}

// MARK:- Table View Methods
extension PaymentController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if section == 0{
            return paymentMethodViewModel.getPaymentMethod.count
        }else{
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0{
            let cell:PaymentTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PaymentTableViewCell") as! PaymentTableViewCell
           
            cell.methodDescription.text = paymentMethodViewModel.getPaymentMethod[indexPath.row].paymentTitle
            let paymentCode = paymentMethodViewModel.getPaymentMethod[indexPath.row].paymentCode
            if paymentCode == "tabby_installments" {
                cell.payIcon.image = UIImage(named: "tabby")
                
                if self.isTabbyAvailable == false {
                //    cell.mqinView.backgroundColor = .lightGray.withAlphaComponent(0.2)
                  //  cell.methodDescription.textColor = .red
                    if tabbyMessageKey ==  "under_limit" { //  "order_amount_too_low" {
                        
                        cell.methodDescription.text = "The purchase amount is below the minimum amount required to use Tabby, try adding more items or use another payment method".localized
                        
                    } else if  tabbyMessageKey ==   "not_enough_limit"   {   //"order_amount_too_high" {
                        cell.methodDescription.text = "This purchase is above your current spending limit with Tabby, try a smaller cart or use another payment method".localized
                        
                    } else {
                        
                        cell.methodDescription.text =  "Sorry, Tabby is unable to approve this purchase. Please use an alternative payment method for your order.".localized
                    }
                }
                
                
                
                
            } else if  paymentCode ==  "paytabs_creditcard" {
                cell.payIcon.image = UIImage(named: "visa")
            } else if paymentCode == "paytabs_mada" {
                cell.payIcon.image = UIImage(named: "Mada_Logo 1")
            } else if paymentCode == "paytabs_applepay" {
                cell.payIcon.image = UIImage(named: "Apple_Pay_Mark_RGB_041619 1")
            } else if paymentCode == "paytabs_stcpay" {
                cell.payIcon.image = UIImage(named: "Stc_pay 1")
            } else if paymentCode == "tamarapay" {
                cell.payIcon.image = UIImage(named: "tamara")
            }
            
            if paymentId == paymentMethodViewModel.getPaymentMethod[indexPath.row].paymentCode{
                cell.roundImageView.backgroundColor = UIColor(named: "MainColor")
            }else{
                cell.roundImageView.backgroundColor = .white
            }
            return cell
        }else if indexPath.section == 1{
            let cell:CommentCell = tableView.dequeueReusableCell(withIdentifier: "CommentCell") as! CommentCell
            cell.commentField.addTarget(self, action: #selector(self.writeComment), for: UIControl.Event.editingChanged)
            cell.commentField.text = self.paymentMethodViewModel.commentMessage
            return cell
        }else{
            let cell:PrivacyTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PrivacyTableViewCell") as! PrivacyTableViewCell
            cell.privacyMessage.addTarget(self, action: #selector(showPrivacyMessage(sender:)), for: .touchUpInside)
            cell.switchButton.addTarget(self, action: #selector(switchClick(sender:)), for: .valueChanged)
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section != 0 { return }
        let item = paymentMethodViewModel.getPaymentMethod[indexPath.row]
        if (item.paymentCode == "tabby_installments" && self.isTabbyAvailable == false){
           /// Make Alert
            ///
            return
        }
        paymentId = item.paymentCode
        self.paymentTableView.reloadData()
    }
}
