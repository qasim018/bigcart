//
//  ButtonTableViewCell.swift
//  Pickandgoshopping
//
//  Created by himanshu on 31/08/18.
//  Copyright © 2018 Webkul. All rights reserved.
//

import UIKit

class ButtonTableViewCell: UITableViewCell {

    @IBOutlet weak var bottomBtn: UIButton!
    var delegate : HitAPI?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        bottomBtn.applyCorner()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    static var identifier : String  {
        return String(describing: self)
    }
    
    static var nib: UINib   {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    //MARK:- IBAction
    @IBAction func btnAction(_ sender: UIButton)  {
        delegate?.callAPI(apiName: .setGeneral)
    }
}
