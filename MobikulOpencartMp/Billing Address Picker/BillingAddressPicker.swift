//
//  BillingAddressPicker.swift
//  OpenCartMpV3
//
//  Created by kunal on 21/12/17.
//  Copyright ©️ 2017 kunal. All rights reserved.
//

import UIKit

class BillingAddressPicker: UIViewController {
    
    @IBOutlet weak var addNewAddressButton: UIButton!
    @IBOutlet weak var addressTableView: UITableView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var labelTitle: UILabel!
    var billingAddressViewModel:BillingAddressViewModel!
    var addressID:String = ""
    var step1 = true
    var addressPickerDelegate:BillingAddressPickerDelegate!
    let defaults = UserDefaults.standard
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addressTableView.register(UINib(nibName: "PaymentTableViewCell", bundle: nil), forCellReuseIdentifier: "PaymentTableViewCell")
        addressTableView.rowHeight = UITableView.automaticDimension
        self.addressTableView.estimatedRowHeight = 50
        addressTableView.separatorColor = UIColor.clear
        addressTableView.dataSource = self
        addressTableView.delegate = self
        labelTitle.text = "BILLING ADDRESS"
        self.addNewAddressButton.setTitle( "addnewaddress".localized, for: .normal)
        self.addNewAddressButton.layer.addBasicShadow(cornerRadius: 15)
        self.addNewAddressButton.titleEdgeInsets = UIEdgeInsets(top: 0,left: 10,bottom: 0,right: 10)
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationItem.backBarButtonItem = UIBarButtonItem(title: " ", style: .plain, target: nil, action: nil)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return billingAddressViewModel.getBillingAddressData.count
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "addnewaddress") {
            let viewController:AddNewAddress = segue.destination as UIViewController as! AddNewAddress
            viewController.newAddressDelegate = self
            viewController.viaCheckout = true
            viewController.addNewAddress = true
        }
    }
    
    @IBAction func actionBack(_ sender: UIButton) {
        self.dismiss(animated: false)
    }
    
    @IBAction func addNewAddressButtonClick(_ sender: UIButton) {
//        self.performSegue(withIdentifier: "addnewaddress", sender: self)
        
        if let viewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "AddNewAddress") as? AddNewAddress {
            
            viewController.newAddressDelegate = self
            viewController.viaCheckout = true
            viewController.addNewAddress = true
            viewController.modalPresentationStyle = .overFullScreen
            self.present(viewController, animated: false)
        }
        
        
    }
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        self.activityIndicator.startAnimating()
        let customerId = self.defaults.object(forKey:"customer_id");
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        if customerId != nil{
            requstParams["function"] = "paymentAddress"
        }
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
                    self.billingAddressViewModel = BillingAddressViewModel(data:JSON(responseObject as! NSDictionary))
                    GlobalVariables.billingAddressViewModel = self.billingAddressViewModel
                    self.addressTableView.reloadData()
                }
            }else if success == 2{
                self.activityIndicator.stopAnimating()
                self.callingHttppApi();
            }
        }
    }
}

extension BillingAddressPicker: NewAddressAddHandlerDelegate {
    func newAddAddreressSuccess(data:Bool){
        callingHttppApi()
    }
}

extension BillingAddressPicker: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell:PaymentTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PaymentTableViewCell") as! PaymentTableViewCell
        cell.methodDescription.text = billingAddressViewModel.getBillingAddressData[indexPath.row].addressData
        
        if addressID == billingAddressViewModel.getBillingAddressData[indexPath.row].addressId{
            cell.roundImageView.backgroundColor = UIColor(named: "MainColor")
        }else{
            cell.roundImageView.backgroundColor = .white
        }
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return NetworkManager.sharedInstance.language(key: "billingaddress")
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        addressID = billingAddressViewModel.getBillingAddressData[indexPath.row].addressId
        let address = billingAddressViewModel.getBillingAddressData[indexPath.row].addressData
        addressPickerDelegate.selectBillingAddress(data: true, addressId: addressID, address: address!, postalCode: billingAddressViewModel.getBillingAddressData[indexPath.row].postcode, addressWithoutSpace: billingAddressViewModel.getBillingAddressData[indexPath.row].addressWithoutSpace ?? "",city: billingAddressViewModel.getBillingAddressData[indexPath.row].city)
//        self.navigationController?.popViewController(animated: true)
        self.dismiss(animated: false)
    }
}
