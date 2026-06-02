//
//  FilterController.swift
//  Abdullah
//
//  Created by kunal on 19/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//
import UIKit

class FilterController: UIViewController {
    //MARK:- Outlets
    @IBOutlet weak var filterTableView: UITableView!
    @IBOutlet var dismissButton: UIButton!
    @IBOutlet weak var filterheading: UILabel!
    @IBOutlet var clearButton: UIButton!
    @IBOutlet var applyButton: UIButton!
    @IBOutlet weak var navigationView: UIView!
    
    //MARK:- Properties
    var selectedFilterIDs = Set<String>()
    var selectedFilterDataCallBack: ((Set<String>) -> Void)?
    var filterData = [FilterData]()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        view.isOpaque = false
        if #available(iOS 13.0, *) {
            view.backgroundColor = UIColor.secondarySystemBackground.withAlphaComponent(0.8)
        } else {
            view.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        }
        
        navigationView.backgroundColor = Colors.PRIMARY_COLOR

        clearButton.setTitle("reset".localized, for: .normal)
        clearButton.applyCorner()
        
        applyButton.setTitle("apply".localized, for: .normal)
        applyButton.applyCorner()
        
        
        dismissButton.layer.cornerRadius = 15
        dismissButton.backgroundColor = .clear
        dismissButton.tintColor = Colors.ACCENT_COLOR
        
        filterheading.text = NetworkManager.sharedInstance.language(key: "filter")
        
        filterTableView.separatorStyle = .none
        filterTableView.register(UINib(nibName: "FilterTableViewCell", bundle: nil), forCellReuseIdentifier: "FilterTableViewCell")
        filterTableView.delegate = self
        filterTableView.dataSource = self
        filterTableView.reloadData()
    }
    
    //MARK:- IBActions
    @IBAction func dismissController(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func clearClick(_ sender: UIButton) {
        selectedFilterIDs.removeAll()
        self.filterTableView.reloadData()
    }
    
    @IBAction func applyClick(_ sender: UIButton) {
        dismiss(animated: true, completion: nil)
        selectedFilterDataCallBack!(selectedFilterIDs)
    }
    
}

//MARK:- TableView Methods
extension FilterController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return filterData.count
    }
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return filterData[section].filterAttriData.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FilterTableViewCell", for: indexPath) as! FilterTableViewCell
        cell.name.text = filterData[indexPath.section].filterAttriData[indexPath.row].name
        cell.mainView.tag = indexPath.section
        cell.switchButton.tag = indexPath.row
        cell.switchButton.isOn = selectedFilterIDs.contains(filterData[indexPath.section].filterAttriData[indexPath.row].filter_ID)
        cell.switchButton.addTarget(self, action:#selector(self.switchButtonClick), for: .valueChanged)
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return filterData[section].name
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60;
    }
    
    @objc func switchButtonClick(_ sender: UISwitch) {
        let id = filterData[(sender.superview?.tag)!].filterAttriData[sender.tag].filter_ID
        if sender.isOn{
            if selectedFilterIDs.contains(id) == false{
                selectedFilterIDs.insert(id)
            }
        }else{
            if selectedFilterIDs.contains(id) == true{
                selectedFilterIDs.remove(id)
            }
        }
    }
}
