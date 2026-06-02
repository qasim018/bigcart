//
//  ChangePassword.swift
//  OpenCartApplication
//
//  Created by shobhit on 24/08/17.
//  Copyright © 2017 webkul. All rights reserved.
//

import UIKit

class ChangePassword: UIViewController {
   
    @IBOutlet var tableView: UITableView!
    @IBOutlet var continueButton: UIButton!
    
    var formTypeData = [FormFielderType]()
    var accesibleType = [String]()
    let defaults = UserDefaults.standard
    var passwordData:String = ""
    var conPasswordData:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.isNavigationBarHidden = false
        title = "changepassword".localized
        
        formTypeData = [.passwordTextField,.passwordTextField]
        accesibleType = ["password","conpassword"]
        
        tableView.register(UINib(nibName: "PasswordTextFieldCell", bundle: nil), forCellReuseIdentifier: "PasswordTextFieldCell")
        tableView.rowHeight = 70
       
        tableView.dataSource = self
        tableView.reloadData()
        
        continueButton.initializeBtn(with: "save".localized)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
    }
    
    @IBAction func continueAction(_ sender: UIButton) {
        var msg : String = ""
        var passwdStatus = false
        if passwordData == "" {
            msg = NetworkManager.sharedInstance.language(key: "pleasefillpassword");
        } else if (passwordData.count) < 4 {
            msg = NetworkManager.sharedInstance.languageBundle.localizedString(forKey: "passwordmusthave4characters", value: "", table: nil);
        } else if conPasswordData == "" {
            msg = NetworkManager.sharedInstance.language(key: "pleasefillconfirmnewpassword");
            passwdStatus = true
            if let cell = tableView.cellForRow(at: IndexPath(row: 1, section: 0)) as? PasswordTextFieldCell {
                cell.textFieldNormal.becomeFirstResponder()
            }
        } else if (passwordData != conPasswordData) {
            msg = NetworkManager.sharedInstance.language(key:  "passwordnotmatch");
        }
        if msg != ""{
            NetworkManager.sharedInstance.showErrorSnackBar(msg:msg)
            if !passwdStatus {
                if let cell = tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? PasswordTextFieldCell {
                    cell.textFieldNormal.becomeFirstResponder()
                }
            }
        } else {
            callingHttppApi();
        }
    }
    
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["password"] = passwordData
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/editPassword", cuurentView: self){success,responseObject in
            if success == 1 {
                
                let dict = responseObject as! NSDictionary;
                if let errorKey = dict.object(forKey: "fault") as? Bool,
                   errorKey {
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                } else {
                    let resultDict : JSON = JSON(responseObject!)
                    if resultDict["error"].number == 1{
                        NetworkManager.sharedInstance.dismissLoader()
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    } else {
                        NetworkManager.sharedInstance.dismissLoader()
                        self.navigationController?.popViewController(animated: true)
                        NetworkManager.sharedInstance.showSuccessSnackBar(msg:resultDict["message"].stringValue)
                    }
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi()
            }
        }
    }
}

//MARK:- TableView Method
extension ChangePassword: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return formTypeData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let formType = formTypeData[indexPath.row]
        switch  formType{
        case .passwordTextField:
            let cell:PasswordTextFieldCell = tableView.dequeueReusableCell(withIdentifier: "PasswordTextFieldCell") as! PasswordTextFieldCell
            cell.delegate = self
            if accesibleType[indexPath.row] == "password" {
                cell.textFieldNormal.label.text = "password".localized
                cell.textFieldNormal.accessibilityLabel = accesibleType[indexPath.row]
            } else if accesibleType[indexPath.row] == "conpassword" {
                cell.textFieldNormal.label.text = "conpassword".localized
                cell.textFieldNormal.accessibilityLabel = accesibleType[indexPath.row]
            }
            return cell
            
        default:
            return UITableViewCell()
        }
    }
}

//MARK:- Protocol Call
extension ChangePassword: FormFieldTextValueHandler {
    
    func getFormFieldValue(val:String,type:String){
        switch  type {
        case "password":
            passwordData = val
            break
        case "conpassword":
            conPasswordData = val
            break
        default:
            break
        }
    }
}
