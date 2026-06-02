//
//  AddOptionsDataViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 11/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class AddOptionsDataViewController: UIViewController {
    
    @IBOutlet weak var optionTblView: UITableView!
    @IBOutlet weak var saveNContinueBtn: UIButton!
    @IBOutlet weak var requiredLbl : UILabel!
    @IBOutlet weak var yesBtn : UIButton!
    @IBOutlet weak var noBtn : UIButton!
    @IBOutlet weak var addBarIcon: UIBarButtonItem!
    
    var type : optionType = .select
    var optionsDataModel : OptionsDataModel!
    var index: Int!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if type != .checkbox &&
            type != .select &&
            type != .radio {
            navigationItem.rightBarButtonItems = nil
        }
        saveNContinueBtn.setTitle("add".localised, for: .normal)
        saveNContinueBtn.applyCorner()
        
        optionTblView.rowHeight = UITableView.automaticDimension
        optionTblView.estimatedRowHeight = 200
        optionTblView.register(ChooseTableViewCell.nib, forCellReuseIdentifier: ChooseTableViewCell.identifier)
        optionTblView.register(DateTimeTableViewCell.nib, forCellReuseIdentifier: DateTimeTableViewCell.identifier)
        optionTblView.register(TextTableViewCell.nib, forCellReuseIdentifier: TextTableViewCell.identifier)
        optionTblView.register(TextAreaTableViewCell.nib, forCellReuseIdentifier: TextAreaTableViewCell.identifier)
        optionTblView.delegate = self
        optionTblView.dataSource = self
        if optionsDataModel.product_options[index].required {
            yesBtn.isSelected = true
            noBtn.isSelected = false
        }else{
            yesBtn.isSelected = false
            noBtn.isSelected = true
        }
    }
    
    //MARK:- @IBAction
    @IBAction func yesBtnClicked(_ sender: UIButton)    {
        if !sender.isSelected {
            sender.isSelected = true
            noBtn.isSelected = false
            optionsDataModel.product_options[index].required = true
        }
    }
    
    @IBAction func noBtnClicked(_ sender: UIButton)    {
        if !sender.isSelected {
            sender.isSelected = true
            yesBtn.isSelected = false
            optionsDataModel.product_options[index].required = false
        }
    }
    
    @IBAction func addOption(_ sender: UIButton){
        let productOptionValueData = ProductOptionValueData()
        optionsDataModel.product_options[index].product_option_value.append(productOptionValueData)
        self.optionTblView.reloadData()
        self.optionTblView.scrollToRow(at: IndexPath(row: optionsDataModel.product_options[index].product_option_value.count - 1, section: 0), at: .bottom, animated: true)
    }
    
    @IBAction func saveBtnClicked(_ sender: UIButton) {
        if type == .checkbox ||
            type == .select ||
            type == .radio {
            if optionsDataModel.product_options[index].product_option_value.firstIndex(where: {$0.option_value_id == ""}) != nil{
                NetworkManager.sharedInstance.showErrorSnackBar(msg: "pleasefillalltheoptions".localised)
                return
            }
        } else if type == .date ||
            type == .datetime ||
            type == .time {
            if optionsDataModel.product_options[index].option_value == "" {
                NetworkManager.sharedInstance.showErrorSnackBar(msg: "pleasefillalltheoptions".localised)
                return
            }
        }
        self.navigationController?.popViewController(animated: true)
    }
}

extension AddOptionsDataViewController : RefreshTableView   {
    func refreshTableView() {
        self.optionTblView.reloadData()
    }
}

extension AddOptionsDataViewController: UITableViewDelegate, UITableViewDataSource  {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if type == .date ||
            type == .datetime ||
            type == .time ||
            type == .text ||
            type == .textarea ||
            type == .file {
            return 1
        }
        return optionsDataModel.product_options[index].product_option_value.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if type == .checkbox || type == .radio || type == .select  {
            
            let cell = tableView.dequeueReusableCell(withIdentifier: ChooseTableViewCell.identifier, for: indexPath) as! ChooseTableViewCell
            
            cell.optionValSelection.tag = indexPath.row
            cell.removeBtn.tag = indexPath.row
            cell.index = index
            cell.optionsDataModel = optionsDataModel
            cell.delegate = self
            
            cell.selectionStyle = .none
            return cell
        }else if type == .date || type == .datetime || type == .time  {
            let cell = tableView.dequeueReusableCell(withIdentifier: DateTimeTableViewCell.identifier, for: indexPath) as! DateTimeTableViewCell
            
            cell.optionField.tag = indexPath.row
            cell.index = index
            cell.optionsDataModel = optionsDataModel
            cell.type = type
            
            cell.selectionStyle = .none
            return cell
        }else if type == .text {
            let cell = tableView.dequeueReusableCell(withIdentifier: TextTableViewCell.identifier, for: indexPath) as! TextTableViewCell
            
            cell.optionField.tag = indexPath.row
            cell.index = index
            cell.optionsDataModel = optionsDataModel
            
            cell.selectionStyle = .none
            return cell
        }else if type == .textarea {
            let cell = tableView.dequeueReusableCell(withIdentifier: TextAreaTableViewCell.identifier, for: indexPath) as! TextAreaTableViewCell
            
            cell.optionField.tag = indexPath.row
            cell.index = index
            cell.optionsDataModel = optionsDataModel
            
            cell.selectionStyle = .none
            return cell
        }else if type == .file {
            
        }
        
        return UITableViewCell()
    }
}
