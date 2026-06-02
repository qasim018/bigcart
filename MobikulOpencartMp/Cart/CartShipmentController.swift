//
//  CartShipmentController.swift
//  DrCrazy
//
//  Created by kunal on 05/07/19.
//  Copyright © 2019 webkul. All rights reserved.
//

import UIKit

class CartShipmentController: UIViewController {
    
    //MARK:- @IBOutlets
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var topMessage: UILabel!
    @IBOutlet weak var countryLabel: UILabel!
    @IBOutlet weak var countryPickerView: UIPickerView!
    @IBOutlet weak var stateLabel: UILabel!
    @IBOutlet weak var statePickerView: UIPickerView!
    @IBOutlet weak var zipLabel: UILabel!
    @IBOutlet weak var zipField: UITextField!
    @IBOutlet weak var applyButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var activityIndicatorView: UIActivityIndicatorView!
    
    //MARK:- Properties
    var defaultShipmentCode:String = ""
    var shipmentCountryViewModel:ShipmentCountryViewModel!
    var shipingMethodViewModel:ShipingMethodViewModel!
    var countryId:String = ""
    var zoneId:String = ""
    var defaultZonePos:Int = -1
    var apiToCall:API_TO_CAll = .getCountryData
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tableView.isHidden = true
        topMessage.text = "shippingestimate".localized
        countryLabel.text = "country".localized
        stateLabel.text = "state".localized
        zipLabel.text = "zip".localized
        
        applyButton.initializeBtn(with: "getquotes".localized)
        
        apiToCall = .getCountryData
        
        zipField.applyAlingment()
        zipField.tintColor = Colors.ACCENT_COLOR
        zipField.translatesAutoresizingMaskIntoConstraints = false
        zipField.layer.borderWidth = 1
        zipField.layer.borderColor = UIColor.darkGray.cgColor
        NSLayoutConstraint.activate([zipField.heightAnchor.constraint(equalToConstant: 50)])
        
        self.callingHttppApi()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        zipField.layer.borderColor = UIColor.darkGray.cgColor
    }
    
    //MARK:- @IBActions
    @IBAction func closeClick(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func applyClick(_ sender: UIButton) {
        apiToCall = .getShipmentData
        self.defaultShipmentCode = ""
        self.callingHttppApi()        
    }
    
    //MARK:- @objc Methods
    @objc
    func applyShipment(sender: UIButton){
        if  defaultShipmentCode == "" {
            NetworkManager.sharedInstance.showWarningSnackBar(msg: "pleaseselectshipmentmethod".localized)
        } else {
            apiToCall = .applyShipment
            self.callingHttppApi()
        }
    }
    
    @objc
    func dismissShipment(sender: UIButton) {
        self.tableView.isHidden = true
    }
    
    //MARK:- API Calls
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        activityIndicatorView.startAnimating()
        let sessionId = sharedPrefrence.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        var ApiName:String = ""
        
        switch apiToCall {
        case .getCountryData:
            ApiName = "cart/getCountry"
        case .getShipmentData:
            ApiName = "cart/getShipping"
            requstParams["zone_id"] = self.zoneId;
            requstParams["country_id"] = self.countryId;
            requstParams["postcode"] = self.zipField.text;
        case .applyShipment:
            ApiName = "cart/applyShipping";
            requstParams["shipping_method"] = self.defaultShipmentCode
        }
        
        NetworkManager.sharedInstance.callingHttpRequest(
            params:requstParams,
            apiname:ApiName,
            cuurentView: self
        ) {val, responseObject in
            if val == 1 {
                self.view.isUserInteractionEnabled = true
                self.activityIndicatorView.stopAnimating()
                let dict = JSON(responseObject as! NSDictionary)
                if dict["fault"].intValue == 1 {
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                }else{
                    if self.apiToCall == .getCountryData{
                        self.shipmentCountryViewModel = ShipmentCountryViewModel(data: dict)
                    }else if self.apiToCall == .getShipmentData{
                        self.shipingMethodViewModel = ShipingMethodViewModel(data:dict)
                        
                    }else if self.apiToCall == .applyShipment{
                        if dict["error"].intValue == 0{
                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: dict["message"].stringValue)
                            self.dismiss(animated: true, completion: nil)
                        }else{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: dict["message"].stringValue)
                        }
                    }
                    self.doFurther()
                }
            }else if val == 2{
                self.activityIndicatorView.stopAnimating()
                self.callingHttppApi()
            }
        }
    }
    
    func doFurther(){
        if self.apiToCall == .getCountryData{
            if self.shipmentCountryViewModel.shipmentCountry.count > 0{
                self.countryPickerView.delegate = self
                self.countryPickerView.dataSource = self
                self.countryId = shipmentCountryViewModel.shipmentCountry[0].country_id
                let data = shipmentCountryViewModel.shipmentCountry[0].zoneData
                if data.count > 0{
                    self.defaultZonePos = 0;
                    self.zoneId = data[0].zone_id
                }
                self.statePickerView.delegate =  self
                self.statePickerView.dataSource = self
            }
        }else if self.apiToCall == .getShipmentData{
            if self.shipingMethodViewModel.shipping_method.count > 0{
                self.tableView.isHidden = false
                self.tableView.delegate = self
                self.tableView.dataSource = self
                self.tableView.reloadData()
            }else{
                NetworkManager.sharedInstance.showWarningSnackBar(msg: "noshipmentavailable".localised)
            }
        }
    }
}

//MARK:- PickerView Methods
extension CartShipmentController: UIPickerViewDelegate, UIPickerViewDataSource {
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if pickerView == self.countryPickerView {
            return self.shipmentCountryViewModel.shipmentCountry.count
        }else if pickerView == self.statePickerView {
            if defaultZonePos != -1 {
                return self.shipmentCountryViewModel.shipmentCountry[defaultZonePos].zoneData.count
            } else {
                return 0
            }
        } else {
            return 0
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView == self.countryPickerView {
            return self.shipmentCountryViewModel.shipmentCountry[row].name
        } else if pickerView == self.statePickerView {
            if defaultZonePos != -1{
                return self.shipmentCountryViewModel.shipmentCountry[defaultZonePos].zoneData[row].name
            } else {
                return ""
            }
        } else {
            return ""
        }
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView == self.countryPickerView {
            self.countryId = self.shipmentCountryViewModel.shipmentCountry[row].country_id
            self.defaultZonePos = row
            self.statePickerView.reloadAllComponents()
            if self.shipmentCountryViewModel.shipmentCountry[row].zoneData.count > 0 {
                self.zoneId = self.shipmentCountryViewModel.shipmentCountry[row].zoneData[0].zone_id
            } else {
                self.zoneId = ""
            }
        } else if pickerView == self.statePickerView {
            self.zoneId = self.shipmentCountryViewModel.shipmentCountry[defaultZonePos].zoneData[row].zone_id
        }
    }
}

//MARK:- TableView Methods
extension CartShipmentController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == 0{
            return "shipmentmethod".localized;
        }else{
            return ""
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0{
            return self.shipingMethodViewModel.shipping_method.count
        }else{
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            let data = self.shipingMethodViewModel.shipping_method[indexPath.row]
            if self.defaultShipmentCode == data.code{
                cell.accessoryType = .checkmark
            }else{
                cell.accessoryType = .none
            }
            cell.textLabel?.text = data.title
            cell.detailTextLabel?.text = data.text
            return cell
        } else {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: "CartShipmentApplyCell", for: indexPath) as? CartShipmentApplyCell else { return UITableViewCell()}
            cell.applyButton.addTarget(self, action: #selector(applyShipment(sender:)), for: .touchUpInside)
            cell.cancelButton.addTarget(self, action: #selector(dismissShipment(sender:)), for: .touchUpInside)
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        defaultShipmentCode = self.shipingMethodViewModel.shipping_method[indexPath.row].code
        self.tableView.reloadData()
    }
}

extension CartShipmentController {
    enum API_TO_CAll{
        case getCountryData
        case getShipmentData
        case applyShipment
    }
}
