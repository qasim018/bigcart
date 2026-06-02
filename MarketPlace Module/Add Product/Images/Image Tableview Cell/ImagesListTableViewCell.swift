//
//  ImagesListTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 05/09/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class ImagesListTableViewCell: UITableViewCell {
    
    @IBOutlet weak var superImgView: UIView!
    @IBOutlet weak var imgView: UIImageView!
    @IBOutlet weak var replaceBtn: UIButton!
    @IBOutlet weak var removeBtn: UIButton!
    
    var imagesDataModel : ImagesDataModel!
    var delegate: MoveController?
    
    var item : ProductImageDataModel?  {
        didSet  {
            self.imgView.image = #imageLiteral(resourceName: "ic_placeholder")
            
            if (item?.thumb.contains("http"))! {
                self.imgView.loadImageFrom(url:(item?.thumb)! , dominantColor: "000000")
            }else{
                if item?.image_data != nil    {
                    let imageUIImage: UIImage = UIImage(data: (item?.image_data)!)!
                    imgView.image = imageUIImage
                }else{
                    self.imgView.image = #imageLiteral(resourceName: "image")
                    imgView.image = nil
                }
            }
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        superImgView.layer.borderWidth = 1.0
        superImgView.layer.borderColor = UIColor.lightGray.cgColor
        superImgView.layer.cornerRadius = 5.0
        
        replaceBtn.setTitleColor(Colors.ACCENT_COLOR, for: .normal)
        removeBtn.setTitleColor(.systemRed, for: .normal)
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        superImgView.layer.borderColor = UIColor.lightGray.cgColor
    }
    
    static var identifier: String   {
        return String(describing: self)
    }
    
    static var nib: UINib   {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    //MARK:- @IBAction
    @IBAction func replaceBtnClicked(_ sender: UIButton)    {
        delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: sender.tag, controller: .chooseImagesViewController)
    }
    
    @IBAction func removeBtnClicked(_ sender: UIButton)    {
        delegate?.moveController(id: "", name: "", dict: [:], jsonData: JSON.null, index: sender.tag, controller: .deleteImagePopUp)
    }
}

