//

/*
 JaguarImport
 @Category Webkul
 @author Webkul
 Created by: kunal on 18/07/18
 FileName: PrivacyTableViewCell.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license https://store.webkul.com/license.html
 */


import UIKit

class PrivacyTableViewCell: UITableViewCell {
    
    @IBOutlet var privacyMessage: UIButton!
    @IBOutlet var mainView: UIView!
    @IBOutlet var switchButton: UISwitch!
    
    override func awakeFromNib() {
        super.awakeFromNib()
       // mainView.layer.cornerRadius = 5
        mainView.layer.borderColor = Colors.SELECTION_COLOR.cgColor
       // mainView.layer.borderWidth = 1
        privacyMessage.setTitle("privacypolicy".localized, for: .normal)
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        mainView.layer.borderColor = Colors.SELECTION_COLOR.cgColor
    }
    
    @IBAction func switchClick(_ sender: UISwitch) {
    }
    
}
