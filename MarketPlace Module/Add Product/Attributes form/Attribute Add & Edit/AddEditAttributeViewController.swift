//
//  AddEditAttributeViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 03/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class AddEditAttributeViewController: UIViewController {
    
    @IBOutlet weak var addEditAttributeTblView: UITableView!
    var addEditViewModel = AddEditViewModel()
    var attributeDataModel : AttributeModel!
    var index : Int = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "attributes".localised
        
        setNavigationLayoutItems()
        
        addEditAttributeTblView.register(FieldCell.nib, forCellReuseIdentifier: FieldCell.identifier)
        addEditAttributeTblView.register(LanguageTableViewCell.nib, forCellReuseIdentifier: LanguageTableViewCell.identifier)
        
        addEditAttributeTblView.rowHeight = UITableView.automaticDimension
        addEditAttributeTblView.estimatedRowHeight = 200
        
        addEditAttributeTblView.delegate = addEditViewModel
        addEditAttributeTblView.dataSource = addEditViewModel
        
        addEditViewModel.attributeDataModel = self.attributeDataModel
        addEditViewModel.addEditVC = self
        addEditViewModel.index = index
        
        addEditViewModel.delegate = self
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        if    attributeDataModel.product_attributes.count > 0 {
            if self.attributeDataModel.product_attributes[index].name == "" {
                attributeDataModel.product_attributes.remove(at: index)
            }
        }
    }
    
    //MARK:- setNavigationLayoutItems
    func setNavigationLayoutItems() {
        let delete = UIButton.init(type: .custom)
        delete.setImage(#imageLiteral(resourceName: "ic_delete"), for: UIControl.State.normal)
        delete.addTarget(self, action:#selector(deleteBtnClicked(_:)), for:.touchUpInside)
        delete.frame = CGRect.init(x: 0, y: 0, width: 30, height: 30) //CGRectMake(0, 0, 30, 30)
        let barButton1 = UIBarButtonItem.init(customView: delete)
        
        let save = UIButton.init(type: .custom)
        save.setImage(#imageLiteral(resourceName: "ic_check"), for: UIControl.State.normal)
        save.addTarget(self, action:#selector(saveBtnClicked(_:)), for:.touchUpInside)
        save.frame = CGRect.init(x: 0, y: 0, width: 30, height: 30)
        let barButton2 = UIBarButtonItem.init(customView: save)
        
        self.navigationItem.rightBarButtonItems = [barButton2, barButton1]
    }
    
    @objc func deleteBtnClicked(_ sender: UIButton)   {
        attributeDataModel.product_attributes.remove(at: index)
        self.navigationController?.popViewController(animated: true)
    }
    
    @objc func saveBtnClicked(_ sender: UIButton)   {
        var flag = false
        if self.attributeDataModel.product_attributes[index].name != "" {
            self.attributeDataModel.product_attributes[index].product_attribute_description.forEach {
                if $0.text == "" {
                    NetworkManager.sharedInstance.showWarningSnackBar(msg: "Please fill the empty field.")
                    flag = true
                    return
                }
            }
        }
        if !flag {
            self.navigationController?.popViewController(animated: true)
        }
    }
}

//MARK:- Custom Delegates
extension AddEditAttributeViewController: MoveController {
    func moveController(id: String, name: String, dict: [String : Any], jsonData: JSON, index: Int, controller: AllControllers) {
        
    }
}
