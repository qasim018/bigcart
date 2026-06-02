//
//  ShippingAddressPicker.swift
//  OpenCartMpV3
//
//  Created by kunal on 21/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//

import UIKit

class ShippingAddressPicker: UIViewController {
    
    @IBOutlet weak var addNewAddressButton: UIButton!
    @IBOutlet weak var addressTableView: UITableView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var labelTitle: UILabel!
    var shippingAddressViewModel:ShippingAddressViewModel!
    var addressPickerDelegate:ShippingAddressPickerDelegate!
    let defaults = UserDefaults.standard;
    var shippingId:String = ""
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addressTableView.register(UINib(nibName: "PaymentTableViewCell", bundle: nil), forCellReuseIdentifier: "PaymentTableViewCell")
        addressTableView.rowHeight = UITableView.automaticDimension
        self.addressTableView.estimatedRowHeight = 50
        addressTableView.separatorColor = UIColor.clear
        addressTableView.dataSource = self
        addressTableView.delegate = self
        addNewAddressButton.setTitle("addnewaddress".localized, for: .normal)
        addNewAddressButton.layer.addBasicShadow(cornerRadius: 15)
        self.addNewAddressButton.titleEdgeInsets = UIEdgeInsets(top: 0,left: 10,bottom: 0,right: 10)
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationItem.backBarButtonItem = UIBarButtonItem(title: " ", style: .plain, target: nil, action: nil)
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
    
    @IBAction func actionBack(_ sender: UIButton) {
        self.dismiss(animated: false)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "addnewaddress") {
            let viewController:AddNewAddress = segue.destination as UIViewController as! AddNewAddress
            viewController.newAddressDelegate = self
            viewController.viaCheckout = true
            viewController.addNewAddress = true
        }
    }
    
    func callingHttppApi() {
        self.view.isUserInteractionEnabled = false
        self.activityIndicator.startAnimating()
        let customerId = self.defaults.object(forKey:"customer_id");
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        if customerId != nil{
            requstParams["function"] = "shippingAddress"
            requstParams["address_id"] = self.shippingId
            requstParams["payment_address"] = "existing"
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
                    self.shippingAddressViewModel = ShippingAddressViewModel(data:JSON(responseObject as! NSDictionary))
                    GlobalVariables.shippingAddressViewModel = self.shippingAddressViewModel
                    self.addressTableView.reloadData()
                }
            }else if success == 2{
                self.activityIndicator.stopAnimating()
                self.callingHttppApi();
            }
        }
    }
}

extension ShippingAddressPicker: NewAddressAddHandlerDelegate {
    func newAddAddreressSuccess(data:Bool){
        callingHttppApi()
    }
}

extension ShippingAddressPicker: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return shippingAddressViewModel.getShippingAddressData.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell:PaymentTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PaymentTableViewCell") as! PaymentTableViewCell
        cell.methodDescription.text = shippingAddressViewModel.getShippingAddressData[indexPath.row].addressData
        
        if shippingId == shippingAddressViewModel.getShippingAddressData[indexPath.row].addressId {
            cell.roundImageView.backgroundColor = UIColor(named: "MainColor")
        }else{
            cell.roundImageView.backgroundColor = .white
        }
        
        return cell;
    }
    
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return NetworkManager.sharedInstance.language(key: "shippingaddress")
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        shippingId = shippingAddressViewModel.getShippingAddressData[indexPath.row].addressId
        let address = shippingAddressViewModel.getShippingAddressData[indexPath.row].addressData
        addressPickerDelegate.selectShippingAddress(data: true, addressId:shippingId , address: address!)
//        self.navigationController?.popViewController(animated: true)
        self.dismiss(animated: false)
        
    }
}
