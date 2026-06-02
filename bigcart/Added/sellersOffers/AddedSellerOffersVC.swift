//
//  AddedSellerOffersVC.swift
//  bigcart
//
//  Created by Reham Ayman on 01/11/2023.
//

import UIKit

class AddedSellerOffersVC: UIViewController, UITableViewDelegate, UITableViewDataSource {
 
    var offers : JSON = []
    var mainPrice : String = ""
    var action: ((Int) -> Void)?
    
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var tableView: UITableView!
    
    
  
    override func viewDidLoad() {
        super.viewDidLoad()
        view.initialPresentScreen()
        self.mainView.layer.addBasicShadow(cornerRadius: 20)
        tableView.delegate = self
        tableView.dataSource = self
       
    }
    

    @IBAction func dismiss(_ sender: UIButton) {
        self.dismiss(animated: true )
    }
    
    
    
//MARK: - TABLE VIEW METHODS
    
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.offers.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "addedOffersCell", for: indexPath) as! addedOffersCell
        let item = offers[indexPath.row]
        cell.sellerName.text = item["seller_name"].stringValue
        cell.price.text = item["price_new"].stringValue
        let sellerImageString = item["seller_avatar"].stringValue
            
        if  let sellerImageUrl = URL(string: sellerImageString) {
            cell.selllerImage.loadImageFrom(url: sellerImageString )
        }
        
        var currentPriceVal = 0.0
        var oldPriceVal = 0.0
        if let currentPrice = extractPrice(from: item["price_new"].stringValue) {
            print("Extracted price: \(currentPrice)")
            currentPriceVal = currentPrice
        }

        if let oldPrice = extractPrice(from: self.mainPrice) {
            print("Extracted price: \(oldPrice)")
            oldPriceVal = oldPrice
        }
        
        if oldPriceVal >= currentPriceVal {
            cell.oldPrice.isHidden = false
        } else {
            cell.oldPrice.isHidden = true
        }
        
        
        let attributeString = NSMutableAttributedString(string: self.mainPrice)
        attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributeString.length))
        cell.oldPrice.textColor = UIColor.gray
        cell.oldPrice.attributedText = attributeString
        
        cell.addToCart.addTapGestureRecognizer {
            print("hello there iam a seller name : \(cell.sellerName.text ?? "" )")
            self.action?(indexPath.row)
           
        }
         
        
        return cell
    }
    
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    
    func extractPrice(from priceString: String) -> Double? {
        // Create a regular expression to match the numeric part before any non-numeric characters
        let regex = try! NSRegularExpression(pattern: "^\\d+\\.\\d+|\\d+", options: [])
        
        if let match = regex.firstMatch(in: priceString, options: [], range: NSRange(location: 0, length: priceString.utf16.count)) {
            // Extract the matched value as a substring
            let matchedString = (priceString as NSString).substring(with: match.range)
            // Convert the matched string to Double
            return Double(matchedString)
        }
        return nil
    }
 
    
}
