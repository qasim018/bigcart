//
/**
 ShowMyCartShortCut
 @Category Webkul
 @author Webkul <support@webkul.com>
 FileName: CartShortcut.swift
 Copyright (c) 2010-2018 Webkul Software Private Limited (https://webkul.com)
 @license   https://store.webkul.com/license.html
 */

import Foundation
import UIKit
import Intents
import CoreSpotlight
import MobileCoreServices

public let kNewArticleActivityType = NetworkManager.sharedInstance.getBundleID()

public class CartShortcut {
    public let title: String
    public let content: String
    public let published: Bool
    
    public static func newArticleShortcut(with thumbnail: UIImage?) -> NSUserActivity {
        let activity = NSUserActivity(activityType: kNewArticleActivityType)
        
        activity.persistentIdentifier = NSUserActivityPersistentIdentifier(kNewArticleActivityType)
        activity.isEligibleForSearch = true
        activity.isEligibleForPrediction = true
        let attributes = CSSearchableItemAttributeSet(itemContentType: kUTTypeItem as String)
        activity.title = "welocometo".localised+" "+"applicationname".localised
        attributes.contentDescription = "You can view cart details".localized
        attributes.thumbnailData = thumbnail?.jpegData(compressionQuality: 1.0)
        activity.suggestedInvocationPhrase = "Show My Cart".localized
        activity.contentAttributeSet = attributes
        return activity
    }
    
    // MARK: - Init
    public init(title: String, content: String, published: Bool) {
        self.title = title
        self.content = content
        self.published = published
    }
}
