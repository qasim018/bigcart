//
//  SellerReviewViewController.swift
//  OpenCartMpV3
//
//  Created by kunal on 08/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SellerReviewViewController: UIViewController,UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet weak var addReviewButton: UIButton!
    @IBOutlet weak var sellerReviewTableView: UITableView!
    
    var sellerProfileViewModel:SellerProfileViewModel!
    var reviewSignal:Bool = false
    var sellerId:String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        sellerReviewTableView.register(UINib(nibName: "SellerReviewsCell", bundle: nil), forCellReuseIdentifier: "SellerReviewsCell")
        sellerReviewTableView.rowHeight = UITableView.automaticDimension
        sellerReviewTableView.allowsSelection = false
        self.sellerReviewTableView.estimatedRowHeight = 50
        self.navigationItem.title = "reviews".localized
        sellerReviewTableView.separatorColor = UIColor.clear
        sellerReviewTableView.delegate = self
        sellerReviewTableView.dataSource = self
        addReviewButton.layer.cornerRadius = 20
        addReviewButton.layer.masksToBounds = true
        addReviewButton.tintColor = UIColor(userInterfaceStyleDarkColor: Colors.ACCENT_COLOR, defaultColor: Colors.PRIMARY_COLOR)
        addReviewButton.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.PRIMARY_COLOR, defaultColor: Colors.ACCENT_COLOR)
        if defaults.string(forKey: "customer_id") == self.sellerId {
            addReviewButton.isHidden = true
        } else if defaults.string(forKey: "customer_id") == nil {
            addReviewButton.isHidden = true
        } else {
            addReviewButton.isHidden = reviewSignal ? false:true
        }
        
    }
    
    public func numberOfSections(in tableView: UITableView) -> Int{
        return 1;
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if reviewSignal == true{
            if self.sellerProfileViewModel.feedbacksReviewsDataModel.count > 0{
                self.sellerReviewTableView.backgroundView = nil
                return self.sellerProfileViewModel.feedbacksReviewsDataModel.count
            }else{
                
             
                
                let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: tableView.bounds.size.width, height: tableView.bounds.size.height))
                messageLabel.text = "noreviews".localised
                messageLabel.textColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black)
                messageLabel.font = UIFont(name: "URWDINArabic-Regular"  , size: 15)
                messageLabel.numberOfLines = 0;
                messageLabel.textAlignment = .center;
              
                messageLabel.sizeToFit()
                self.sellerReviewTableView.backgroundView = messageLabel;
                return 0
            }
        }else{
            if self.sellerProfileViewModel.productsReviewsDataModel.count > 0{
                self.sellerReviewTableView.backgroundView = nil
                return self.sellerProfileViewModel.productsReviewsDataModel.count
            }else{
                
            
//                let emptyview = EmptyNewAddressView(frame: tableView.frame)
//                emptyview.emptyImages.image = UIImage(named: "empty_category")!
//                emptyview.labelMessage.text = "noproduct".localized
//                emptyview.addressButton.isHidden = true
//                   
//               
                
                
                
                
                let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: tableView.bounds.size.width, height: tableView.bounds.size.height))
                messageLabel.text = "noreviews".localised
                messageLabel.textColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black)
                messageLabel.numberOfLines = 0;
                messageLabel.textAlignment = .center;
                messageLabel.font = UIFont(name: "URWDINArabic-Regular"  , size: 15)
                messageLabel.sizeToFit()
                self.sellerReviewTableView.backgroundView = messageLabel;
                return 0
            }
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell:SellerReviewsCell = tableView.dequeueReusableCell(withIdentifier: "SellerReviewsCell") as! SellerReviewsCell
        
        if reviewSignal == true{
            cell.heading.text = "\("by".localized) \(self.sellerProfileViewModel.feedbacksReviewsDataModel[indexPath.row].nickName)\n\("on".localized) \(self.sellerProfileViewModel.feedbacksReviewsDataModel[indexPath.row].date)"
            cell.message.text = self.sellerProfileViewModel.feedbacksReviewsDataModel[indexPath.row].review
            
            if self.sellerProfileViewModel.feedbacksReviewsDataModel[indexPath.row].review_attributes.count > 0{
                let data = self.sellerProfileViewModel.feedbacksReviewsDataModel[indexPath.row];
                
                if data.review_attributes.count == 1{
                    cell.valueLabel.text = data.review_attributes[0].title
                    cell.valueRating.text = data.review_attributes[0].rating
                    cell.qualityLabel.isHidden = true
                    cell.qualityRating.isHidden = true
                    cell.priceLabel.isHidden = true
                    cell.priceRating.isHidden = true
                    cell.review2View.isHidden = true
                    cell.review3View.isHidden = true
                    
                }else if data.review_attributes.count == 2{
                    cell.valueLabel.text = data.review_attributes[0].title
                    cell.valueRating.text = data.review_attributes[0].rating
                    cell.priceLabel.text = data.review_attributes[1].title
                    cell.priceRating.text = data.review_attributes[1].rating
                    cell.qualityLabel.isHidden = true
                    cell.qualityRating.isHidden = true
                    cell.review3View.isHidden = true
                    
                }else if data.review_attributes.count == 3{
                    cell.valueLabel.text = data.review_attributes[0].title
                    cell.valueRating.text = data.review_attributes[0].rating
                    cell.priceLabel.text = data.review_attributes[1].title
                    cell.priceRating.text = data.review_attributes[1].rating
                    cell.qualityLabel.text = data.review_attributes[2].title
                    cell.qualityRating.text = data.review_attributes[2].rating
                }
                
            }else{
                cell.priceLabel.isHidden = true
                cell.priceRating.isHidden = true
                cell.qualityLabel.isHidden = true
                cell.qualityRating.isHidden = true
                cell.valueLabel.isHidden = true
                cell.valueRating.isHidden = true
                cell.review2View.isHidden = true
                cell.review3View.isHidden = true
                cell.review1View.isHidden = true
            }
        }else{
            cell.valueLabel.isHidden = true;
            cell.priceLabel.isHidden = true;
            cell.review2View.isHidden = true
            cell.review3View.isHidden = true
            cell.priceRating.isHidden = true;
            cell.qualityLabel.isHidden = true;
            cell.qualityRating.isHidden = true;
            cell.valueRating.text = sellerProfileViewModel.productsReviewsDataModel[indexPath.row].rating
            cell.heading.text = "\("by".localized) \(sellerProfileViewModel.productsReviewsDataModel[indexPath.row].author)\n\("on".localized) \(sellerProfileViewModel.productsReviewsDataModel[indexPath.row].date)"
            cell.message.text = sellerProfileViewModel.productsReviewsDataModel[indexPath.row].productName+"\n"+sellerProfileViewModel.productsReviewsDataModel[indexPath.row].message
        }
        return cell
    }
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return ""
    }
    
    
    
    @IBAction func addReviewClick(_ sender: UIButton) {
        let storyboardRef = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboardRef.instantiateViewController(withIdentifier: "SellerWriteReviewViewController") as! SellerWriteReviewViewController
        vc.sellerID = self.sellerId
        let navController = UINavigationController(rootViewController: vc)
        navController.modalPresentationStyle = .fullScreen
        self.present(navController, animated: true)
    }
    
    
}
