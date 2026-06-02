//
//  ReviewListCell.swift
//  MobikulOpencartMp
//
//  Created by kunal on 20/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit

class ReviewListCell: UITableViewCell {
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var selectSwitch: UISwitch!
    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var date: UILabel!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var descriptionLabel: UILabel!
    
    var model: ReviewListModel? {
        didSet{
            self.name.text = model?.customer_name 
            self.statusLabel.text = ((model?.status ?? 0) == 1) ? "enabled".localized:"disabled".localized
            self.date.text = model?.date
            descriptionLabel.text = model?.description
            selectSwitch.isOn = model?.isCheck ?? false
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.mainView.shadowBorderWithCorner()
        editButton.applyCorner()
        editButton.setTitle("edit".localized, for: .normal)
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.shadowBorderWithCorner()
    }
}
