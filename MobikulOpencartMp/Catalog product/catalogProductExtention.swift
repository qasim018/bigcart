//
//  catalogProductExtention.swift
//  bigcart
//
//  Created by Reham Ayman on 20/03/2024.
//

import UIKit


extension CatalogProduct   {

    // --- proccess to handle the new sellers popup ----
    


    func addAsellerAction (index : Int) {
        // 1 change the option value
        // 2 main add to cart action
        // 3 return the option value to the on appear when the user dismiss the sheet
        // self.SelectSellerTag  ==  textfield .tag
        
        
        // step 1
        let tag = self.SelectSellerTag - 7000
        let dict = selectArr[tag]
        if (dict?.count)! > 0{
            selectID[tag] = dict![index]["product_option_value_id"].stringValue
        }
       
        
        // step 2
        self.addToCartAction(UIButton())
        
        
        // step 3
        
        selectID[tag] = dict![0]["product_option_value_id"].stringValue
        
    }

    func addToCartActionContent(sellerId: String?) {
        
        var isValid = 0;
        var errorMessage:String = "pleaseselect".localized+" "
        optionDictionary = [String:AnyObject]()
        for i in 0..<self.catalogProductViewModel.getOption.count {
            let dict = JSON(self.catalogProductViewModel.getOption[i]);
            
            if dict["type"].stringValue == "radio" {
                if radioId[i] == "" && dict["required"].intValue == 1 {
                    isValid = 1;
                    errorMessage = errorMessage+dict["name"].stringValue
                    break
                }else{
                    optionDictionary[dict["product_option_id"].stringValue] = radioId[i] as AnyObject
                }
            } else if dict["type"].stringValue == "checkbox" {
                let checkBoxArry:NSMutableArray = []
                let productOptionArray : JSON = JSON(dict["product_option_value"].arrayObject!)
                let  checkBoxView = self.optionView.viewWithTag(8000 + i);
                for j in 0..<productOptionArray.count {
                    let switchValue = checkBoxView?.viewWithTag(j) as! UISwitch
                    if switchValue.isOn{
                        checkBoxArry.add(productOptionArray[j]["product_option_value_id"].stringValue)
                    }
                }
                if checkBoxArry.count == 0 && dict["required"].intValue == 1 {
                    isValid = 1;
                    errorMessage = errorMessage+dict["name"].stringValue
                    break
                }else{
                    optionDictionary[dict["product_option_id"].stringValue] = checkBoxArry
                }
            } else if dict["type"].stringValue == "text" {
                let textField:UITextField = self.optionView.viewWithTag(9000) as! UITextField
                if textField.text == "" && dict["required"].intValue == 1 {
                    isValid = 1;
                    errorMessage = dict["name"].stringValue+" "+"required".localized
                    break
                }else{
                    optionDictionary[dict["product_option_id"].stringValue] = textField.text as AnyObject
                }
            } else if dict["type"].stringValue == "date" {
                let textField:UITextField = self.optionView.viewWithTag(1000) as! UITextField
                if textField.text == "" && dict["required"].intValue == 1 {
                    isValid = 1;
                    errorMessage = dict["name"].stringValue+" "+"required".localized
                    break
                }else{
                    optionDictionary[dict["product_option_id"].stringValue] = textField.text as AnyObject
                }
            } else if dict["type"].stringValue == "time" {
                let textField:UITextField = self.optionView.viewWithTag(2000) as! UITextField
                if textField.text == "" && dict["required"].intValue == 1 {
                    isValid = 1;
                    errorMessage = dict["name"].stringValue+" "+"required".localized
                    break
                }else{
                    optionDictionary[dict["product_option_id"].stringValue] = textField.text as AnyObject
                }
                
            } else if dict["type"].stringValue == "datetime" {
                let textField:UITextField = self.optionView.viewWithTag(3000) as! UITextField
                if textField.text == "" && dict["required"].intValue == 1 {
                    isValid = 1;
                    errorMessage = dict["name"].stringValue+" "+"required".localized
                    break
                }else{
                    optionDictionary[dict["product_option_id"].stringValue] = textField.text as AnyObject
                }
            } else if dict["type"].stringValue == "textarea" {
                let textField:UITextView = self.optionView.viewWithTag(10000) as! UITextView
                if textField.text == "" && dict["required"].intValue == 1 {
                    isValid = 1;
                    errorMessage = dict["name"].stringValue+" "+"required".localized
                    break
                }else{
                    optionDictionary[dict["product_option_id"].stringValue] = textField.text as AnyObject
                }
                
            } else if dict["type"].stringValue == "select" {
                let textField:UITextField = self.optionView.viewWithTag(7000 + i) as! UITextField
                if textField.text == "" && dict["required"].intValue == 1 {
                    isValid = 1;
                    errorMessage = errorMessage+dict["name"].stringValue
                    break
                }else{///
                    if let seller = sellerId {
                        let product_option = dict["product_option_value"].arrayValue
                        for obj in product_option {
                            if obj["seller_id"].stringValue == seller {
                                optionDictionary[dict["product_option_id"].stringValue] = selectID[i] as AnyObject;
                                break
                            }
                        }
                    }
                    optionDictionary[dict["product_option_id"].stringValue] = selectID[i] as AnyObject;
                }
            } else if dict["type"].stringValue == "file" {
                if fileCodeValue == "" && dict["required"].intValue == 1 {
                    isValid = 1
                    errorMessage = errorMessage+dict["name"].stringValue
                    break
                }else{
                    optionDictionary[dict["product_option_id"].stringValue] = self.fileCodeValue as AnyObject
                }
            }
        }
#if HYPERLOCAL
        if let status = UserDefaults.standard.value(forKey: "hyperlocal_status") as? Bool,
           status,
           let time_slot = self.catalogProductViewModel.time_slots,
           time_slot.wk_hyperlocal_addon_status,
           deliveryID == -1 {
            isValid = 1
            errorMessage = errorMessage + "Delivery Slots".localized
        }
#endif
        if isValid == 1 {
            NetworkManager.sharedInstance.showErrorSnackBar(msg: errorMessage)
            goToBagFlag = false;
        } else {
            whichApiToProcess = "addtocart"
            self.callingHttppApi()
        }
    }
}
