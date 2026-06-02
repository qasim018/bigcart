//
//  AddedFilterVC.swift
//  bigcart
//
//  Created by Reham Ayman on 26/10/2023.
//

import UIKit

class AddedFilterVC: UIViewController  , UITableViewDelegate , UITableViewDataSource {

    
    var selectedItem : Int = 0
    var action: (() -> Void)?
    var selected : Bool = false
    var comeData : [SortCollectionData] = []
    var sortValue:String = ""
    var sortOrder:String = ""
   
    
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet weak var mainView: UIView!
    
    
  
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.initialPresentScreen()
        self.mainView.layer.addBasicShadow(cornerRadius: 20)
        tableview.delegate = self
        tableview.dataSource = self
    }
    
    
    
    
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?)
       {
           let touch = touches.first
           if touch?.view != self.mainView
           { self.dismiss(animated: true, completion: nil) }
       }
    
    //MARK: - action
    
    @IBAction func dismisssheet(_ sender: UIButton) {
        self.dismiss(animated: true )
    }
    @IBAction func confirm(_ sender: UIButton) {
        
        print("hello i catch index \(selectedItem)")
        
        
        self.action?()
       
        self.dismiss(animated: true )
        
    }
    
    
    @IBAction func cancel(_ sender: UIButton) {
        
        
        
        self.dismiss(animated: true )
    }
    
    
    
    //MARK: - TABLE VIEW METHODS
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.comeData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "addedFilterCell", for: indexPath) as! addedFilterCell
        let item = self.comeData[indexPath.row]
        cell.filterName.text  = item.label
        
        
       
        
  
    return cell
        
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.selectedItem = indexPath.row

    }
    
    
    
    

}
