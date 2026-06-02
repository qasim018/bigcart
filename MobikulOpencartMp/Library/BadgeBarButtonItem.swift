//
//  BadgeBarButtonItem.swift
//  MobikulOpencartMp
//
//  Created by siddhant on 19/02/21.
//  Copyright © 2021 yogesh. All rights reserved.
//

import Foundation

public class BadgeBarButtonItem: UIBarButtonItem {
    
    @IBInspectable
    public var badgeNumber: Int = 0 {
        didSet {
            self.updateBadge()
        }
    }
    
    private let label: UILabel
    
    required public init?(coder aDecoder: NSCoder) {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13)
        label.backgroundColor = .red
        label.alpha = 1.0
        label.layer.cornerRadius = 8
        label.clipsToBounds = true
        label.isUserInteractionEnabled = false
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .center
        label.textColor = .white
        label.layer.zPosition = 1
        self.label = label
        super.init(coder: aDecoder)
        self.addObserver(self, forKeyPath: "view", options: [], context: nil)
    }
    
    override public func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey:Any]?, context: UnsafeMutableRawPointer?) {
        self.updateBadge()
    }
    
    private func updateBadge() {
        guard let view = self.value(forKey: "view") as? UIView else { return }
        self.label.removeFromSuperview()
        self.label.text = "\(badgeNumber)"
        if self.badgeNumber > 0 && self.label.superview == nil {
            view.addSubview(self.label)
            let width = "\(badgeNumber)".widthOfString(usingFont: UIFont.systemFont(ofSize: 13)) + 10
            self.label.widthAnchor.constraint(equalToConstant: width).isActive = true
            self.label.heightAnchor.constraint(equalToConstant: 16).isActive = true
            self.label.centerXAnchor.constraint(equalTo: view.centerXAnchor, constant: 10).isActive = true
            self.label.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -13).isActive = true
        } else if self.badgeNumber == 0 && self.label.superview != nil {
            self.label.removeFromSuperview()
        }
    }
    
    deinit {
        self.removeObserver(self, forKeyPath: "view")
    }
}
