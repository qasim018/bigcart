//
//  SellerDescriptionViewController.swift
//  OpenCartMpV3
//
//  Created by kunal on 08/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SellerDescriptionViewController: UIViewController,UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var descriptionTableView: UITableView!
    var descriptionMessage:String = ""
    var heading:String = ""
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        descriptionTableView.register(UINib(nibName: "AddressesTableViewCell", bundle: nil), forCellReuseIdentifier: "AddressesTableViewCell")
        descriptionTableView.rowHeight = UITableView.automaticDimension
        self.descriptionTableView.estimatedRowHeight = 50
        descriptionTableView.separatorColor = UIColor.clear
        descriptionTableView.delegate = self
        descriptionTableView.dataSource = self
        self.navigationItem.title = heading
    }
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return 1;
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        return 1;
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
        cell.addressLabel.text = descriptionMessage
        return cell
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return heading
    }
}
