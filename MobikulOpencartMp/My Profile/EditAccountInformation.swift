//
//  EditAccountInformation.swift
//  OpenCartApplication
//
//  Created by shobhit on 24/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit
import Alamofire
import TransitionButton

class EditAccountInformation: UIViewController {
    
    @IBOutlet var tableView: UITableView!
    @IBOutlet var continueButton: UIButton!
    
    @IBOutlet weak var deleteAccount: UIButton!
    var editAccountInformationViewModel:EditAccountInformationViewModel!
    let defaults = UserDefaults.standard;
    var whichApiToProcess:String  = ""
    var formTypeData = [FormFielderType]()
    var accesibleType = [String]()
    var productModel = ProductViewModel()
    var password = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        
        navigationController?.isNavigationBarHidden = false
        
        title = NetworkManager.sharedInstance.language(key: "accountinformation")
        whichApiToProcess = ""
        formTypeData = [.normalTextField,.normalTextField,.emailTextField,.phonetextField,.faxTextField]
        accesibleType = ["firstname","lastname","email","phone","fax"]
        
        tableView.register(UINib(nibName: "NormalTextField", bundle: nil), forCellReuseIdentifier: "NormalTextField")
        tableView.register(UINib(nibName: "EmailTextFieldCell", bundle: nil), forCellReuseIdentifier: "EmailTextFieldCell")
        tableView.register(UINib(nibName: "PhoneTextFieldCell", bundle: nil), forCellReuseIdentifier: "PhoneTextFieldCell")
        tableView.rowHeight = 70
      
        
        continueButton.initializeBtn(with: "continue".localized)
        continueButton.isHidden = true
        continueButton.layer.borderColor = UIColor.lightGray.cgColor
        continueButton.layer.borderWidth = 0.5
        deleteAccount.initializeBtn(with: "Delete Account".localized)
        deleteAccount.layer.borderColor = UIColor.lightGray.cgColor
        deleteAccount.layer.borderWidth = 0.5
        
        callingHttppApi()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        continueButton.layer.borderColor = UIColor.lightGray.cgColor
    }
    
    @IBAction func deleteAccountClick(_ sender: Any) {
        whichApiToProcess = ""
        if  editAccountInformationViewModel.addrerssReceivedModel.emailAddress == "demo@webkul.com" || editAccountInformationViewModel.addrerssReceivedModel.emailAddress == "demo1@webkul.com" {
            
            NetworkManager.sharedInstance.showWarningSnackBar(msg:"You are not autherized to delete this account Please contect to support".localized)
        }else{
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "alert".localized), message: NetworkManager.sharedInstance.language(key: "deleteAcountmessagewarning".localized), preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok".localized), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                
                self.passwordAlertCall()
            })
            let noBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel".localized), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
                print("NotDeleted")
            })
            AC.addAction(okBtn)
            AC.addAction(noBtn)
            self.present(AC, animated: true, completion: nil)
            
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        
    }
    
    
    func loginRequest() {
        var loginRequest = [String:String]();
        loginRequest["apiKey"] = API_USER_NAME;
        loginRequest["apiPassword"] = API_KEY.md5;
        if self.defaults.object(forKey: "language") != nil{
            loginRequest["language"] = self.defaults.object(forKey: "language") as? String;
        }
        if self.defaults.object(forKey: "currency") != nil{
            loginRequest["currency"] = self.defaults.object(forKey: "currency") as? String;
        }
        if self.defaults.object(forKey: "customer_id") != nil{
            loginRequest["customer_id"] = self.defaults.object(forKey: "customer_id") as? String;
        }
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self){val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                
                self.defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                self.defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                self.defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                self.defaults.synchronize();
                self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest();
                
            }
        }
    }
    func passwordAlertCall(){
        let AC = UIAlertController(title:NetworkManager.sharedInstance.language(key:"Please enter the password for account associated with below email.".localized), message: self.editAccountInformationViewModel.addrerssReceivedModel.emailAddress, preferredStyle: .alert)
        AC.addTextField { (textField) in
            textField.isSecureTextEntry = true
            let button = UIButton()
            button.setImage( UIImage(named: "ic_eye_closed"), for: .normal)
            button.frame = CGRect(x: CGFloat(0), y: CGFloat(0), width: CGFloat(50), height: CGFloat(50))
            textField.rightView = button
            textField.rightViewMode = .always
          //  button.addTarget(self, action: #selector(hideunHidePassword(sender:)), for: .touchUpInside)
            button.addTapGestureRecognizer{
                        if textField.isSecureTextEntry{
                            textField.isSecureTextEntry = false
                            button.setImage(UIImage(named: "ic_eye_open")!, for: .normal)
                        }else{
                            textField.isSecureTextEntry = true
                            button.setImage(UIImage(named: "ic_eye_closed")!, for: .normal)
                        }
            }
            textField.placeholder = NetworkManager.sharedInstance.language(key:"password".localized);
            textField.applyAlingment()
            
        }
        let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key:"Delete Account".localized), style: .default, handler: {(_ action: UIAlertAction) -> Void in
            let textField = AC.textFields![0]
            
            self.password = textField.text!;
            self.whichApiToProcess = "customerLogin"
            self.callingHttppApi()
            
            
        })
        let noBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
            print("NotDeleted")
        })
        okBtn.setValue(UIColor.red, forKey: "titleTextColor")
        AC.addAction(okBtn)
        AC.addAction(noBtn)
        self.parent!.present(AC, animated: true, completion: nil)
    }
 
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader(lotti: false )
        
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        
        if whichApiToProcess == "editCustomer" {
            requstParams["firstname"] = self.editAccountInformationViewModel.addrerssReceivedModel.firstName
            requstParams["lastname"] = self.editAccountInformationViewModel.addrerssReceivedModel.lastName
            requstParams["email"] = self.editAccountInformationViewModel.addrerssReceivedModel.emailAddress
            requstParams["telephone"] = self.editAccountInformationViewModel.addrerssReceivedModel.telephone
            requstParams["fax"] = self.editAccountInformationViewModel.addrerssReceivedModel.fax
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/editCustomer", cuurentView: self){success,responseObject in
                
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
                        let resultDict : JSON = JSON(responseObject!)
                        if resultDict["error"].number == 1{
                            let AC = UIAlertController(title: "warning".localized, message: resultDict["message"].stringValue, preferredStyle: .alert)
                            let okBtn = UIAlertAction(title: "ok".localized, style: .destructive, handler: {(_ action: UIAlertAction) -> Void in
                                
                            })
                            AC.addAction(okBtn)
                            self.present(AC, animated: true, completion:nil)
                        }else{
                            self.defaults.set(self.editAccountInformationViewModel.addrerssReceivedModel.emailAddress, forKey: "email")
                            self.defaults.set(self.editAccountInformationViewModel.addrerssReceivedModel.firstName, forKey: "firstname")
                            self.defaults.set(self.editAccountInformationViewModel.addrerssReceivedModel.lastName, forKey: "lastname")
                            self.defaults.synchronize()
                            self.navigationController?.popViewController(animated: true)
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg:resultDict["message"].stringValue)
                        }
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        }else if whichApiToProcess == "customerLogin" {
            requstParams["username"] = self.editAccountInformationViewModel.addrerssReceivedModel.emailAddress
            requstParams["password"] = self.password
            let regToken = self.defaults.string(forKey: "deviceToken")
            if regToken != "" {
                requstParams["ios_device_id"] = regToken
            }
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/customerLogin", cuurentView: self){success,responseObject in
                if success == 1 {
                    NetworkManager.sharedInstance.dismissLoader()
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault {
//                            self.callingHttppApi()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    }else{
                        if responseObject?["error"] as? Int == 1 {
                            
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: responseObject?["message"] as! String)
                            self.view.isUserInteractionEnabled = true
                            self.passwordAlertCall()
                            
                            
                        }else {
                            self.whichApiToProcess = "deleteAccount"
                            self.callingHttppApi()
                        }
                        
                        
                        print("deleted")
                        
                    }
                    
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi();
                }
            }
        }
        
        
        else if whichApiToProcess == "deleteAccount"{
            NetworkManager.sharedInstance.callingHttpRequest(params: requstParams, apiname: "customer/deleteaccount", cuurentView: self) { success, responseObject in
                
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.callingHttppApi()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    }else{
                        NetworkManager.sharedInstance.dismissLoader()
                        for key in UserDefaults.standard.dictionaryRepresentation().keys {
                            UserDefaults.standard.removeObject(forKey: key.description)
                            UserDefaults.standard.synchronize()
                        }
                        self.dismiss(animated: true)
                        self.tabBarController!.tabBar.items?[3].badgeValue = nil
                        
                        NetworkManager.sharedInstance.updateCartShortCut(count:"", succ: false)
                        self.productModel.deleteAllRecentViewProductData()
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "refreshRecentView"), object: nil)
                        NetworkManager.sharedInstance.showSuccessSnackBar(msg: responseObject?["message"] as! String)
                        NotificationCenter.default.post(name: Notification.Name(rawValue: "removewishlistdata"), object: self)
                        self.parent!.dismiss(animated: true)
                        
                        
                    }
                }else if success == 2{
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
                
                
            }
        }else{
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/myAccount", cuurentView: self){success,responseObject in
                
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    }else{
                        self.view.isUserInteractionEnabled = true
                        NetworkManager.sharedInstance.dismissLoader()
                        self.editAccountInformationViewModel = EditAccountInformationViewModel(data: JSON(responseObject as! NSDictionary))
                        self.doFurtheProcessingWithResult()
                        
                        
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
    
    
    func doFurtheProcessingWithResult(){
        continueButton.isHidden = false
        self.tableView.dataSource = self
        self.tableView.reloadData()
    }
    
    
    @IBAction func continueAction(_ sender: UIButton) {
        whichApiToProcess = "editCustomer"
        
        if !self.editAccountInformationViewModel.addrerssReceivedModel.firstName.isValid(name:"firstname".localized ){
            if let cell = tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? NormalTextField {
                cell.textFieldNormal.becomeFirstResponder()
            }
            return
        }
        else if !self.editAccountInformationViewModel.addrerssReceivedModel.lastName.isValid(name:"lastname".localized ){
            if let cell = tableView.cellForRow(at: IndexPath(row: 1, section: 0)) as? NormalTextField {
                cell.textFieldNormal.becomeFirstResponder()
            }
            return
        }
        else if !self.editAccountInformationViewModel.addrerssReceivedModel.emailAddress.isValid(name:"email".localized ){
            if let cell = tableView.cellForRow(at: IndexPath(row: 2, section: 0)) as? EmailTextFieldCell {
                cell.textFieldNormal.becomeFirstResponder()
            }
            return
        }
        else if !self.editAccountInformationViewModel.addrerssReceivedModel.emailAddress.isValidEmail() {
            NetworkManager.sharedInstance.showErrorSnackBar(msg: "invalidemail".localized)
            if let cell = tableView.cellForRow(at: IndexPath(row: 2, section: 0)) as? EmailTextFieldCell {
                cell.textFieldNormal.becomeFirstResponder()
            }
            return
        }
        
        else if !self.editAccountInformationViewModel.addrerssReceivedModel.telephone.isValid(name:"mobileno".localized ){
            if let cell = tableView.cellForRow(at: IndexPath(row: 3, section: 0)) as? PhoneTextFieldCell {
                cell.textFieldNormal.becomeFirstResponder()
            }
            return
        }
        
        
        callingHttppApi();
        
    }
    
    
    
}

//MARK:- TableView Methods
extension EditAccountInformation: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return formTypeData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let formType = formTypeData[indexPath.row]
        
        
       
        
        
        
        
        switch  formType{
        case .emailTextField:
            let cell:EmailTextFieldCell = tableView.dequeueReusableCell(withIdentifier: "EmailTextFieldCell") as! EmailTextFieldCell
            cell.delegate = self
            if accesibleType[indexPath.row] == "email"{
                cell.textFieldNormal.label.text = "email".localized
                cell.textFieldNormal.accessibilityLabel = accesibleType[indexPath.row]
                cell.textFieldNormal.text = self.editAccountInformationViewModel.addrerssReceivedModel.emailAddress
            }
            return cell
        case .normalTextField:
            let cell:NormalTextField = tableView.dequeueReusableCell(withIdentifier: "NormalTextField") as! NormalTextField
            cell.delegate = self
            if accesibleType[indexPath.row] == "firstname"{
                cell.textFieldNormal.label.text  = "firstname".localized
                cell.textFieldNormal.accessibilityLabel = accesibleType[indexPath.row]
                cell.textFieldNormal.text = self.editAccountInformationViewModel.addrerssReceivedModel.firstName
            }else if accesibleType[indexPath.row] == "lastname"{
             cell.textFieldNormal.label.text = "lastname".localized
                cell.textFieldNormal.accessibilityLabel = accesibleType[indexPath.row]
                cell.textFieldNormal.text = self.editAccountInformationViewModel.addrerssReceivedModel.lastName
            }
            return cell
        case .phonetextField:
            let cell:PhoneTextFieldCell = tableView.dequeueReusableCell(withIdentifier: "PhoneTextFieldCell") as! PhoneTextFieldCell
            cell.delegate = self
            if accesibleType[indexPath.row] == "phone"{
                cell.textFieldNormal.label.text = "telephoneno".localized
                cell.textFieldNormal.accessibilityLabel = accesibleType[indexPath.row]
                cell.textFieldNormal.text = self.editAccountInformationViewModel.addrerssReceivedModel.telephone
            }
            return cell
        case .faxTextField:
            let cell:PhoneTextFieldCell = tableView.dequeueReusableCell(withIdentifier: "PhoneTextFieldCell") as! PhoneTextFieldCell
            cell.delegate = self
            cell.textFieldNormal.label.text = "fax".localized
            cell.textFieldNormal.accessibilityLabel = accesibleType[indexPath.row]
            cell.textFieldNormal.text = self.editAccountInformationViewModel.addrerssReceivedModel.fax
            
            return cell
            
        default:
            return UITableViewCell()
        }
    }
}

//MARK:- Protocols Implementation
extension EditAccountInformation: FormFieldTextValueHandler {
    
    func getFormFieldValue(val:String,type:String){
        switch  type {
        case "firstname":
            self.editAccountInformationViewModel.addrerssReceivedModel.firstName = val
            break
        case "lastname":
            self.editAccountInformationViewModel.addrerssReceivedModel.lastName = val
            break
        case "email":
            self.editAccountInformationViewModel.addrerssReceivedModel.emailAddress = val
            break
        case "phone":
            self.editAccountInformationViewModel.addrerssReceivedModel.telephone = val
            break
        case "fax":
            self.editAccountInformationViewModel.addrerssReceivedModel.fax = val
        default:
            break
        }
    }
}
