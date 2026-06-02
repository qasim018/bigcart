//
//  AddressBook.swift
//  OpenCartApplication
//
//  Created by shobhit on 23/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class AddressBook: UIViewController {
    
    @IBOutlet weak var addressTableView: UITableView!
    @IBOutlet weak var newAddressBtn: UIButton!
    
    let defaults = UserDefaults.standard
    var whichApiToProcess:String = ""
    var addressBookViewModel:AddressBookViewModel!
    var addressIdStr : String = ""
    var addNewAddress : Bool!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.isNavigationBarHidden = false
        title = "addressbook".localized
        
        addressTableView.register(UINib(nibName: "AddressViewCell", bundle: nil), forCellReuseIdentifier: "AddressViewCell")
        addressTableView.rowHeight = UITableView.automaticDimension
        addressTableView.estimatedRowHeight = 100
        addressTableView.separatorColor = UIColor.clear
        
        newAddressBtn.initializeBtn(with: "addnewaddress".localized)
    //    newAddressBtn.titleLabel?.font = UIFont.boldSystemFont(ofSize: 15)
        
        addressIdStr = ""
        whichApiToProcess = ""
        callingHttppApi()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        
        if  whichApiToProcess == "deleteaddress"{
            requstParams["address_id"] = addressIdStr
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/deleteAddress", cuurentView: self){success,responseObject in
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
                        NetworkManager.sharedInstance.dismissLoader()
                        let dict = JSON(responseObject as! NSDictionary)
                        if dict["error"].intValue == 0{
                            let AC = UIAlertController(title: "", message: dict["message"].stringValue, preferredStyle: .alert)
                            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                                self.whichApiToProcess = ""
                                self.callingHttppApi();
                            })
                            
                            AC.addAction(okBtn)
                            self.present(AC, animated: true, completion: nil)
                        }else{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        }else{
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/getAddresses", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if let errorKey = dict.object(forKey: "fault") as? Bool,
                       errorKey {
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    } else {
                        self.addressBookViewModel = AddressBookViewModel(data: JSON(responseObject as! NSDictionary))
                        self.doFurtherProcessingWithResult(data: responseObject!)
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        }
    }
    
    func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func doFurtherProcessingWithResult(data:AnyObject){
        DispatchQueue.main.async {
            self.view.isUserInteractionEnabled = true
            NetworkManager.sharedInstance.dismissLoader()
            let resultDict = data as! NSDictionary
            if resultDict.object(forKey: "error") as! NSNumber == 1{
                NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict.object(forKey: "message") as! String)
            }else{
                self.addressTableView.dataSource = self
                self.addressTableView.reloadData()
            }
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "addressBookToAddNewAddressPage") {
            let viewController:AddNewAddress = segue.destination as UIViewController as! AddNewAddress
            viewController.receivedAddressId = addressIdStr
            viewController.addNewAddress = addNewAddress
            viewController.newAddressDelegate = self
        }
    }
    
    @IBAction func newAddressAction(_ sender: UIButton) {
        addNewAddress = true
        
        self.performSegue(withIdentifier: "addressBookToAddNewAddressPage", sender: self)
    }
    
    //MARK:- @objc Methods
    @objc
    func editAddressButtonTapped(sender: UIButton){
        addressIdStr = self.addressBookViewModel.getAddressData[sender.tag].addressId
        addNewAddress = false
        self.performSegue(withIdentifier: "addressBookToAddNewAddressPage", sender: self);
    }
    
    @objc
    func deleteAddressButtonTapped(sender: UIButton){
        addressIdStr = self.addressBookViewModel.getAddressData[sender.tag].addressId
        let AC = UIAlertController(title: "warning".localized, message: "cartemtyinfo".localized, preferredStyle: .alert)
        let okBtn = UIAlertAction(title: "ok".localized, style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
            self.whichApiToProcess = "deleteaddress";
            self.callingHttppApi()
        })
        let noBtn = UIAlertAction(title: "cancel".localized, style: .cancel, handler: {(_ action: UIAlertAction) -> Void in
        })
        AC.addAction(okBtn)
        AC.addAction(noBtn)
        self.present(AC, animated: true, completion: nil)
    }
}

//MARK:- Protocols
extension AddressBook: NewAddressAddHandlerDelegate {
    func newAddAddreressSuccess(data:Bool){
        if data{
            addressIdStr = ""
            whichApiToProcess = ""
            callingHttppApi()
        }
    }
}

//MARK:- TableView Methods
extension AddressBook: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return self.addressBookViewModel.getAddressData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AddressViewCell", for: indexPath) as! AddressViewCell
        cell.addressValue.text = self.addressBookViewModel.getAddressData[indexPath.row].addressValue
        cell.editButton.tag = indexPath.row
        cell.editButton.addTarget(self, action: #selector(editAddressButtonTapped(sender:)), for: .touchUpInside)
        cell.deleteButton.tag = indexPath.row
        cell.deleteButton.addTarget(self, action: #selector(deleteAddressButtonTapped(sender:)), for: .touchUpInside)
        cell.addressLabel.text = NetworkManager.sharedInstance.language(key: "address")+" "+"\(indexPath.row + 1)"
        
        
        if self.addressBookViewModel.getAddressData[indexPath.row].addressId == addressBookViewModel.defaultAddress {
            // this mean that this cell is the defult
            cell.defulteView.isHidden = false
        } else {
            cell.defulteView.isHidden = true
        }
       
        return cell
    }
}
