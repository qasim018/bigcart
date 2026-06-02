//
//  localizeDiscription.swift
//  bigcart
//
//  Created by Reham Ayman on 26/10/2023.
//

import UIKit




public extension UILabel {
    @IBInspectable var localizeKey: String? {
        get {
            return text?.localized ?? ""
        }
        set {
            text = newValue?.localized ?? "" //NSLocalizedString(newValue?.localized ?? "", comment: "")
        }
    }
}

public extension UIButton {
    @IBInspectable var localizeKey: String? {
        get {
            return titleLabel?.text?.localized ?? ""
        }
        set {
//            setTitle(NSLocalizedString(newValue?.localized ?? "", comment: ""), for: .normal)
            setTitle(newValue?.localized ?? "", for: .normal)
        }
    }
}

public extension UITextField {
    @IBInspectable var localizeKey: String? {
        get {
            return placeholder?.localized ?? ""
        }
        set {
            
            placeholder = newValue?.localized ?? ""//NSLocalizedString(newValue?.localized ?? "", comment: "")
        }
    }
}
