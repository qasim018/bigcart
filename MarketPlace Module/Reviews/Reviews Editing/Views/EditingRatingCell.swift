//
//  EditingRatingCell.swift
//  MobikulOpencartMp
//
//  Created by kunal on 25/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit

class EditingRatingCell: UITableViewCell {

    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var ratingValue: HCSStarRatingView!
    
    var model:ReviewEditingViewModel?
    var sellerWriteReviewViewModel:SellerWriteReviewViewModel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.shadowBorderWithCorner()
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.shadowBorderWithCorner()
    }

    @IBAction func ratingClick(_ sender: HCSStarRatingView) {
        
        if let model = model{
            model.fields[sender.tag].field_value = sender.value
        }
        if let model = sellerWriteReviewViewModel{
            model.fields[sender.tag].field_value = sender.value
        }
    }
}
