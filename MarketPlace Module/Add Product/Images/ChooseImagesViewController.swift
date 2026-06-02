//
//  ChooseImagesViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 05/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit
import Alamofire

class ChooseImagesViewController: UIViewController {
    
    @IBOutlet weak var cameraView: UIView!
    @IBOutlet weak var galleryView: UIView!
    
    @IBOutlet weak var cameraImgView: UIImageView!
    @IBOutlet weak var galleryImgView: UIImageView!
    
    @IBOutlet weak var cameraLbl: UILabel!
    @IBOutlet weak var galleryLbl: UILabel!
    
    var imagesDataModel : ImagesDataModel!
    var index : Int = 0
    let defaults = UserDefaults.standard
    
    var callBack: ((Bool)-> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setlayout()
        
        let cameraGesture = UITapGestureRecognizer(target: self, action: #selector(openCamera))
        let galleryGesture = UITapGestureRecognizer(target: self, action: #selector(openGallery))
        
        cameraView.addGestureRecognizer(cameraGesture)
        galleryView.addGestureRecognizer(galleryGesture)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        if imagesDataModel.product_images.count > index && callBack != nil {
             callBack!(imagesDataModel.product_images[index].image == "")
        }
    }
    
    func setlayout()    {
        cameraView.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.BACKGROUND_CELL, defaultColor: Colors.ACCENT_COLOR)
        galleryView.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.BACKGROUND_CELL, defaultColor: Colors.ACCENT_COLOR)
        
        cameraLbl.text = "camera".localised
        galleryLbl.text = "gallery".localised
    }
}

//MARK:- Image Picker
extension ChooseImagesViewController: UIImagePickerControllerDelegate,UINavigationControllerDelegate    {
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]){
        if let image = info[.originalImage] as? UIImage {
            let imageData = image.jpegData(compressionQuality: 0.5)
            self.uplaodImages(data: imageData!)
        }
        picker.dismiss(animated: true, completion: nil);
    }
    
    //MARK:- UITapGetsure
    @objc func openCamera()   {
        let imagePicker = UIImagePickerController()
        imagePicker.delegate = self
        imagePicker.sourceType = UIImagePickerController.SourceType.camera;
        imagePicker.allowsEditing = false
        self.present(imagePicker, animated: true, completion: nil)
    }
    
    @objc func openGallery()   {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.allowsEditing = true
        picker.sourceType = .photoLibrary
        self.present(picker, animated: true, completion: {  })
    }
    
    func uplaodImages(data:Data) {
        DispatchQueue.main.async {
            NetworkManager.sharedInstance.showLoader()
            let UploadUrl:String = HOST_NAME + "marketplace/upload"
            let tmpImgName = "tmp\(self.randomInt()).jpeg"
            
            Alamofire.upload( multipartFormData:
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
                                switch response.result {
                                case .success(let value):
                                    NetworkManager.sharedInstance.dismissLoader()
                                    let error = (value as! NSDictionary).object(forKey: "error") as? Int
                                    if error == 1 {
                                        if let warning = (value as! NSDictionary).object(forKey: "message") as? String {
                                            NetworkManager.sharedInstance.showWarningSnackBar(msg: warning)
                                        }
                                    } else {
                                        if let success = (value as! NSDictionary).object(forKey: "success") as? String {
                                            NetworkManager.sharedInstance.showSuccessSnackBar(msg: success)
                                        }
                                        let productImg = ProductImageDataModel()
                                        if self.imagesDataModel.product_images.last?.image == "" {
                                            self.imagesDataModel.product_images.removeLast()
                                        }
                                        self.imagesDataModel.product_images.append(productImg)
                                        self.imagesDataModel.product_images[self.index].image_data = data
                                        self.imagesDataModel.product_images[self.index].image = tmpImgName
                                        self.imagesDataModel.product_images[self.index].thumb = ""
                                        self.navigationController?.popViewController(animated: true)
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
