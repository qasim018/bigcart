//
//  attributeString.swift
//  bigcart
//
//  Created by Reham Ayman on 01/10/2023.
//

import  UIKit



extension String {
    func attributedStringWithColor(_ strings: [String], color: UIColor, characterSpacing: UInt? = nil) -> NSAttributedString {
        let attributedString = NSMutableAttributedString(string: self)
        for string in strings {
            let range = (self as NSString).range(of: string)
            attributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: color, range: range)
        }

        guard let characterSpacing = characterSpacing else {return attributedString}

        attributedString.addAttribute(NSAttributedString.Key.kern, value: characterSpacing, range: NSRange(location: 0, length: attributedString.length))

        return attributedString
    }
    
    
    
    

}



extension UILabel {
    
    func underlinerange (  wholeText : String , underline : String ) {
        let string              = wholeText
        let range               = (string as NSString).range(of: underline )
        let attributedString    = NSMutableAttributedString(string: string)

        attributedString.addAttribute(NSAttributedString.Key.underlineStyle, value: NSNumber(value: 1), range: range)
        attributedString.addAttribute(NSAttributedString.Key.underlineColor, value: UIColor.black, range: range)


        self.attributedText = attributedString
    }
    
}


extension Double {
    var withFormattedAmount: String {
      return String(format: "%.2f", self)
    }
}

