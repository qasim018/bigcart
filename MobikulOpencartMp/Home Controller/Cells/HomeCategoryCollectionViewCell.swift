//
//  HomeCategoryCollectionViewCell.swift
/**
 * Webkul Software.
 *
 * @Mobikul
 * @CS-CartMobikulAndMultivendor
 * @author Webkul
 * @copyright Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 * @license https://store.webkul.com/license.html
 */

import UIKit

class HomeCategoryCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var cellView: UIView!
    @IBOutlet weak var categoryName: UILabel!
    @IBOutlet weak var categoryImage: UIImageView!
   
    static var nib: UINib {
        return UINib(nibName: identifier, bundle: nil)
    }
    
    static var identifier: String {
        return String(describing: self)
    }
   
    var categoryItem: Categories! {
        didSet {
            categoryImage.loadImageFrom(url: categoryItem.thumbnail,
                                        dominantColor: categoryItem.dominant_color_icon)
            categoryImage.contentMode = .scaleAspectFill
            categoryName.text = categoryItem.name
        }
    }
   
    override func awakeFromNib() {
        super.awakeFromNib()
   
        cellView.layer.addMainShadow(cornerRadius: 16 , raduis: 1.5)
        categoryImage.clipsToBounds = true
       
        
    }
}
