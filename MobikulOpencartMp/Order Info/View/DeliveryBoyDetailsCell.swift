//
//  DeliveryBoyDetailsCell.swift
//  Azlojas
//
//  Created by kunal on 14/10/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit

class DeliveryBoyDetailsCell: UITableViewCell {
    
    @IBOutlet weak var deliveryBoyImage: UIImageView!
    @IBOutlet weak var name: UILabel!
    @IBOutlet weak var number: UILabel!
    @IBOutlet weak var mobile: UILabel!
    @IBOutlet weak var otpLabel: UILabel!
    @IBOutlet weak var otpValue: UILabel!
    @IBOutlet weak var trackBtn: UIButton!
    
    var trackOrderCallBack: (() -> ())?
    var model:OrderInfoViewModel?{
        didSet{
            deliveryBoyImage.loadImageFrom(url: model?.boy_image ?? "")
            name.text = model?.boy_name
            number.text = model?.boy_vehicle
            mobile.text = model?.boy_telephone
            otpValue.text = model?.delivery_code
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        otpLabel.text = "otpcode".localized
        trackBtn.setTitle("track".localized, for: .normal)
        trackBtn.layer.cornerRadius = 5
        trackBtn.layer.masksToBounds = true
    }
    
    @IBAction func trackOrderClicked(_ sender: UIButton) {
        trackOrderCallBack?()
    }
}
