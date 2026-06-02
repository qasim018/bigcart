//
//  HelperClass.swift
//  WooCommerce
//
//  Created by Kunal Parsad on 04/11/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit
import SDWebImage



let SCREEN_WIDTH = ((UIApplication.shared.statusBarOrientation == .portrait) || (UIApplication.shared.statusBarOrientation == .portraitUpsideDown) ? UIScreen.main.bounds.size.width : UIScreen.main.bounds.size.height)

let SCREEN_HEIGHT = ((UIApplication.shared.statusBarOrientation == .portrait) || (UIApplication.shared.statusBarOrientation == .portraitUpsideDown) ? UIScreen.main.bounds.size.height : UIScreen.main.bounds.size.width)

let sharedPrefrence = UserDefaults.standard;

typealias TableViewMethods = UITableViewDelegate & UITableViewDataSource

struct GlobalVariables {
    static var proceedToCheckOut:Bool = false
    static var billingAddressViewModel:BillingAddressViewModel!
    static var shippingAddressViewModel:ShippingAddressViewModel!
    static var ExecuteShippingAddress:Bool = false
    static var  CurrentIndex:Int = 1;
    static var CartCount:Int = 0
    static var FilterCategory:String = ""
    
}


//MARK:- UIImage
extension UIImage {
    func flipImage() -> UIImage{
        let languageCode = UserDefaults.standard
        if (languageCode.string(forKey: "language") == "ar"){
            if #available(iOS 10.0, *){
                let flippedImage = self.withHorizontallyFlippedOrientation()
                return flippedImage
            }
        } else {
            return self
        }
        return self
    }
}

//MARK:- UIImageView
extension UIImageView {
    func loadImageFrom(url: String, dominantColor:String = "") {
        self.backgroundColor = UIColor().HexToColor(hexString: dominantColor)
        let imageURL = url.removingPercentEncoding
        if let urlString = imageURL?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed){
            SDImageCache.shared.config.maxDiskSize = 60 * 60 * 24 * 7
            self.sd_setImage(with: URL(string: urlString)) {
                (image, error, cacheType, url) in
                if error != nil{
                    self.image = UIImage(named: "ic_placeholder")
                }else{
                    self.backgroundColor = UIColor.clear
                }
            }
        }
    }
    
    func addBlackGradientLayer(frame: CGRect, colors:[UIColor]){
        let gradient = CAGradientLayer()
        gradient.frame = frame
        
        gradient.colors = colors.map{$0.cgColor}
        self.layer.addSublayer(gradient)
    }
}

//MARK:- UILabel
extension UILabel {
    
    func alingment(){
        let languageCode = UserDefaults.standard
        if (languageCode.string(forKey: "language") == "ar") {
            self.textAlignment = .right
        } else {
            self.textAlignment = .left
        }
    }
    
    func startBlink() {
        UIView.animate(withDuration: 0.8,
                       delay:0.0,
                       options:[.allowUserInteraction, .curveEaseInOut, .autoreverse, .repeat],
                       animations: { self.alpha = 0 },
                       completion: nil)
    }
    
    func stopBlink() {
        layer.removeAllAnimations()
        alpha = 1
    }
    
    func halfTextColorChange (fullText : String , changeText : String, changeColor: UIColor = UIColor.black) {
        let strNumber: NSString = fullText.lowercased() as NSString
        let range = (strNumber).range(of: changeText.lowercased())
        let attribute = NSMutableAttributedString.init(string: fullText)
        attribute.addAttribute(NSAttributedString.Key.foregroundColor, value: changeColor, range: range)
        self.attributedText = attribute
    }
}

// MARK:- String
extension String {
    
    var localized: String {
        return NetworkManager.sharedInstance.language(key: self)
    }
    
    var localised: String {
        return NetworkManager.sharedInstance.language(key: self)
    }
    
    func isValid(name:String)->Bool{
        var errorMessage:String = NetworkManager.sharedInstance.language(key: "pleasefill")+" "
        if self.trimmingCharacters(in: .whitespacesAndNewlines) == "" {
            errorMessage = errorMessage+name
            NetworkManager.sharedInstance.showErrorSnackBar(msg: errorMessage)
            return false
        } else if self.containsEmoji == true {
            errorMessage = errorMessage+"valid".localized+" "+name
            NetworkManager.sharedInstance.showErrorSnackBar(msg: errorMessage)
            return false
        } else {
            return true
        }
    }
    
    func trimSpace() -> String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// email Validation
    func isValidEmail() -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPred = NSPredicate(format:"SELF MATCHES %@", emailRegEx)
        return emailPred.evaluate(with: self)
    }
    
    var isValidateMobileNumber: (isValid: Bool, message: String) {
        let mobileNumberRegex = "^\\+?[0-9]{10,15}$" // Example: 10 to 15 digits, optional +
        let predicate = NSPredicate(format: "SELF MATCHES %@", mobileNumberRegex)
        
        if predicate.evaluate(with: self) {
            return (true, "Valid mobile number.")
        } else if self.isEmpty {
            return (false, "Mobile number is empty.")
        } else if !self.allSatisfy({ $0.isNumber || $0 == "+" }) {
            return (false, "Mobile number contains invalid characters.")
        } else {
            return (false, "Mobile number must be 10 to 15 digits.")
        }
    }
    
    var md5: String! {
        let str = self.cString(using: String.Encoding.utf8)
        let strLen = CC_LONG(self.lengthOfBytes(using: String.Encoding.utf8))
        let digestLen = Int(CC_MD5_DIGEST_LENGTH)
        let result = UnsafeMutablePointer<CUnsignedChar>.allocate(capacity: digestLen)
        
        CC_MD5(str!, strLen, result)
        
        let hash = NSMutableString()
        for i in 0..<digestLen {
            hash.appendFormat("%02x", result[i])
        }
        result.deallocate()
        return String(format: hash as String)
        
        //"r7nOBSppFDGpxaJzSHQj49hDY"
        //String(format: hash as String)
    }
    
    var html2AttributedString: NSAttributedString? {
        do {
            return try NSAttributedString(data: Data(utf8),
                                          options: [.documentType: NSAttributedString.DocumentType.html,
                                                    .characterEncoding: String.Encoding.utf8.rawValue ],
                                          documentAttributes: nil)
        } catch {
            print("error: ", error)
            return nil
        }
    }
    
    var html2String: String {
        return html2AttributedString?.string ?? ""
    }
    
    func height(withConstrainedWidth width: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font: font], context: nil)
        
        return ceil(boundingBox.height)
    }
    
    func width(withConstraintedHeight height: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: .greatestFiniteMagnitude, height: height)
        let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font: font], context: nil)
        
        return ceil(boundingBox.width)
    }
    
    func widthOfString(usingFont font: UIFont) -> CGFloat {
        let fontAttributes = [NSAttributedString.Key.font: font]
        let size = self.size(withAttributes: fontAttributes)
        return size.width
    }
    
    func heightOfString(usingFont font: UIFont) -> CGFloat {
        let fontAttributes = [NSAttributedString.Key.font: font]
        let size = self.size(withAttributes: fontAttributes)
        return size.height
    }
}

//MARK:- String Emoji
extension String {
    
    var glyphCount: Int {
        let richText = NSAttributedString(string: self)
        let line = CTLineCreateWithAttributedString(richText)
        return CTLineGetGlyphCount(line)
    }
    
    var isSingleEmoji: Bool {
        return glyphCount == 1 && containsEmoji
    }
    
    var containsEmoji: Bool {
        return unicodeScalars.contains { $0.isEmoji }
    }
    
    var containsOnlyEmoji: Bool {
        return !isEmpty
            && !unicodeScalars.contains(where: {
                !$0.isEmoji
                    && !$0.isZeroWidthJoiner
            })
    }
    
    // The next tricks are mostly to demonstrate how tricky it can be to determine emoji's
    // If anyone has suggestions how to improve this, please let me know
    var emojiString: String {
        return emojiScalars.map { String($0) }.reduce("", +)
    }
    
    var emojis: [String] {
        var scalars: [[UnicodeScalar]] = []
        var currentScalarSet: [UnicodeScalar] = []
        var previousScalar: UnicodeScalar?
        
        for scalar in emojiScalars {
            
            if let prev = previousScalar, !prev.isZeroWidthJoiner && !scalar.isZeroWidthJoiner {
                
                scalars.append(currentScalarSet)
                currentScalarSet = []
            }
            currentScalarSet.append(scalar)
            
            previousScalar = scalar
        }
        
        scalars.append(currentScalarSet)
        
        return scalars.map { $0.map{ String($0) } .reduce("", +) }
    }
    
    fileprivate var emojiScalars: [UnicodeScalar] {
        
        var chars: [UnicodeScalar] = []
        var previous: UnicodeScalar?
        for cur in unicodeScalars {
            
            if let previous = previous, previous.isZeroWidthJoiner && cur.isEmoji {
                chars.append(previous)
                chars.append(cur)
                
            } else if cur.isEmoji {
                chars.append(cur)
            }
            
            previous = cur
        }
        
        return chars
    }
}

//MARK:- UnicodeScale
extension UnicodeScalar {
    
    var isEmoji: Bool {
        switch value {
        case 0x1F600...0x1F64F, // Emoticons
        0x1F300...0x1F5FF, // Misc Symbols and Pictographs
        0x1F680...0x1F6FF, // Transport and Map
        0x1F1E6...0x1F1FF, // Regional country flags
        0x2600...0x26FF,   // Misc symbols
        0x2700...0x27BF,   // Dingbats
        0xFE00...0xFE0F,   // Variation Selectors
        0x1F900...0x1F9FF,  // Supplemental Symbols and Pictographs
        127000...127600, // Various asian characters
        65024...65039, // Variation selector
        9100...9300, // Misc items
        8400...8447: // Combining Diacritical Marks for Symbols
            return true
            
        default: return false
        }
    }
    
    var isZeroWidthJoiner: Bool {
        return value == 8205
    }
}



extension String {
    
    func addReqField () {
        let attributedString = NSMutableAttributedString(string: self )
       
        let totalRange = ( self  as NSString).range(of: self )
        attributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor(userInterfaceStyleDarkColor: .lightGray, defaultColor: .darkGray) , range: totalRange)
        attributedString.addAttribute(NSAttributedString.Key.font, value: UIFont.systemFont(ofSize: 14, weight: .medium), range: totalRange)
        let range = ( self  as NSString).range(of: "*")
        attributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.systemRed , range: range)
       
    }
    
}




//MARK:- UITextField
extension UITextField {
    
    
    
    
    func addReqPlaceHolder(of value: String) {
        let attributedString = NSMutableAttributedString(string:value)
       
        let totalRange = (value as NSString).range(of: value)
        attributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor(userInterfaceStyleDarkColor: .lightGray, defaultColor: .darkGray) , range: totalRange)
        attributedString.addAttribute(NSAttributedString.Key.font, value: UIFont.systemFont(ofSize: 14, weight: .medium), range: totalRange)
        let range = (value as NSString).range(of: "*")
        attributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.systemRed , range: range)
        self.attributedPlaceholder = attributedString
        self.placeholder = value
    }
    
    func applyAlingment(){
        let languageCode = UserDefaults.standard
        
        if let lang = languageCode.object(forKey: "language") as? String{
            if lang == "ar" {
                self.textAlignment = .right
            }else{
                self.textAlignment = .left
            }
        }else{
            self.textAlignment = .natural
        }
    }
    
    func isValid(name:String)->Bool{
        var errorMessage:String = NetworkManager.sharedInstance.language(key: "pleasefill")+" "
        
        if self.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "" == "" {
            errorMessage = errorMessage+name
            NetworkManager.sharedInstance.showErrorSnackBar(msg: errorMessage)
            return false
        } else if self.text?.containsEmoji == true {
            errorMessage = errorMessage+"valid".localized+" "+name
            NetworkManager.sharedInstance.showErrorSnackBar(msg: errorMessage)
            return false
        } else {
            return true
        }
    }
    
    func bottomBorder(texField : UITextField){
        let topBorder = CALayer()
        topBorder.frame = CGRect(x: 0, y: 49, width: SCREEN_WIDTH, height: 1)
        topBorder.backgroundColor = UIColor.gray.cgColor
        texField.layer.addSublayer(topBorder)
        
        let bottomBorder = CALayer()
        bottomBorder.frame = CGRect(x: 0, y: texField.frame.height - 1.0, width: SCREEN_WIDTH , height: texField.frame.height - 1.0)
        bottomBorder.backgroundColor = UIColor.gray.cgColor
        texField.layer.addSublayer(bottomBorder)
    }
        
    //MARK: Set Image on the right of text fields
    func setupRightImageCustmize(imageName: String) {
        let imageView = UIImageView(frame: CGRect(x: 10, y: 7, width: 30, height: 30))
        imageView.image = UIImage(named: imageName)
        let imageContainerView: UIView = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 40))
        imageContainerView.addSubview(imageView)
        imageContainerView.backgroundColor = .lightGray
        imageContainerView.layer.cornerRadius = 5
        rightView = imageContainerView
        rightViewMode = .always
        self.tintColor = .lightGray
    }
}

//MARK:- UITextView
extension UITextView {
    func applyAlingment(){
        let languageCode = UserDefaults.standard
        
        if let lang = languageCode.object(forKey: "language") as? String{
            if lang == "ar" {
                self.textAlignment = .right
            }else{
                self.textAlignment = .left
            }
        }else{
            self.textAlignment = .natural
        }
    }
}

//MARK:- UIButton
extension UIButton {
    
    func initializeBtn(with title: String) {
        setTitle(title, for: .normal)
        if title == "Delete Account".localized {
            applyCorner1()
        }else{
        applyCorner()
        }
    }
    
    func applyCorner() {
        layer.cornerRadius = 5
        layer.masksToBounds = true
        setTitleColor(.white, for: .normal)
        backgroundColor = Colors.ACCENT_COLOR
        #if DEMO
        setTitleColor(Colors.BACKGROUND_CELL, for: .normal)
        #endif
    }
    func applyCorner1() {
        layer.cornerRadius = 5
        layer.masksToBounds = true
        setTitleColor(.white, for: .normal)
        backgroundColor = .red
        #if DEMO
        setTitleColor(Colors.BACKGROUND_CELL, for: .normal)
        #endif
    }
    func applyRoundCorner() {
        layer.cornerRadius = self.layer.frame.size.width/2;
        layer.masksToBounds = true
    }
}

//MARK:- UIView
extension UIView {
    
    func applyGradient(colours: [UIColor]) -> Void {
        self.applyGradient(colours: colours, locations: nil)
    }
    
    func applyGradient(colours: [UIColor], locations: [NSNumber]?) -> Void {
        let gradient: CAGradientLayer = CAGradientLayer()
        gradient.frame = self.bounds
        gradient.colors = colours.map { $0.cgColor }
        gradient.locations = locations
        self.layer.addSublayer(gradient)
    }
    
    func applyGradientToTopView(colours: [UIColor], locations: [NSNumber]?) -> Void {
        let gradient: CAGradientLayer = CAGradientLayer()
        gradient.frame = self.bounds
        gradient.colors = colours.map { $0.cgColor }
        gradient.locations = locations
        self.layer.insertSublayer(gradient, at: 0)
    }
    
    func shadowBorder() {
        self.layer.shadowColor = UIColor(userInterfaceStyleDarkColor: .white, defaultColor: .black).withAlphaComponent(0.3).cgColor
        self.layer.shadowOpacity = 1.0
        self.layer.shadowOffset = CGSize(width: 0, height: 2.0)
        self.layer.shadowRadius = 5
        self.layer.masksToBounds = false
    }
    
    func shadowBorderWithCorner(radius: CGFloat = 5) {
        shadowBorder()
        self.layer.cornerRadius = radius
    }
}

extension UIView {
    
    fileprivate struct AssociatedObjectKeys {
        static var tapGestureRecognizer = "MyAssociatedObjectKeyForTapGesture"
    }
    
    fileprivate typealias Action = (() -> Void)?
    
    fileprivate var tapGestureRecognizerAction: Action? {
        set {
            if let newValue = newValue {
                objc_setAssociatedObject(self, &AssociatedObjectKeys.tapGestureRecognizer, newValue, objc_AssociationPolicy.OBJC_ASSOCIATION_RETAIN)
            }
        }
        get {
            let tapGestureRecognizerActionInstance = objc_getAssociatedObject(self, &AssociatedObjectKeys.tapGestureRecognizer) as? Action
            return tapGestureRecognizerActionInstance
        }
    }
    
    public func addTapGestureRecognizer(action: (() -> Void)?) {
        self.isUserInteractionEnabled = true
        self.tapGestureRecognizerAction = action
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(handleTapGesture))
        self.addGestureRecognizer(tapGestureRecognizer)
    }
    
    @objc
    fileprivate func handleTapGesture(sender: UITapGestureRecognizer) {
        if let action = self.tapGestureRecognizerAction {
            action?()
        } else {
            print("no action")
        }
    }
}
//MARK:- UITableView
extension UITableView {
    func reloadDataWithAutoSizingCellWorkAround() {
  
      
            
     self.setNeedsLayout()
     self.layoutIfNeeded()
     self.reloadData()

    }
}

//MARK:- UIColor
extension UIColor {
    func HexToColor(hexString: String, alpha:CGFloat? = 1.0) -> UIColor {
        // Convert hex string to an integer
        let hexint = Int(self.intFromHexString(hexStr: hexString))
        let red = CGFloat((hexint & 0xff0000) >> 16) / 255.0
        let green = CGFloat((hexint & 0xff00) >> 8) / 255.0
        let blue = CGFloat((hexint & 0xff) >> 0) / 255.0
        let alpha = alpha!
        // Create color object, specifying alpha as well
        let color = UIColor(red: red, green: green, blue: blue, alpha: alpha)
        return color
    }
    
    func intFromHexString(hexStr: String) -> UInt32 {
        var hexInt: UInt32 = 0
        // Create scanner
        let scanner: Scanner = Scanner(string: hexStr)
        // Tell scanner to skip the # character
        scanner.charactersToBeSkipped = NSCharacterSet(charactersIn: "#") as CharacterSet
        // Scan hex value
        scanner.scanHexInt32(&hexInt)
        return hexInt
    }
}

//MARK:- UINavigationBar
extension UINavigationBar {
    /// Applies a background gradient with the given colors
    func applyNavigationGradient( colors : [UIColor]) {
        var frameAndStatusBar: CGRect = self.bounds
        frameAndStatusBar.size.height += 20 // add 20 to account for the status bar
        setBackgroundImage(UINavigationBar.gradient(size: frameAndStatusBar.size, colors: colors), for: .default)
    }
    
    /// Creates a gradient image with the given settings
    static func gradient(size : CGSize, colors : [UIColor]) -> UIImage? {
        // Turn the colors into CGColors
        let cgcolors = colors.map { $0.cgColor }
        
        // Begin the graphics context
        UIGraphicsBeginImageContextWithOptions(size, true, 0.0)
        
        // If no context was retrieved, then it failed
        guard let context = UIGraphicsGetCurrentContext() else { return nil }
        
        // From now on, the context gets ended if any return happens
        defer { UIGraphicsEndImageContext() }
        
        // Create the Coregraphics gradient
        var locations : [CGFloat] = [0.0, 1.0]
        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: cgcolors as NSArray as CFArray, locations: &locations) else { return nil }
        
        // Draw the gradient
        context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: size.width, y: 0.0), options: [])
        
        // Generate the image (the defer takes care of closing the context)
        return UIGraphicsGetImageFromCurrentImageContext()
    }
}

//MARK:- UISearchBar
extension UISearchBar {
    
    private var textField: UITextField? {
        return subviews.first?.subviews.compactMap { $0 as? UITextField }.first
    }
    
    private var activityIndicator: UIActivityIndicatorView? {
        return textField?.leftView?.subviews.compactMap{ $0 as? UIActivityIndicatorView }.first
    }
    
    var isLoading: Bool {
        get {
            return activityIndicator != nil
        } set {
            if newValue {
                if activityIndicator == nil {
                    let newActivityIndicator = UIActivityIndicatorView(style: .gray)
                    newActivityIndicator.transform = CGAffineTransform(scaleX: 0.7, y: 0.7)
                    newActivityIndicator.startAnimating()
                    newActivityIndicator.color = Colors.ACCENT_COLOR
                    newActivityIndicator.backgroundColor = UIColor.white
                    textField?.leftView?.addSubview(newActivityIndicator)
                    let leftViewSize = textField?.leftView?.frame.size ?? CGSize.zero
                    newActivityIndicator.center = CGPoint(x: leftViewSize.width/2, y: leftViewSize.height/2)
                }
            } else {
                activityIndicator?.removeFromSuperview()
            }
        }
    }
}

//MARK:- Box Binding

class Box<T> {
    typealias Listener = (T) ->Void
    var value: T {
        didSet {
            listener?(value)
        }
    }
    var listener: Listener?
    
    init(_ data: T) {
        value = data
    }
    
    func bind(listener: @escaping Listener) {
        self.listener = listener
        listener(value)
    }
}

//MARK:- URL
extension URL {
    var typeIdentifier: String? {
        return (try? resourceValues(forKeys: [.typeIdentifierKey]))?.typeIdentifier
    }
    var localizedName: String? {
        return (try? resourceValues(forKeys: [.localizedNameKey]))?.localizedName
    }
}


//+ (UIColor *)colorWithUserInterfaceStyleDarkColor:(UIColor *)darkColor
//defaultColor:(UIColor *)defaultColor {
//    #if MDC_AVAILABLE_SDK_IOS(13_0)
//    if (@available(iOS 13.0, *)) {
//        return [UIColor
//                colorWithDynamicProvider:^UIColor *_Nonnull(UITraitCollection *_Nonnull traitCollection) {
//                if (traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
//                return darkColor;
//                } else {
//                return defaultColor;
//                }
//                }];
//    } else {
//        return defaultColor;
//    }
//    #else
//    return defaultColor;
//    #endif  // MDC_AVAILABLE_SDK_IOS(13_0)
//}


struct Defaults {
    enum Key: String {
       
        case addToCart = "addToCart"
        case isShowAlert = "isShowAlert"
    }
        static var addToCart: Int {
            get {
                let addToCart = UserDefaults.standard.integer(forKey: Key.addToCart.rawValue)
                return addToCart
            }
            set {
                UserDefaults.standard.set(newValue, forKey: Key.addToCart.rawValue)
                UserDefaults.standard.synchronize()
            }
        }
        
        static var isShowAlert: Bool {
            get {
                let isShowAlert = UserDefaults.standard.bool(forKey: Key.isShowAlert.rawValue)
                return isShowAlert
            }
            set {
                UserDefaults.standard.set(newValue, forKey: Key.isShowAlert.rawValue)
                UserDefaults.standard.synchronize()
            }
        }
    }
extension UserDefaults {

    public func optionalInt(forKey defaultName: String) -> Int? {
        let defaults = self
        if let value = defaults.value(forKey: defaultName) {
            return value as? Int
        }
        return nil
    }

    public func optionalBool(forKey defaultName: String) -> Bool? {
        let defaults = self
        if let value = defaults.value(forKey: defaultName) {
            return value as? Bool
        }
        return nil
    }
}
