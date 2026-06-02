//
//  ImagesViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 05/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class ImagesViewController: UIViewController {
    
    @IBOutlet weak var imagesListTblView: UITableView!
    @IBOutlet weak var addBtn: UIButton!
    @IBOutlet weak var saveContinueBtn: UIButton!
    var productId : String = "" 
    var imagesViewModelObj = ImagesViewModel()
    var apiname : ApiName = .getDiscountForm
    var defaults = UserDefaults.standard
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "images".localised
        
        setNavigationLayoutItems()
        
        addBtn.setTitle("add".localised, for: .normal)
        addBtn.applyCorner()
        
        saveContinueBtn.setTitle("saveandcontinue".localised, for: .normal)
        saveContinueBtn.applyCorner()
        
        imagesListTblView.register(ImagesListTableViewCell.nib, forCellReuseIdentifier: ImagesListTableViewCell.identifier)
        
        imagesListTblView.rowHeight = UITableView.automaticDimension
        imagesListTblView.estimatedRowHeight = 200
        
        imagesListTblView.delegate = imagesViewModelObj
        imagesListTblView.dataSource = imagesViewModelObj
        
        imagesViewModelObj.delegate = self
        
        apiname = .getImagesForm
        callingHttppApi()
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.imagesListTblView.reloadData()
    }
    
    //MARK:- setNavigationLayoutItems
    func setNavigationLayoutItems() {
        let save = UIButton.init(type: .custom)
        save.setImage(#imageLiteral(resourceName: "ic_check"), for: UIControl.State.normal)
        save.addTarget(self, action:#selector(saveBtnClicked(_:)), for:.touchUpInside)
        save.frame = CGRect.init(x: 0, y: 0, width: 30, height: 30)
        let barButton = UIBarButtonItem.init(customView: save)
        
        self.navigationItem.rightBarButtonItems = [barButton]
    }
    
    //MARK:- @IBAction
    @IBAction func addBtnClicked(_ sender: UIButton)    {
        
        let productImg = ProductImageDataModel()
        imagesViewModelObj.imagesDataModel.product_images.append(productImg)
        
        let storyboard = UIStoryboard(name: "AddProduct", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "ChooseImagesViewController") as! ChooseImagesViewController
        vc.imagesDataModel = imagesViewModelObj.imagesDataModel
        vc.index = imagesViewModelObj.imagesDataModel.product_images.count - 1
        vc.callBack = { flag in
            if flag {
                self.imagesViewModelObj.imagesDataModel.product_images.removeLast()
                self.imagesListTblView.reloadData()
            }
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func saveAndContinueBtnClicked(_ sender: UIButton)    {
        saveBtnClicked(sender)
    }
    
    @IBAction func saveBtnClicked(_ sender: UIButton)    {
        apiname = .setImagesForm
        callingHttppApi()
    }
}

//MARK:- API Call
extension ImagesViewController {
    
    func loginRequest(){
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
        NetworkManager.sharedInstance.callingHttpRequest(
            params:loginRequest,
            apiname:"common/apiLogin",
            cuurentView: self )
        { val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                self.defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                self.defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                self.defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                self.defaults.synchronize();
                self.callingHttppApi()
            }else if val == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest()
            }
        }
    }
    
    func callingHttppApi() {
        self.view.endEditing(true)
        self.view.isUserInteractionEnabled = false
        NetworkManager.sharedInstance.showLoader()
        
        switch apiname {
        case .setImagesForm :
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["function"] = "images"
            requstParams["product_image"] = getProductImageData()
            requstParams["product_id"] = productId
            
            NetworkManager.sharedInstance.callingHttpRequest(
                params:requstParams,
                apiname:"marketplace/setProductData",
                cuurentView: self )
            { success,responseObject in
                if success == 1 {
                    self.view.isUserInteractionEnabled = true
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool
                        if fault{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    } else {
                        let resultDict : JSON = JSON(responseObject!)
                        if resultDict["error"].number == 1{
                            NetworkManager.sharedInstance.dismissLoader()
                            NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                        } else {
                            NetworkManager.sharedInstance.dismissLoader()
                            self.navigationController?.popViewController(animated: true)
                        }
                    }
                }else if success == 2{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        case .getImagesForm:
            let sessionId = self.defaults.object(forKey:"wk_token")
            var requstParams = [String:Any]()
            requstParams["wk_token"] = sessionId
            requstParams["width"] = String(format:"%f", SCREEN_WIDTH * UIScreen.main.scale)
            requstParams["function"] = "images"
            requstParams["product_id"] = productId
            
            NetworkManager.sharedInstance.callingHttpRequest(
                params:requstParams,
                apiname:"marketplace/getProductData",
                cuurentView: self )
            { success,responseObject in
                if success == 1 {
                    self.view.isUserInteractionEnabled = true
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool
                        if fault {
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.callingHttppApi()
                            }
                        }
                    } else {
                        let resultDict : JSON = JSON(responseObject!)
                        if resultDict["error"].number == 1{
                            NetworkManager.sharedInstance.dismissLoader()
                            NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                        } else {
                            NetworkManager.sharedInstance.dismissLoader()
                            
                            self.imagesViewModelObj.getValue(jsonData: resultDict, completion: { [weak self] (data: Bool) in
                                if data {
                                    self?.imagesListTblView.reloadData()
                                }
                            })
                        }
                    }
                }else if success == 2{
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    self.callingHttppApi()
                }
            }
        default:
            print("")
        }
    }
    
    func getProductImageData() -> String {
        var product_image = [Any]()
        
        for i in imagesViewModelObj.imagesDataModel.product_images    {
            var data = [String: String]()
            data["image"] = i.image
            data["sort_order"] = "1"
            product_image.append(data)
        }
        do {
            let jsonSortData =  try JSONSerialization.data(withJSONObject: product_image, options: .prettyPrinted)
            let jsonSortString:String = NSString(data: jsonSortData, encoding: String.Encoding.utf8.rawValue)! as String
            return jsonSortString
        }
        catch {
            print(error.localizedDescription)
        }
        return ""
    }
}

//MARK:- Custom Delegates
extension ImagesViewController: MoveController {
    
    func moveController(id: String, name: String, dict: [String : Any], jsonData: JSON, index: Int, controller: AllControllers) {
        
        if controller == .deleteImagePopUp  {
            let AC = UIAlertController(title: "delete".localised, message: "areyousureyouwanttodeletetheimage".localised, preferredStyle: .alert)
            let okBtn = UIAlertAction(title: "ok".localised, style: .default, handler: {(_ action: UIAlertAction) -> Void in
                self.imagesViewModelObj.imagesDataModel.product_images.remove(at: index)
                self.imagesListTblView.reloadData()
            })
            let cancelBtn = UIAlertAction(title: "cancel".localised, style: .cancel, handler: nil)
            AC.addAction(cancelBtn)
            AC.addAction(okBtn)
            self.present(AC, animated: true, completion: nil)
        }else if controller == .chooseImagesViewController    {
            let storyboard = UIStoryboard(name: "AddProduct", bundle: nil)
            let vc = storyboard.instantiateViewController(withIdentifier: "ChooseImagesViewController") as! ChooseImagesViewController
            vc.imagesDataModel = imagesViewModelObj.imagesDataModel
            vc.index = index
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}
