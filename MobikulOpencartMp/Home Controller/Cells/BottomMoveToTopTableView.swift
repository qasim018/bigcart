//
/**
Mobikul_Magento2V3_App
@Category Webkul
@author Webkul <support@webkul.com>
FileName: BottomMoveToTopTableView.swift
Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
@license https://store.webkul.com/license.html ASL Licence
@link https://store.webkul.com/license.html

*/

import UIKit

class BottomMoveToTopTableView: UIView {
    
   // @IBOutlet weak var bottomLabelMessage: UILabel!
    @IBOutlet weak var backToTopButton: UIButton!

    var tableView: UITableView!

    override func layoutSubviews() {
     //   bottomLabelMessage.text = "bottommessgae".localized
      //  backToTopButton.setTitleColor(Colors.ACCENT_COLOR, for: .normal)

        backToTopButton.setTitle("backtotop".localized, for: .normal)
        backToTopButton.layer.cornerRadius = 10
        let width = "backtotop".localized.width(withConstraintedHeight: 30, font: UIFont(name: "URWDINArabic-Regular", size: 16) ?? UIFont.boldSystemFont(ofSize: 15))
        NSLayoutConstraint.activate([
            backToTopButton.widthAnchor.constraint(equalToConstant: width + 30)
        ])
    }

    @IBAction func backToTopButtonAction(_ sender: Any) {
        if tableView.numberOfSections > 0 {
            scrollToFirstRow()
        }
    }

    func scrollToFirstRow() {
        let indexPath = NSIndexPath(row: 0, section: 0)
        self.tableView.scrollToRow(at: indexPath as IndexPath, at: .top, animated: true)
    }
}
