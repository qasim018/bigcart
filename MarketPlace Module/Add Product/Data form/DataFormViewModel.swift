//
//  DataFormViewModel.swift
//  Pickandgoshopping
//
//  Created by himanshu on 31/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import Foundation
import UIKit
import ActionSheetPicker_3_0
import Alamofire

class DataFormViewModel : NSObject {
    
    //MARK:- Properties
    var delegate: MoveController?
    var dataFormModel : DataFormModel!
    var dataFromVC : DataFormViewController!
    var rowsTitle = ["modelrequired".localized + " *",
                     "sku".localized,
                     "upc".localized,
                     "ean".localized,
                     "jan".localized,
                     "isbn".localized,
                     "mpn".localized,
                     "location".localized,
                     "priceadd".localized,
                     "taxclass".localized,
                     "quantity".localized,
                     "minimumquantity".localized,
                     "subtractstock".localized,
                     "outofstockstatus".localized,
                     "requiresshipping".localized,
                     "image".localized,
                     "dateavailable".localized,
                     "dimensions".localized,
                     "lengthclass".localized,
                     "weight".localized,
                     "weightclass".localized,
                     "sortorder".localized]
    
    func getData(jsonData : JSON, completion : ((_ data: Bool) -> Void))  {
        guard let data = DataFormModel(data: jsonData) else {
            return
        }
        dataFormModel = data
        completion(true)
    }
    
    func isValidRow(index:Int) -> Bool{
        switch index {
        case 1:
            return self.dataFormModel.is_sku
        case 2:
            return self.dataFormModel.is_upc
        case 3:
            return self.dataFormModel.is_ean
        case 4:
            return self.dataFormModel.is_jan
        case 5:
            return self.dataFormModel.is_isbn
        case 6:
            return self.dataFormModel.is_mpn
        case 7:
            return self.dataFormModel.is_location
        case 8:
            return self.dataFormModel.is_price
        case 9:
            return self.dataFormModel.is_tax_class_id
        case 10:
            return self.dataFormModel.is_quantity
        case 11:
            return self.dataFormModel.is_minimum
        case 12:
            return self.dataFormModel.is_subtract
        case 13:
            return self.dataFormModel.is_stock_status_id
        case 14:
            return self.dataFormModel.is_shipping
        case 15:
            return self.dataFormModel.is_image
        case 16:
            return self.dataFormModel.is_date_available
        case 17:
            return (self.dataFormModel.is_length || self.dataFormModel.is_width || self.dataFormModel.is_height)
        case 18:
            return self.dataFormModel.is_length_class_id
        case 19:
            return self.dataFormModel.is_weight
        case 20:
            return self.dataFormModel.is_weight_class_id
        case 21:
            return self.dataFormModel.is_sort_order
        default:
            return true
        }
    }
}

//MARK: - TableView Methods
extension DataFormViewModel : UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if dataFormModel != nil {
            return 22
        }else{
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if isValidRow(index: indexPath.row){
            return UITableView.automaticDimension
        }else{
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if (indexPath.row >= 0 && indexPath.row <= 8) || indexPath.row == 10 || indexPath.row == 11 || indexPath.row == 19 || indexPath.row == 21    {
            let cell = tableView.dequeueReusableCell(withIdentifier: FieldCell.identifier, for: indexPath) as! FieldCell
            
            // TextField Cells
            
            cell.value.label.text = rowsTitle[indexPath.row]
            
            cell.value.tag = indexPath.row
            cell.dataFormModel = dataFormModel
            
            switch indexPath.row {
            case 0:
                cell.value.keyboardType = .asciiCapable
                cell.value.text = dataFormModel.model != "" ? dataFormModel.model : ""
            case 1:
                cell.value.keyboardType = .asciiCapable
                cell.value.text = dataFormModel.sku != "" ? dataFormModel.sku : ""
            case 2:
                cell.value.keyboardType = .asciiCapable
                cell.value.text = dataFormModel.upc != "" ? dataFormModel.upc : ""
            case 3:
                cell.value.keyboardType = .asciiCapable
                cell.value.text = dataFormModel.ean != "" ? dataFormModel.ean : ""
            case 4:
                cell.value.keyboardType = .asciiCapable
                cell.value.text = dataFormModel.jan != "" ? dataFormModel.jan : ""
            case 5:
                cell.value.keyboardType = .asciiCapable
                cell.value.text = dataFormModel.isbn != "" ? dataFormModel.isbn : ""
            case 6:
                cell.value.keyboardType = .asciiCapable
                cell.value.text = dataFormModel.mpn != "" ? dataFormModel.mpn : ""
            case 7:
                cell.value.keyboardType = .asciiCapable
                cell.value.text = dataFormModel.location != "" ? dataFormModel.location : ""
            case 8:
                cell.value.keyboardType = .asciiCapableNumberPad
                cell.value.text = dataFormModel.price != "" ? dataFormModel.price : ""
            case 10:
                cell.value.keyboardType = .asciiCapableNumberPad
                let str : String = String(dataFormModel!.quantity)
                cell.value.text = str != "" ? str : ""
            case 11:
                cell.value.keyboardType = .asciiCapableNumberPad
                let str : String = String(dataFormModel!.minimum)
                cell.value.text = str != "" ? str : ""
            case 19:
                cell.value.keyboardType = .asciiCapableNumberPad
                cell.value.text = dataFormModel.weight != "" ? dataFormModel.weight : ""
            case 21:
                cell.value.keyboardType = .asciiCapableNumberPad
                let str : String = String(dataFormModel!.sort_order)
                cell.value.text = str != "" ? str : ""
            default:
                print("")
            }
            
            cell.selectionStyle = .none
            return cell
            
        }else if indexPath.row == 9 || indexPath.row == 12 || indexPath.row == 13 || indexPath.row == 16 || indexPath.row == 18 || indexPath.row == 20  {
            let cell = tableView.dequeueReusableCell(withIdentifier: SelectionCell.identifier, for: indexPath) as! SelectionCell
            
            // Selection Cell
            
            cell.title.text = rowsTitle[indexPath.row]
            
            cell.selectionButton.addTarget(self, action: #selector(optionBtnClicked(_:)), for: .touchUpInside)
            
            switch indexPath.row {
            case 9:
                cell.selectionButton.setTitle(dataFormModel.tax_class_title, for: .normal)
            case 12:
                cell.selectionButton.isHidden = !dataFormModel.is_subtract
                cell.selectionButton.setTitle(Int(dataFormModel.subtract) == 0 ? "No" : "Yes", for: .normal)
            case 13:
                cell.selectionButton.setTitle(dataFormModel.stock_class_name, for: .normal)
            case 16:
                cell.selectionButton.setTitle(dataFormModel.date_available, for: .normal)
            case 18:
                cell.selectionButton.setTitle(dataFormModel.length_class_title, for: .normal)
            case 20:
                cell.selectionButton.setTitle(dataFormModel.weight_class_title, for: .normal)
            default:
                print("")
            }
            
            cell.selectionStyle = .none
            return cell
        }else if indexPath.row == 14 {
            if !self.dataFormModel.is_shipping {
                return UITableViewCell()
            }
            let cell = tableView.dequeueReusableCell(withIdentifier: RadioCell.identifier, for: indexPath) as! RadioCell
            
            // Radio Cells
            cell.dataFormModel = dataFormModel
            cell.title.text = rowsTitle[indexPath.row]
            cell.title.tag = indexPath.row
            if dataFormModel?.shipping == "" || dataFormModel?.shipping == "0" {
                cell.noBtn.isSelected = true
                cell.yesBtn.isSelected = false
            }else{
                cell.yesBtn.isSelected = true
                cell.noBtn.isSelected = false
            }
            cell.selectionStyle = .none
            return cell
        }else if indexPath.row == 15    {
            // Image Cell
            if !self.dataFormModel.is_image {
                return UITableViewCell()
            }
            
            let cell = tableView.dequeueReusableCell(withIdentifier: UploadImgCell.identifier, for: indexPath) as! UploadImgCell
            cell.title.text = rowsTitle[indexPath.row]
            cell.item = dataFormModel
            cell.uploadImgBtn.addTarget(self, action: #selector(addImgBtnClick(_:)), for: .touchUpInside)
            cell.removeBtn.addTarget(self, action: #selector(removeImgBtnClick(_:)), for: .touchUpInside)
            
            cell.selectionStyle = .none
            return cell
        }else if indexPath.row == 17    {
            // Dimension Cell
            
            let cell = tableView.dequeueReusableCell(withIdentifier: DimensionCell.identifier, for: indexPath) as! DimensionCell
            cell.dataFormModel = dataFormModel
           
            cell.title.text = rowsTitle[indexPath.row]
            cell.item = dataFormModel
            
            cell.selectionStyle = .none
            return cell
        }
        return UITableViewCell()
    }
}

//MARK:- @IBAction
extension DataFormViewModel {
    
    @IBAction func optionBtnClicked(_ sender: UIButton)   {
        
        UIBarButtonItem.appearance().tintColor = UIColor.black
        
        let hitPoint = sender.convert(CGPoint.zero, to: self.dataFromVC.dataTblView)
        let hitIndex = self.dataFromVC.dataTblView.indexPathForRow(at: hitPoint)
        
        var arr : [String] = [String]()
        
        switch hitIndex?.row  {
        case 9:
            
            for i in 0..<dataFormModel.tax_classes.count    {
                arr.append(dataFormModel.tax_classes[i].title)
            }
            
            ActionSheetStringPicker.show(withTitle: "",
                                         rows: arr,
                                         initialSelection: 0,
                                         doneBlock: {
                                            picker, indexes, values in
                                            
                                            self.dataFormModel.tax_class_id = self.dataFormModel.tax_classes[indexes].tax_class_id
                                            self.dataFormModel.tax_class_title = self.dataFormModel.tax_classes[indexes].title
                                            
                                            UIBarButtonItem.appearance().tintColor = UIColor.white
                                            self.dataFromVC.dataTblView.reloadData()
                                            return
            },
                                         cancel: { ActionMultipleStringCancelBlock in
                                            UIBarButtonItem.appearance().tintColor = UIColor.white
                                            return },
                                         origin: sender)
        case 12:
            
            ActionSheetStringPicker.show(withTitle: "",
                                         rows: ["Yes", "No"],
                                         initialSelection: 0,
                                         doneBlock: {
                                            picker, indexes, values in
                                            
                                            let x : Int = (indexes == 0) ? 1 : 0
                                            
                                            self.dataFormModel.subtract = String(x)
                                            
                                            UIBarButtonItem.appearance().tintColor = UIColor.white
                                            self.dataFromVC.dataTblView.reloadData()
                                            return
            },
                                         cancel: { ActionMultipleStringCancelBlock in
                                            UIBarButtonItem.appearance().tintColor = UIColor.white
                                            return },
                                         origin: sender)
        case 13:
            
            for i in 0..<dataFormModel.stock_statuses.count    {
                arr.append(dataFormModel.stock_statuses[i].name)
            }
            
            ActionSheetStringPicker.show(withTitle: "",
                                         rows: arr,
                                         initialSelection: 0,
                                         doneBlock: {
                                            picker, indexes, values in
                                            self.dataFormModel.stock_status_id = self.dataFormModel.stock_statuses[indexes].stock_status_id
                                            self.dataFormModel.stock_class_name = self.dataFormModel.stock_statuses[indexes].name
                                            
                                            UIBarButtonItem.appearance().tintColor = UIColor.white
                                            self.dataFromVC.dataTblView.reloadData()
                                            return
            },
                                         cancel: { ActionMultipleStringCancelBlock in
                                            UIBarButtonItem.appearance().tintColor = UIColor.white
                                            return },
                                         origin: sender)
        case 16:
            
            var datePickerMode = UIDatePicker.Mode.date
            var dateFormat = ""
            
            datePickerMode = .date
            dateFormat = "yyyy-MM-dd"
            
            ActionSheetDatePicker.show(withTitle: "",
                                       datePickerMode: datePickerMode,
                                       selectedDate: Date(),
                                       doneBlock: {
                                        [weak self] _, date, origin in
                                        
                                        if let date = date as? Date {
                                            
                                            let df = DateFormatter()
                                            df.dateFormat = dateFormat
                                            let val = df.string(from: date)
                                            
                                            self?.dataFormModel.date_available = val
                                        }
                                        
                                        UIBarButtonItem.appearance().tintColor = UIColor.white
                                        self?.dataFromVC?.dataTblView.reloadData()
                                        return
                },
                                       cancel: { ActionMultipleStringCancelBlock in
                                        UIBarButtonItem.appearance().tintColor = UIColor.white
                                        return },
                                       origin: sender)  
            
        case 18:
            
            for i in 0..<dataFormModel.length_classes.count    {
                arr.append(dataFormModel.length_classes[i].title)
            }
            
            ActionSheetStringPicker.show(withTitle: "",
                                         rows: arr,
                                         initialSelection: 0,
                                         doneBlock: {
                                            picker, indexes, values in
                                            
                                            self.dataFormModel.length_class_id = self.dataFormModel.length_classes[indexes].length_class_id
                                            self.dataFormModel.length_class_title = self.dataFormModel.length_classes[indexes].title
                                            
                                            UIBarButtonItem.appearance().tintColor = UIColor.white
                                            
                                            self.dataFromVC.dataTblView.reloadData()
                                            return
            },
                                         cancel: { ActionMultipleStringCancelBlock in
                                            UIBarButtonItem.appearance().tintColor = UIColor.white
                                            return },
                                         origin: sender)
        case 20:
            for i in 0..<dataFormModel.weight_classes.count    {
                arr.append(dataFormModel.weight_classes[i].title)
            }
            
            ActionSheetStringPicker.show(withTitle: "",
                                         rows: arr,
                                         initialSelection: 0,
                                         doneBlock: {
                                            picker, indexes, values in
                                            
                                            self.dataFormModel.weight_class_id = self.dataFormModel.weight_classes[indexes].weight_class_id
                                            self.dataFormModel.weight_class_title = self.dataFormModel.weight_classes[indexes].title
                                            
                                            UIBarButtonItem.appearance().tintColor = UIColor.white
                                            
                                            self.dataFromVC.dataTblView.reloadData()
                                            
                                            return
            },
                                         cancel: { ActionMultipleStringCancelBlock in
                                            UIBarButtonItem.appearance().tintColor = UIColor.white
                                            return },
                                         origin: sender)
        default:
            print("")
        }
    }
    
    @IBAction func addImgBtnClick(_ sender: UIButton)   {
        UploadClicked()
    }
    
    //MARK:- Image Upload
    func UploadClicked() {
        
        let alert = UIAlertController(title: NetworkManager.sharedInstance.language(key: "upload"), message: nil, preferredStyle: .actionSheet)
        
        let takeAction = UIAlertAction(title: "takePhoto".localised, style: .default, handler: take)
        let upload = UIAlertAction(title: "uploadFromLibrary".localised, style: .default, handler: uploadImage)
        let CancelAction = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "cancel"), style: .cancel, handler: nil)
        
        alert.addAction(takeAction)
        alert.addAction(upload)
        alert.addAction(CancelAction)
        alert.popoverPresentationController?.sourceView = self.dataFromVC.view
        alert.popoverPresentationController?.sourceRect = CGRect(x:self.dataFromVC.view.bounds.size.width / 2.0, y: self.dataFromVC.view.bounds.size.height / 2.0, width : 1.0, height : 1.0)
        
        self.dataFromVC.present(alert, animated: true, completion: nil)
    }
    
    func take(alertAction: UIAlertAction!) {
        
        UIBarButtonItem.appearance().tintColor = UIColor.black
        
        let picker = UIImagePickerController()
        picker.sourceType = .camera
        picker.allowsEditing = false
        picker.delegate = self
        self.dataFromVC.present(picker, animated: true, completion: nil)
    }
    
    func uploadImage(alertAction: UIAlertAction!) {
        
        UIBarButtonItem.appearance().tintColor = UIColor.black
        
        let picker = UIImagePickerController()
        picker.sourceType = .photoLibrary
        picker.delegate = self
        picker.allowsEditing = false
        self.dataFromVC.present(picker, animated: true, completion: nil)
    }
    
    @IBAction func removeImgBtnClick(_ sender: UIButton)  {
        self.dataFormModel.thumb = ""
        self.dataFormModel.image_data = nil
        
        self.dataFromVC.dataTblView.reloadData()
    }
}

// MARK:- ImagePicker Methods
extension DataFormViewModel: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]){
        if let image = info[.originalImage] as? UIImage {
            
            let orientationFixedImage = image.fixOrientation()
            
            let imageData = orientationFixedImage.jpegData(compressionQuality: 0.5)
            
            self.uplaodImages(data: imageData!)
            
        } else {
            print("Something went wrong")
        }
        UIBarButtonItem.appearance().tintColor = UIColor.black
        self.dataFromVC.navigationController?.dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        UIBarButtonItem.appearance().tintColor = UIColor.black
        self.dataFromVC.dismiss(animated: true, completion: nil)
    }
    
    func uplaodImages(data:Data) {
        DispatchQueue.main.async {
            NetworkManager.sharedInstance.showLoader()
            let UploadUrl:String = HOST_NAME + "marketplace/upload"
            let tmpImgName = "tmp\(self.randomInt()).jpeg"
            Alamofire.upload(multipartFormData:
                { multipartFormData in
                    multipartFormData.append(data, withName: "file", fileName: tmpImgName, mimeType: "image/jpeg")
            },
                             to: UploadUrl,method:HTTPMethod.post,encodingCompletion:
                { encodingResult in
                    switch encodingResult {
                    case .success(let upload, _, _):
                        upload
                            .validate()
                            .responseJSON { response in
                                NetworkManager.sharedInstance.dismissLoader()
                                switch response.result {
                                case .success(let value):
                                    let error = (value as! NSDictionary).object(forKey: "error") as? Int
                                    if error == 1 {
                                        if let warning = (value as! NSDictionary).object(forKey: "message") as? String {
                                            NetworkManager.sharedInstance.showWarningSnackBar(msg: warning)
                                        }
                                    } else {
                                        if let success = (value as! NSDictionary).object(forKey: "success") as? String {
                                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: success)
                                        }
                                        self.dataFormModel.thumb = tmpImgName
                                        self.dataFormModel.image_data = data
                                        self.dataFromVC.dataTblView.reloadData()
                                        print("responseObject: \(value)")
                                    }
                                case .failure(let responseError):
                                    NetworkManager.sharedInstance.dismissLoader()
                                    print("responseError: \(responseError)")
                                }
                        }
                    case .failure(let encodingError):
                        NetworkManager.sharedInstance.dismissLoader()
                        print("encodingError: \(encodingError)")
                    }
            })
        }
    }
    
    //generate random number
    func randomInt(min: Int = 0, max:Int = 9999999) -> Int {
        return min + Int(arc4random_uniform(UInt32(max - min + 1)))
    }
}

extension UIImage {
    func fixOrientation() -> UIImage {
        if self.imageOrientation == UIImage.Orientation.up {
            return self
        }
        UIGraphicsBeginImageContextWithOptions(self.size, false, self.scale)
        self.draw(in: CGRect(x: 0, y: 0, width: self.size.width, height: self.size.height))
        if let normalizedImage: UIImage = UIGraphicsGetImageFromCurrentImageContext() {
            UIGraphicsEndImageContext()
            return normalizedImage
        } else {
            return self
        }
    }
}
