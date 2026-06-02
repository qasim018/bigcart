//
//  ThemeManager.swift
//  MobikulMagento-2
//
//  Created by kunal on 22/06/18.
//  Copyright © 2018 kunal. All rights reserved.
//

import Foundation
import WhatsNewKit
import SwiftMessages
import IQKeyboardManagerSwift


class PassthroughWindow: UIWindow {

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let view = super.hitTest(point, with: event)
        return view == self ? nil : view
    }
}



class ThemeManager{
    
    static  func applyTheme() {
       // ArbFONTS-URW-DIN-Arabic-Medium
   

//        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: UIColor.label, .font:UIFont(name:  "URW DIN Arabic" , size: 16 ) ?? UIFont.systemFont(ofSize: 16)]
        
      //  UINavigationBar.appearance().barTintColor = UIColor.black
        UINavigationBar.appearance().tintColor = UIColor.black
        
        
        
   
        
        
        UITabBar.appearance().barTintColor = Colors.PRIMARY_COLOR
        #if DEMO
        UITabBar.appearance().tintColor = UIColor(named: "MainColor")
      //  UINavigationBar.appearance().tintColor = UIColor(named: "MainColor")
        #else
        UITabBar.appearance().tintColor = UIColor(named: "MainColor")
      //  UINavigationBar.appearance().tintColor = UIColor(named: "MainColor")
        #endif
        UIBarButtonItem.appearance().setTitleTextAttributes(
            [.font: UIFont(name: REGULARFONT, size: 13)!,
             .foregroundColor: UIColor.label],
            for: .normal)
        
        UISwitch.appearance().onTintColor = UIColor(named: "MainColor")!.withAlphaComponent(0.3)
        UISwitch.appearance().thumbTintColor = UIColor(named: "MainColor")
       
        
        UILabel.appearance(whenContainedInInstancesOf: [UINavigationBar.self]).textColor = UIColor.white
        UITextField.appearance().tintColor = UIColor.black
        
        UIPickerView.appearance().backgroundColor = Colors.BACKGROUND_CELL
        
        // IQKeyboard Manager Setting
        IQKeyboardManager.shared.toolbarTintColor = UIColor(named: "MainColor")
        IQKeyboardManager.shared.toolbarDoneBarButtonItemText = "done".localized
        
        
        
        //-----
        if #available(iOS 15, *) {
            // MARK: Navigation bar appearance
            let navigationBarAppearance = UINavigationBarAppearance()
            navigationBarAppearance.configureWithOpaqueBackground()
            navigationBarAppearance.titleTextAttributes = [
                NSAttributedString.Key.foregroundColor : UIColor.label ,
                NSAttributedString.Key.font : UIFont(name: "URWDINArabic-Medium", size: 17)!
            ]
            
            
            
            navigationBarAppearance.backgroundColor = UIColor(named: "MainColor")
            UINavigationBar.appearance().standardAppearance = navigationBarAppearance
            UINavigationBar.appearance().compactAppearance = navigationBarAppearance
            UINavigationBar.appearance().scrollEdgeAppearance = navigationBarAppearance
            
            
            

        }
        
    
        
        
        
        //
    }
    
    static func setUpIndicator() {
        activityIndicator.radius = 15
        activityIndicator.center = CGPoint(x: UIScreen.main.bounds.midX,y: UIScreen.main.bounds.midY);
        activityIndicator.cycleColors = [Colors.ACCENT_COLOR, Colors.PRIMARY_COLOR]
        activityIndicator.strokeWidth = 3
        UIApplication.shared.keyWindow?.addSubview(activityIndicator)
        UIApplication.shared.keyWindow?.bringSubviewToFront(activityIndicator)
    }
    
    static func addTabbarItemsText(_ tabBarController: UITabBarController?) {
        tabBarController?.tabBar.items?[0].title = "home".localized
        tabBarController?.tabBar.items?[1].title = "search".localized
        tabBarController?.tabBar.items?[2].title = "categories".localized
        tabBarController?.tabBar.items?[3].title = "cart".localized
        tabBarController?.tabBar.items?[4].title = "profile".localized
    }
    
    static func showWhatsNewFeatureWindow(homeController:UIViewController){
        
        let keyValueVersionStore = KeyValueWhatsNewVersionStore(
            keyValueable: UserDefaults.standard
        )
        
        let whatsNew = WhatsNew(
            // The Title
            title: "MOBIKUL APP",
            // The features you want to showcase
            items: [
                WhatsNew.Item(
                    title: "Language Support".localized,
                    subtitle: "You can use this App on english or Arabic".localized,
                    image: UIImage(named: "ic_featurelanguage.png")!
                ),WhatsNew.Item(
                    title: "Finger Print".localized,
                    subtitle: "You can easily login through finger print.".localized,
                    image: UIImage(named: "ic_featurefinger.png")!
                ),WhatsNew.Item(
                    title: "Recently Viewed Products".localized,
                    subtitle: "The application has a section on the homepage which shows the recently viewed products. The feature keeps track of all the items viewed.".localized,
                    image: UIImage(named: "ic_featurerecentview.png")!
                ),WhatsNew.Item(
                    title: "Voice Search".localized,
                    subtitle: "You can search the product through voice.".localized,
                    image: UIImage(named: "ic_featurevoice.png")!
                ),WhatsNew.Item(
                    title: "Synchronized".localized,
                    subtitle: "Any changes made from your application or from your store will reflect each other instantly.".localized,
                    image: UIImage(named: "ic_featuresync.png")!
                ),WhatsNew.Item(
                    title: "Related Products".localized,
                    subtitle: "It provides recommendations of Up-sell products to your customers ".localized,
                    image: UIImage(named: "ic_featurereleated.png")!
                ),WhatsNew.Item(
                    title: "Siri Shortcut".localized,
                    subtitle: "Now you can see the cart details by using siri commands".localized,
                    image: UIImage(named: "ic_featuresiri.png")!
                )
            ]
        )
        
        var configuration = WhatsNewViewController.Configuration()
        configuration.itemsView.titleFont = .systemFont(ofSize: 17)
        configuration.completionButton.animation = .slideDown
        configuration.titleView.animation = .slideUp
        configuration.itemsView.animation = .slideRight
        
        let detailButton = WhatsNewViewController.DetailButton(
            title: "View more feature".localized,
            action: .website(url: "https://mobikul.com/features/")
        )
        configuration.detailButton = detailButton
        
        let completionButton = WhatsNewViewController.CompletionButton(
            title: "continue".localized,
            action: .dismiss,
            hapticFeedback: .notification(.success)
        )
        
        configuration.completionButton = completionButton
        configuration.apply(theme: .darkRed)
        let whatsNewViewController = WhatsNewViewController(
            whatsNew: whatsNew,
            configuration: configuration,
            versionStore: keyValueVersionStore
        )
        
        if let controller = whatsNewViewController {
            homeController.present(controller, animated: true)
        } else {
            // WhatsNewViewController is `nil` this Version has already been presented
        }
    }
}
//ArbFONTS-URW-DIN-Arabic
//URWDINArabic-Regular
//URW DIN Arabic
public var BOLDFONT = "URWDINArabic-Medium"
public var REGULARFONT = "URWDINArabic-Regular"
public var BOLDFONTMEDIUM = "URWDINArabic-Medium"


enum Colors {
    static let PRIMARY_COLOR =  UIColor(named: "PRIMARY_COLOR") ?? UIColor().HexToColor(hexString: "000000")
    static let ACCENT_COLOR = UIColor(named: "ACCENT_COLOR") ?? UIColor().HexToColor(hexString: "ffffff")
    static let TINT_COLOR = UIColor(named: "TINT_COLOR") ?? .darkGray
    static let BACKGROUND = UIColor(named: "BACKGROUND") ?? .black
    static let BACKGROUND_CELL = UIColor(named: "BACKGROUND_CELL") ?? UIColor().HexToColor(hexString: "28292E")
    static let SELECTION_COLOR = UIColor(named: "SELECTION_COLOR") ?? .lightGray

    static let GRADIENTCOLOR: [UIColor] = [.white]
    static let STARGRADIENT: [UIColor] = [UIColor().HexToColor(hexString: "93BC4B") , UIColor().HexToColor(hexString: "9ED836")]
}

