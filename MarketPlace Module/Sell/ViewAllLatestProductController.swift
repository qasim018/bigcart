//
/**
 @Category Webkul
 @author Webkul <support@webkul.com>
 FileName: ViewAllLatestProductController.swift
 Copyright (c) Webkul Software Private Limited (https://webkul.com)
 @license   https://store.webkul.com/license.html
 */
import UIKit

class ViewAllLatestProductController: UIViewController {
    
    @IBOutlet var tableView: UITableView!
    
    var pageNumber:Int = 1
    var loadPageRequestFlag:Bool = true;
    var indexPathValue:IndexPath!
    var viewAllLatestProductViewModel:ViewAllLatestProductViewModel!
    
    lazy var emptyView: EmptyNewAddressView = {
        let view = EmptyNewAddressView(frame: self.tableView.frame);
        view.emptyImages.image = UIImage(named: "empty_category")!
        view.labelMessage.text = "noproduct".localized
        view.addressButton.isHidden = true
        return view
    }()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = "latestproducts".localized
        tableView.register(UINib(nibName: "LatestProductsTableViewCell", bundle: nil), forCellReuseIdentifier: "latestProductCell")
        tableView.rowHeight = UITableView.automaticDimension
        self.tableView.estimatedRowHeight = 50
        tableView.separatorColor = UIColor.clear
        self.callingHttppApi()
    }
    
    //MARK:- API Call
    func callingHttppApi(){
        
        if self.pageNumber == 1{
            self.view.isUserInteractionEnabled = false
            NetworkManager.sharedInstance.showLoader(lotti: false  )
        }
        let sessionId = defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["page"] = "\(self.pageNumber)"
        requstParams["limit"] = "10";
        requstParams["width"] = SCREEN_WIDTH
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"marketplace/getLatestProducts", cuurentView: self){success,responseObject in
            if success == 1 {
                self.view.isUserInteractionEnabled = true
                NetworkManager.sharedInstance.dismissLoader()
                let dict = JSON(responseObject as! NSDictionary)
                if let errorKey = dict["fault"].bool,
                   errorKey {
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                } else {
                    if dict["error"].intValue == 1 {
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:dict["message"].stringValue)
                    } else {
                        if self.pageNumber == 1 {
                            self.viewAllLatestProductViewModel = ViewAllLatestProductViewModel(data:dict)
                            self.tableView.delegate = self
                            self.tableView.dataSource = self
                        } else {
                            self.viewAllLatestProductViewModel.setNewLatestProduct(data: dict)
                        }
                        self.loadPageRequestFlag = true
                        self.tableView.reloadData()
                        
                    }
                    
                }
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
            }
        }
    }
}

//MARK:- TableView Methods
extension ViewAllLatestProductController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        tableView.backgroundView = viewAllLatestProductViewModel.latestProduct.isEmpty ? emptyView : nil
        return viewAllLatestProductViewModel.latestProduct.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell:LatestProductsTableViewCell = tableView.dequeueReusableCell(withIdentifier: "latestProductCell") as! LatestProductsTableViewCell
        
        cell.productNameLbl.text = self.viewAllLatestProductViewModel.latestProduct[indexPath.row].productName
        cell.priceLbl.text = self.viewAllLatestProductViewModel.latestProduct[indexPath.row].productprice
        cell.taxLbl.text = "tax".localized+" : " + self.viewAllLatestProductViewModel.latestProduct[indexPath.row].tax
        cell.countryLbl.text = "from".localized+" : " + self.viewAllLatestProductViewModel.latestProduct[indexPath.row].countryName
        cell.sellerNameLbl.text = "seller".localized+" : "+self.viewAllLatestProductViewModel.latestProduct[indexPath.row].sellerName
        cell.sellerImgView.image = UIImage(named: "ic_placeholder")
        cell.productImgView.loadImageFrom(url:self.viewAllLatestProductViewModel.latestProduct[indexPath.row].imageUrl , dominantColor: "fffff")
        cell.sellerImgView.loadImageFrom(url:self.viewAllLatestProductViewModel.latestProduct[indexPath.row].sellerIcon , dominantColor: "fffff")
        
        cell.specialPrice.isHidden = true
        cell.specialPrice.text = ""
        if viewAllLatestProductViewModel.latestProduct[indexPath.row].specialPrice != 0  && viewAllLatestProductViewModel.latestProduct[indexPath.row].specialPrice > 0 {
            cell.specialPrice.isHidden = false;
            cell.priceLbl.text =  viewAllLatestProductViewModel.latestProduct[indexPath.row].formatted_special
            let attributeString = NSMutableAttributedString(string: viewAllLatestProductViewModel.latestProduct[indexPath.row].productprice)
            attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
            cell.specialPrice.attributedText = attributeString
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let vc = UIStoryboard.init(name: "Main", bundle: Bundle.main).instantiateViewController(withIdentifier: "catalogproduct") as? CatalogProduct
        vc?.productImageUrl = self.viewAllLatestProductViewModel.latestProduct[indexPath.row].imageUrl
        vc?.productId = self.viewAllLatestProductViewModel.latestProduct[indexPath.row].productId
        vc?.productName = self.viewAllLatestProductViewModel.latestProduct[indexPath.row].productName
        vc?.productPrice = self.viewAllLatestProductViewModel.latestProduct[indexPath.row].productprice
        self.navigationController?.pushViewController(vc!, animated: true)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let currentCellCount = self.tableView.numberOfRows(inSection: 0)
        for cell: UITableViewCell in self.tableView.visibleCells {
            if let indexPathValue = self.tableView.indexPath(for: cell){
                if indexPathValue.row == self.tableView.numberOfRows(inSection: 0) - 1 {
                    if (self.viewAllLatestProductViewModel.totalCount > currentCellCount) && loadPageRequestFlag{
                        pageNumber += 1
                        loadPageRequestFlag = false
                        callingHttppApi()
                    }
                }
            }
        }
    }
}
