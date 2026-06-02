//
//  SellerWriteUpperViewCell.swift
//  MobikulOpencartMp
//
//  Created by kunal on 26/11/19.
//  Copyright © 2019 yogesh. All rights reserved.
//

import UIKit

class SellerWriteUpperViewCell: UITableViewCell ,UITextViewDelegate{

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var nameField: UITextField!
    @IBOutlet weak var commentLabel: UILabel!
    @IBOutlet weak var commentField: UITextView!
    
    var model:SellerWriteReviewViewModel?{
        didSet{
            self.nameField.text = model?.name
            self.commentField.text = model?.comment
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        commentLabel.halfTextColorChange(fullText: "comment".localised+" *", changeText: "*", changeColor: .systemRed)
        nameLabel.halfTextColorChange(fullText: "name".localised+" *", changeText: "*", changeColor: .systemRed)
        commentField.delegate = self
        nameField.tintColor = Colors.ACCENT_COLOR
    }
    
    @IBAction func nameType(_ sender: UITextField) {
        model?.name = sender.text ?? ""
    }
}


//MARK:- Description Data

extension SellerWriteUpperViewCell{
    
    func textViewDidChange(_ textView: UITextView){
        model?.comment = textView.text
    }
    
}
