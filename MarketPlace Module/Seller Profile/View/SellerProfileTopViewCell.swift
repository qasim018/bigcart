//
//  SellerProfileTopViewCell.swift
//  OpenCartMpV3
//
//  Created by kunal on 06/01/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class SellerProfileTopViewCell: UITableViewCell {
    
    @IBOutlet weak var bannerImage: UIImageView!
    @IBOutlet weak var sellerProfileImage: UIImageView!
    @IBOutlet weak var sellerName: UILabel!
    @IBOutlet weak var ratingView: UIView!
    @IBOutlet weak var ratingValue: UILabel!
    @IBOutlet weak var callImageView: UIImageView!
    @IBOutlet weak var faceBookImageView: UIImageView!
    @IBOutlet weak var twitterImageView: UIImageView!
    @IBOutlet weak var mailImageView: UIImageView!
    
    @IBOutlet weak var telephoneView: UIView!
    @IBOutlet weak var facebookView: UIView!
    @IBOutlet weak var twitterView: UIView!
    @IBOutlet weak var mailView: UIView!
    
    var sellerProfileData: SellerProfileExtraData.SellerProfileData? {
        didSet {
            sellerName.text = sellerProfileData?.companyName
            ratingValue.text = "\(sellerProfileData!.average_rating)"
            ratingView.isHidden = Int(sellerProfileData!.average_rating) < 1
            mailView.isHidden = !(sellerProfileData?.email_status ?? false)
            telephoneView.isHidden = !(sellerProfileData?.telephone_status ?? false)
            facebookView.isHidden = sellerProfileData?.facebookId == ""
            twitterView.isHidden = sellerProfileData?.twitterID == ""
          
            //TODO:-  sellerProfileData.contact_status use
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        ratingView.applyGradientToTopView(colours: Colors.STARGRADIENT, locations: nil)
        callImageView.layer.cornerRadius = 20;
        callImageView.clipsToBounds = true
        faceBookImageView.layer.cornerRadius = 20;
        faceBookImageView.clipsToBounds = true
        twitterImageView.layer.cornerRadius = 20
        twitterImageView.clipsToBounds = true
        mailImageView.layer.cornerRadius = 20;
        mailImageView.clipsToBounds = true
        sellerProfileImage.layer.addBasicShadow(cornerRadius: 12)
        let Gesture1 = UITapGestureRecognizer(target: self, action: #selector(self.makeCall))
        Gesture1.numberOfTapsRequired = 1
        callImageView.addGestureRecognizer(Gesture1)
        
        let Gesture2 = UITapGestureRecognizer(target: self, action: #selector(self.openFacebook))
        Gesture2.numberOfTapsRequired = 1
        faceBookImageView.addGestureRecognizer(Gesture2)
        
        let Gesture3 = UITapGestureRecognizer(target: self, action: #selector(self.openTwitter))
        Gesture3.numberOfTapsRequired = 1
        twitterImageView.addGestureRecognizer(Gesture3)
        
        let Gesture4 = UITapGestureRecognizer(target: self, action: #selector(self.openMail))
        Gesture4.numberOfTapsRequired = 1
        mailImageView.addGestureRecognizer(Gesture4)
        
    }
    
    //MARK:- Share Call
    @objc func makeCall(_ recognizer: UITapGestureRecognizer) {
        if let telePhoneNo = sellerProfileData?.telephone,
            let url = URL(string: "tel://"+telePhoneNo),
            UIApplication.shared.canOpenURL(url as URL) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    @objc func openFacebook(_ recognizer: UITapGestureRecognizer) {
        if let facebookLink = sellerProfileData?.facebookId,
            let url = URL(string: "https://facebook.com/"+facebookLink),
            UIApplication.shared.canOpenURL(url as URL) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
    
    @objc func openTwitter(_ recognizer: UITapGestureRecognizer) {
        if let twitterLink = sellerProfileData?.twitterID,
            let url = URL(string: "https://twitter.com/"+twitterLink),
            UIApplication.shared.canOpenURL(url as URL) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
        
    }
    
    @objc func openMail(_ recognizer: UITapGestureRecognizer) {
        if let email = sellerProfileData?.email,
            let url = URL(string: "mailto:\(email)") {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
    }
}
