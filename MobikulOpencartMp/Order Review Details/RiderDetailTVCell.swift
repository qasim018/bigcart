//
//  RiderDetailTVCell.swift
//  bigcart
//
//  Created by Muhammad Qasim on 30/12/2024.
//

import UIKit

class RiderDetailTVCell: UITableViewCell {

    @IBOutlet weak var labelName: UILabel!
    @IBOutlet weak var labelAddress: UILabel!
    @IBOutlet weak var labelPhoneNumber: UILabel!
    @IBOutlet weak var labelOTP: UILabel!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var imageViewRider: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()

        self.mainView.layer.addBasicShadow(cornerRadius: 10)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
    
    func setupCell(data: DboyModel?) {
        
        if data?.name ?? "" == "" && data?.address ?? "" == "" {
            imageViewRider.isHidden = true
        } else {
            imageViewRider.isHidden = false
        }
        
        labelName.text = data?.name ?? ""
        labelAddress.text = data?.address ?? ""
        labelPhoneNumber.text = data?.mobile ?? ""
        if data?.code ?? "" != "" {
            labelOTP.text = "\("otpcode".localized) \n \(data?.code ?? "")"
        } else {
            labelOTP.text = ""
        }
        
    }
    
}
