//
//  SellerContactTableViewCell.swift
//  OpenCartMpV3
//
//  Created by kunal on 08/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//
import UIKit

class SellerContactTableViewCell: UITableViewCell {
    
    @IBOutlet weak var aboutStoreView: UIView!
    @IBOutlet weak var profileView: UIView!
    @IBOutlet weak var reviewsView: UIView!
    @IBOutlet weak var productReviews: UIView!
    @IBOutlet weak var locationView: UIView!
    @IBOutlet weak var contactUsView: UIView!
    
    @IBOutlet weak var image1: UIImageView!
    @IBOutlet weak var aboutStoreLabel: UILabel!
    @IBOutlet weak var image2: UIImageView!
    @IBOutlet weak var profileLabel: UILabel!
    @IBOutlet weak var image3: UIImageView!
    @IBOutlet weak var reviewsLabel: UILabel!
    @IBOutlet weak var image4: UIImageView!
    @IBOutlet weak var productReviewsLabel: UILabel!
    
    @IBOutlet weak var imageViewArrow1: UIImageView!
    @IBOutlet weak var imageViewArrow2: UIImageView!
    @IBOutlet weak var imageViewArrow3: UIImageView!
    @IBOutlet weak var imageViewArrow4: UIImageView!
    @IBOutlet weak var imageViewArrow5: UIImageView!
    @IBOutlet weak var imageViewArrow6: UIImageView!
    
    @IBOutlet weak var image5: UIImageView!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var image6: UIImageView!
    @IBOutlet weak var contactLabel: UILabel!
    var delegate:SellerContactControllerHandlerDelegate!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        image1.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.PRIMARY_COLOR, defaultColor: Colors.ACCENT_COLOR)
        image2.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.PRIMARY_COLOR, defaultColor: Colors.ACCENT_COLOR)
        image3.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.PRIMARY_COLOR, defaultColor: Colors.ACCENT_COLOR)
        image4.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.PRIMARY_COLOR, defaultColor: Colors.ACCENT_COLOR)
        image5.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.PRIMARY_COLOR, defaultColor: Colors.ACCENT_COLOR)
        image6.backgroundColor = UIColor(userInterfaceStyleDarkColor: Colors.PRIMARY_COLOR, defaultColor: Colors.ACCENT_COLOR)
        
        image1.layer.cornerRadius = image1.frame.width / 2
        image2.layer.cornerRadius = image2.frame.width / 2
        image3.layer.cornerRadius = image3.frame.width / 2
        image4.layer.cornerRadius = image4.frame.width / 2
        image5.layer.cornerRadius = image5.frame.width / 2
        image6.layer.cornerRadius = image6.frame.width / 2
        
        image1.clipsToBounds = true
        image2.clipsToBounds = true
        image3.clipsToBounds = true
        image4.clipsToBounds = true
        image5.clipsToBounds = true
        image6.clipsToBounds = true
        
//        if let languageCode =  sharedPrefrence.object(forKey: "language") as? String{
//            if languageCode == "ar" {
//                
//                imageViewArrow1.image = UIImage(named: "ic_arrow")
//                imageViewArrow2.image = UIImage(named: "ic_arrow")
//                imageViewArrow3.image = UIImage(named: "ic_arrow")
//                imageViewArrow4.image = UIImage(named: "ic_arrow")
//                imageViewArrow5.image = UIImage(named: "ic_arrow")
//                imageViewArrow6.image = UIImage(named: "ic_arrow")
//                
//            }else {
//                imageViewArrow1.image = UIImage(named: "ic_arrow")
//                imageViewArrow2.image = UIImage(named: "ic_arrow")
//                imageViewArrow3.image = UIImage(named: "ic_arrow")
//                imageViewArrow4.image = UIImage(named: "ic_arrow")
//                imageViewArrow5.image = UIImage(named: "ic_arrow")
//                imageViewArrow6.image = UIImage(named: "ic_arrow")
//            }
//        }
//        
        
        
        aboutStoreLabel.text = "aboutstore".localized
        profileLabel.text = "profile".localized
        reviewsLabel.text = "reviews".localized
        productReviewsLabel.text = "productreviews".localized
        locationLabel.text = "location".localized
        contactLabel.text = "contactseller".localized
        
        let aboutStoreTap = UITapGestureRecognizer(target: self, action: #selector(self.aboutStoreClick))
        aboutStoreTap.numberOfTapsRequired = 1
        aboutStoreView.addGestureRecognizer(aboutStoreTap)
        
        let profileTap = UITapGestureRecognizer(target: self, action: #selector(self.profileClick))
        profileTap.numberOfTapsRequired = 1
        profileView.addGestureRecognizer(profileTap)
        
        let contactTap = UITapGestureRecognizer(target: self, action: #selector(self.contactClick))
        contactTap.numberOfTapsRequired = 1
        contactUsView.addGestureRecognizer(contactTap)
        
        let reviewsTap = UITapGestureRecognizer(target: self, action: #selector(self.reviewsClick))
        reviewsTap.numberOfTapsRequired = 1
        reviewsView.addGestureRecognizer(reviewsTap)
        
        let productReviewsTap = UITapGestureRecognizer(target: self, action: #selector(self.productReviewsClick))
        productReviewsTap.numberOfTapsRequired = 1
        productReviews.addGestureRecognizer(productReviewsTap)
        
        
        let locationTap = UITapGestureRecognizer(target: self, action: #selector(self.locationClick))
        locationTap.numberOfTapsRequired = 1
        locationView.addGestureRecognizer(locationTap)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    
    @objc func aboutStoreClick(_ recognizer: UITapGestureRecognizer) {
        delegate.contactViewClick(value: 1)
    }
    
    @objc func profileClick(_ recognizer: UITapGestureRecognizer) {
        delegate.contactViewClick(value: 2)
    }
    
    @objc func contactClick(_ recognizer: UITapGestureRecognizer) {
        delegate.contactViewClick(value: 6)
    }
    
    @objc func reviewsClick(_ recognizer: UITapGestureRecognizer) {
        delegate.contactViewClick(value: 3)
    }
    
    @objc func productReviewsClick(_ recognizer: UITapGestureRecognizer) {
        delegate.contactViewClick(value: 4)
    }
    
    @objc func locationClick(_ recognizer: UITapGestureRecognizer) {
        delegate.contactViewClick(value: 5)
    }
}

@objc protocol SellerContactControllerHandlerDelegate: class {
    func contactViewClick(value:Int)
}
