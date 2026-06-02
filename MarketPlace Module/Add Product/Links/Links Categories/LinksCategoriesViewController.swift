//
//  LinksCategoriesViewController.swift
//  Pickandgoshopping
//
//  Created by himanshu on 09/10/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

protocol SaveCategories {
    func saveCategoriesIDs(categoryId: [ProductCategoriesData])
}

class LinksCategoriesViewController: UIViewController {
    
    @IBOutlet weak var tblView: UITableView!
    var apiname : ApiName = .getLinksCategory
    var linksCategoriesData = [Any]()
    var selectedArr = [Bool]()
    var category_id : String = ""
    var selectedIds = [ProductCategoriesData]()
    var delegate : SaveCategories?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        let save = UIBarButtonItem(title: "saveproduct".localised, style: .plain, target: self, action: #selector(saveCategories(_:)))
        navigationItem.rightBarButtonItems = [save]
        
        tblView.rowHeight = UITableView.automaticDimension
        tblView.estimatedRowHeight = 200
        tblView.register(LinksCategoryCell.nib, forCellReuseIdentifier: LinksCategoryCell.identifier)
        
        self.title = "choosecategory".localised
        
        fetchResultsFromApi(category_id: category_id)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(true)
        navigationItem.backBarButtonItem = UIBarButtonItem(title: " ", style: .plain, target: nil, action: nil)
    }
    
    func checkCategoryIdExists(){
        for i in 0..<selectedIds.count{
            for j in 0..<linksCategoriesData.count{
                if (linksCategoriesData[j] as! [String : Any])["category_id"] as? String == selectedIds[i].category_id  {
                    selectedArr[j] = true
                }
            }
        }
        
        self.tblView.reloadData()
    }
    
    //save categories data
    @IBAction func saveCategories(_ sender: UIButton) {
        delegate?.saveCategoriesIDs(categoryId: selectedIds)
        
        for controller in self.navigationController!.viewControllers as Array {
            if controller.isKind(of: LinksViewController.self) {
                self.navigationController!.popToViewController(controller, animated: true)
                break
            }
        }
    }
}

extension LinksCategoriesViewController: UITableViewDelegate, UITableViewDataSource    {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return linksCategoriesData.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: LinksCategoryCell.identifier, for: indexPath) as! LinksCategoryCell
        cell.sideBtn.tag = indexPath.row
        cell.name.text = (linksCategoriesData[indexPath.row] as! [String : Any])["name"] as? String
        cell.item = (linksCategoriesData[indexPath.row] as! [String : Any])["count"] as? Int
        cell.selectionVal = (selectedArr[indexPath.row],(linksCategoriesData[indexPath.row] as! [String : Any])["count"] as? Int) as? (Bool, Int)
        
        cell.selectionStyle = .none
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if (linksCategoriesData[indexPath.row] as! [String : Any])["count"] as? Int == 0    {
            if selectedArr[indexPath.row] == true   {
                var indx = [Int]()
                for i in 0..<selectedIds.count  {
                    if selectedIds[i].category_id == (linksCategoriesData[indexPath.row] as! [String : Any])["category_id"] as? String {
                        indx.append(i)
                    }
                }
                if !indx.isEmpty {
                    for i in indx {
                        selectedIds.remove(at: i)
                    }
                }
            }else{
                var productCategoriesData = ProductCategoriesData()
                productCategoriesData.category_id = (linksCategoriesData[indexPath.row] as! [String : Any])["category_id"] as? String ?? "0"
                productCategoriesData.name = (linksCategoriesData[indexPath.row] as! [String : Any])["name"] as? String ?? ""
                
                selectedIds.append(productCategoriesData)
            }
            selectedArr[indexPath.row] = !selectedArr[indexPath.row]
            tblView.reloadData()
        }else{
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "LinksCategoriesViewController") as! LinksCategoriesViewController
            vc.category_id = (linksCategoriesData[indexPath.row] as! [String : Any])["category_id"] as? String ?? "0"
            vc.selectedIds = selectedIds
            vc.delegate = self
            self.navigationController?.pushViewController(vc, animated: false)
        }
    }
}

//MARK:- API Call
extension LinksCategoriesViewController {
    
    //this function is fetching the json from URL
    func fetchResultsFromApi(category_id:String) {
        self.view.isUserInteractionEnabled = false
        var url : URL!
        
        //creating a NSURL
        if apiname == .getLinksCategory   {
            url = URL(string: BASE_DOMAIN + "account/customerpartner/addproduct/getcategories&category_id=\(category_id)")
        }
        NetworkManager.sharedInstance.showLoader()
        //fetching the data from the url
        URLSession.shared.dataTask(with: (url)!, completionHandler: {(data, response, error) -> Void in
            
            if let jsonObj = try? JSONSerialization.jsonObject(with: data!, options: .allowFragments) as? [String: Any] {
                
                OperationQueue.main.addOperation {
                    self.view.isUserInteractionEnabled = true
                    NetworkManager.sharedInstance.dismissLoader()
                    if ((jsonObj["categories"] as! [Any]).count > 0) {
                        let categoriesJson = (jsonObj["categories"] as! [Any])
                        
                        for i in 0..<categoriesJson.count   {
                            self.linksCategoriesData.append(categoriesJson[i])
                        }
                        
                        for _ in self.linksCategoriesData  {
                            self.selectedArr.append(false)
                        }
                        
                        self.checkCategoryIdExists()
                        
                        self.tblView.reloadData()
                    } else {
                        NetworkManager.sharedInstance.showErrorSnackBar(msg: "nocategoriesfound".localised)
                    }
                }
            }
        }).resume()
    }
}

extension LinksCategoriesViewController : SaveCategories  {
    func saveCategoriesIDs(categoryId: [ProductCategoriesData]) {
        delegate?.saveCategoriesIDs(categoryId: categoryId)
    }
}
