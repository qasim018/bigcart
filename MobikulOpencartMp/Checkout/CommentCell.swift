//

/*
 JaguarImport
 @Category Webkul
 @author Webkul
 Created by: kunal on 18/07/18
 FileName: CommentCell.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license https://store.webkul.com/license.html
 */


import UIKit
import MaterialComponents


class CommentCell: UITableViewCell {
    
    //@IBOutlet var addcommnetLabel: UILabel!
    @IBOutlet var commentField: MDCOutlinedTextField!
    
    @IBOutlet weak var mainView: UIView!
    override func awakeFromNib() {
        super.awakeFromNib()
      //  addcommnetLabel.text = "addcommentaboutorder".localized
        commentField.placeholder = "commentplaceholder".localized
        commentField.applyAlingment()
        commentField.tintColor = Colors.ACCENT_COLOR
        commentField.label.text = "addcommentaboutorder".localized
        commentField.preferredContainerHeight = 110
        mainView.layer.addBasicShadow(cornerRadius: 10 )
       
       
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        commentField.layer.borderColor = UIColor.lightGray.cgColor
        
        
        
    }
    
    @IBAction func commentClick(_ sender: UITextField) {
    }
}
