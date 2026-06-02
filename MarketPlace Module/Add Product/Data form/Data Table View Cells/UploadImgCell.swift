//
//  UploadImgCell.swift
//  Vitrinsho
//
//  Created by himanshu on 25/04/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import UIKit

class UploadImgCell: UITableViewCell {
    
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var title: UILabel!
    @IBOutlet weak var removeBtn: UIButton!
    @IBOutlet weak var uploadImg: UIImageView!
    @IBOutlet weak var uploadImgBtn: UIButton!
    
    var item:DataFormModel?{
        didSet{
            
            self.uploadImg.image = #imageLiteral(resourceName: "ic_placeholder")
            
            if (item?.thumb.contains("http"))! {
                self.uploadImg.loadImageFrom(url:(item?.thumb)! , dominantColor: "000000")
        
            }else{
                if item?.image_data != nil    {
                    let imageUIImage: UIImage = UIImage(data: (item?.image_data)!)!
                    uploadImg.image = imageUIImage
                }else{
                    self.uploadImg.image = #imageLiteral(resourceName: "ic_placeholder")
                    uploadImg.image = nil
                }
            }
        }
    }
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        backView.layer.borderColor = UIColor.black.cgColor
        backView.layer.cornerRadius = 10
        backView.layer.borderWidth = 1.0
        
        removeBtn.setTitle("remove".localized, for: .normal)
        removeBtn.applyCorner()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    static var nib:UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    static var identifier: String {
        return String(describing: self)
    }
}
