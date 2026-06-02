//
//  ShipmentController.swift
//  OpenCartMpV3
//
//  Created by kunal on 20/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//

import UIKit

class ShipmentController: UIViewController {
    //MARK:- @IBOutlets
    @IBOutlet weak var ParentView: UIView!
    @IBOutlet weak var billingView: UIView!
    @IBOutlet weak var line1: UILabel!
    
    @IBOutlet weak var shippingView: UIView!
    @IBOutlet weak var line2: UILabel!
    @IBOutlet weak var line3: UILabel!
    @IBOutlet weak var shipmentView: UIView!
    @IBOutlet weak var line4: UILabel!
    @IBOutlet weak var line5: UILabel!
    @IBOutlet weak var paymentView: UIView!
    @IBOutlet weak var line6: UILabel!
    @IBOutlet weak var line7: UILabel!
    @IBOutlet weak var reviewView: UIView!
    @IBOutlet weak var line8: UILabel!
    
    @IBOutlet weak var errorText: UILabel!
    @IBOutlet weak var billingLabel: UILabel!
    @IBOutlet weak var shippingLabel: UILabel!
    @IBOutlet weak var shipmentLabel: UILabel!
    @IBOutlet weak var paymentLabel: UILabel!
    @IBOutlet weak var reviewLabel: UILabel!
    
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var shippingTableView: UITableView!
    @IBOutlet weak var continueButton: UIButton!
    
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var view3: UIView!
    @IBOutlet weak var view4: UIView!
    @IBOutlet weak var view5: UIView!

    //MARK:- Properties
   // var shipmentMethod:String = ""
    let defaults = UserDefaults.standard;
    var shipmentMethodViewModel:ShipmentMethodViewModel!
    var paymentMethodViewModel :PaymentMethodViewModel!
    var isPulse:Bool = false
    var myCartViewModel:CartViewModel!
    var isTabbyAvailable = true
    var tabbyRejectionKey : String  = ""
    var arrayOfSellerIds : [String] = []
    var arrayOfShippingString : [String] = []
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "shipment".localized
        
        self.continueButton.layer.addBasicShadow(cornerRadius: 15)
       // self.changeAddressButton.titleEdgeInsets = UIEdgeInsets(top: 0,left: 10,bottom: 0,right: 10)
      //  signInView.layer.addBasicShadow(cornerRadius: 10)
        
        shippingTableView.register(UINib(nibName: "PaymentTableViewCell", bundle: nil),
                                   forCellReuseIdentifier: "PaymentTableViewCell")
        shippingTableView.register(UINib(nibName: "CommentCell", bundle: nil),
                                   forCellReuseIdentifier: "CommentCell")
        shippingTableView.rowHeight = UITableView.automaticDimension
        shippingTableView.estimatedRowHeight = 50
        shippingTableView.separatorColor = UIColor.clear
        
        setUpView()
        
        billingLabel.text = "billingadd".localized
        shippingLabel.text = "shippingadd".localized
        paymentLabel.text = "payment".localized
        shipmentLabel.text = "shipment".localized
        reviewLabel.text = "reviews".localized
        isPulse = false
    }
    
    private func setUpView() {
        line1.backgroundColor = UIColor(named: "select")
        line2.backgroundColor = UIColor(named: "select")
        line3.backgroundColor = UIColor(named: "select")
        line4.backgroundColor = UIColor(named: "select")
        line5.backgroundColor = UIColor(named: "select")
        line6.backgroundColor = UIColor(named: "select")
        line7.backgroundColor = UIColor(named: "select")
        line8.backgroundColor = UIColor(named: "select")
        
        applyCorner(views: [
            billingView,
            shippingView,
            shipmentView,
            paymentView,
            reviewView
        ])
        
        billingView.layer.borderWidth = 2.0
        billingView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        billingView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        
        shippingView.layer.borderWidth = 2.0
        shippingView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        shippingView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        
        shipmentView.layer.borderWidth = 2.0
        shipmentView.layer.backgroundColor = UIColor.white.cgColor
        shipmentView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        
        
        
        continueButton.initializeBtn(with: "continue".localized)
    }
    
    fileprivate func applyCorner(views: [UIView]) {
        if views.isEmpty { return }
        for view in views {
            view.layer.cornerRadius = 10
            view.layer.masksToBounds = true
        }
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        billingView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        billingView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        
        shippingView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        shippingView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        
        shipmentView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
    }
    
    override func viewDidAppear(_ animated: Bool) {
        if !isPulse{
            NetworkManager.sharedInstance.ApplyPulseAnimation(parentView: self.view3, childView: self.shipmentView)
            isPulse = true
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        if GlobalVariables.CurrentIndex <= 3{
            if sharedPrefrence.object(forKey: "customer_id") != nil{
                print("---------- my cart ammount ------")
                print( MyCart.tabbyData.totalAmount  )
              self.tabbyIntegration(postalCode:  MyCart.tabbyData.postalCode ,
                                      city: MyCart.tabbyData.city ,
                                      itemsCount: MyCart.tabbyData.itemsCount ,
                                      cardId: MyCart.tabbyData.cardId ,
                                      clientEmail: MyCart.tabbyData.clientEmail ,
                                      clientPhone:  MyCart.tabbyData.clientPhone ,
                                      clientName: MyCart.tabbyData.clientName ,
                                      totalAmount:  MyCart.tabbyData.totalAmount ,
                                      address: MyCart.tabbyData.address,
                                      allItemsString: MyCart.tabbyData.allItemsString,
                                      productsArray: MyCart.tabbyData.productsArray)
                
                let shippingNavigationController = self.tabBarController?.viewControllers?[1]
                let nav = shippingNavigationController as! UINavigationController;
                let shippingViewController = nav.viewControllers[0] as! ShippingInformation
                shipmentMethodViewModel = shippingViewController.shipmentMethodViewModel;
             //   shipmentMethod = ""
                self.doFurtherWork()
            } else {
                let billingNavigationController = self.tabBarController?.viewControllers?[0]
                let navBilling = billingNavigationController as! UINavigationController;
                let billingViewController = navBilling.viewControllers[0] as! BillingInformation
                
                if billingViewController.billingShippingSameFlag == "1"{
                    shipmentMethodViewModel = billingViewController.shipmentMethodViewModel;
                  //  shipmentMethod = ""
                    self.doFurtherWork()
                }
                else{
                    let shippingNavigationController = self.tabBarController?.viewControllers?[1]
                    let nav = shippingNavigationController as! UINavigationController;
                    let shippingViewController = nav.viewControllers[0] as! ShippingInformation
                    shipmentMethodViewModel = shippingViewController.shipmentMethodViewModel;
                //    shipmentMethod = ""
                    self.doFurtherWork()
                }
            }
        }
    }
    
    //MARK:- @IBActions
    @IBAction func closeController(_ sender: UIBarButtonItem) {
        GlobalVariables.proceedToCheckOut = false
        self.dismiss(animated: true)
    }
    
    @IBAction func billingClick(_ sender: UITapGestureRecognizer) {
        self.tabBarController!.selectedIndex = 0
    }
    
    @IBAction func shippingClick(_ sender: UITapGestureRecognizer) {
        self.tabBarController!.selectedIndex = 1
    }
    
    @IBAction func continueClick(_ sender: UIButton) {
        
        if self.shipmentMethodViewModel.getShipmentMethod.count > 0{
            
            for i in self.shipmentMethodViewModel.getShipmentMethod {
           
                if !arrayOfShippingString.contains(i.shipmentCode ?? "" ) {
                    self.arrayOfShippingString.append(i.shipmentCode ?? "" )
                }
            }
            callingHttppApi()
        }
    }
   
    //MARK:- API call
    func callingHttppApi(){
        self.view.isUserInteractionEnabled = false
        self.activityIndicator.startAnimating()
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId
        requstParams["function"] = "paymentMethod"
        requstParams["shipping_method"] =  self.arrayOfShippingString
        requstParams["comment"] = self.shipmentMethodViewModel.commentMessage
        
        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self){success,responseObject in
            if success == 1 {
                let dict = responseObject as! NSDictionary;
                if let errorKey = dict.object(forKey: "fault") as? Bool,
                   errorKey {
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                        self.callingHttppApi()
                    }
                } else {
                    self.view.isUserInteractionEnabled = true
                    self.activityIndicator.stopAnimating()
                    self.paymentMethodViewModel = PaymentMethodViewModel(data:JSON(responseObject as! NSDictionary))
                    self.paymentMethodViewModel.isTabbyAvilable = self.isTabbyAvailable
                    self.paymentMethodViewModel.TabbyRejectionKey = self.tabbyRejectionKey
                    self.tabBarController?.tabBar.items?[3].isEnabled = true
                    GlobalVariables.CurrentIndex = 4;
                    self.tabBarController!.selectedIndex = 3
                    
                }
            }else if success == 2{
                self.activityIndicator.stopAnimating()
                self.callingHttppApi();
            }
        }
    }
    
    
    func tabbyIntegration (postalCode : String , city : String , itemsCount : Int , cardId : String , clientEmail : String , clientPhone : String  , clientName : String  , totalAmount : Double  , address : String  , allItemsString : [String],productsArray:[OrderItem]) {
        let customerPayment = Payment(
              amount: totalAmount.removeZerosFromEnd() ,
              currency: "SAR",
              description:  allItemsString.joined(separator: " + ") ,
              buyer: Buyer(
                  email: clientEmail ,
                  phone: clientPhone ,
                  name: clientName ,
                  dob: nil
              ),
              
            //  "2022-08-24T14:15:22Z"
              buyer_history: BuyerHistory(registered_since: MyCart.tabbyData.addedAt , loyalty_level: MyCart.tabbyData.loyality == false ? 0 : 1 ),
              order: Order(
                  reference_id: cardId ,
                  items: productsArray
              ),
              order_history:[OrderHistoryTabby(purchased_at: Date().iso8601withFractionalSeconds , amount: totalAmount.removeZerosFromEnd(),
              payment_method: nil, status: .new, buyer: Buyer(
              email: clientEmail ,
              phone: clientPhone ,
              name: clientName ,
              dob: nil),
              items: nil, shipping_address: ShippingAddress(
                                address: address ,
                                city: city ,
                                zip: postalCode
                            ))],
              shipping_address: ShippingAddress(
                  address: address ,
                  city: city ,
                  zip: postalCode
              )
          )
        guard  let lang =  UserDefaults.standard.string(forKey: "language") else { return }
        
        let myTestPayment = TabbyCheckoutPayload(merchant_code: "bigcartapp", lang:  lang == "ar" ? "ar" : "en" , payment: customerPayment)
          print( Date().iso8601withFractionalSeconds)
          print("🚀🚀🚀🚀\(customerPayment)")
          print(myTestPayment)
          TabbySDK.shared.configure(forPayment: myTestPayment ) { result in
                 switch result {
                 case .success(let s):
                     print("----- tabby result ---- ")
                     print(result)
                     
                     if s.status == .rejected {
                         self.tabbyRejectionKey = s.rejectionReson ?? ""
                         self.isTabbyAvailable = false
                     }else if (s.status == .created){
                         if (s.tabbyProductTypes.contains(.installments)) {
                             self.isTabbyAvailable = true
                         }
                     }
                 case .failure(let error):
                     // Do something when Tabby checkout session POST requiest failed
                     UserDefaults.standard.setValue( "" , forKey: "tabbyPaymentId")
                     print(" ❌tabby error ❌")
                     print("🚀🚀🚀🚀\(customerPayment)")
                     print(error)
                     self.isTabbyAvailable = false
//                     self.presentErrorScreen(error: "")
                 }
             }
      }
    
    func doFurtherWork(){
      
        if self.shipmentMethodViewModel.getShipmentMethod.count > 0{
            shippingTableView.dataSource = self
            shippingTableView.delegate = self
            
            //// bydefauly un selected all and disable buttons
//            arrayOfSellerIds.removeAll()
//            for (indexx,_) in shipmentMethodViewModel.getShipmentMethod.enumerated() {
//                shipmentMethodViewModel.getShipmentMethod[indexx].selected = false
//            }
            self.continueButton.isEnabled = false
            self.continueButton.backgroundColor = UIColor.lightGray
            ///***///
            shippingTableView.reloadData()
            //Comment this for now
//            if self.shipmentMethodViewModel.errorMessage != "" { // here server error for continue
//                self.errorText.text = self.shipmentMethodViewModel.errorMessage
//                self.continueButton.isEnabled = false
//                self.continueButton.backgroundColor = UIColor.lightGray
//            } else {
//                self.errorText.text = ""
//                self.continueButton.backgroundColor = UIColor.black
//                self.continueButton.isEnabled = true
//            }
            
            
        }else{
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message: NetworkManager.sharedInstance.language(key: "noshipment"), preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                self.tabBarController!.selectedIndex = 1
                
            })
            AC.addAction(okBtn)
            self.present(AC, animated: true, completion:nil)
        }
    }
    
    @objc
    func writeComment(textField: UITextField) {
        shipmentMethodViewModel.commentMessage = textField.text!
        
    }
}

//MARK:- TableView Methods
extension ShipmentController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if section == 0{
            return shipmentMethodViewModel.getShipmentMethod.count
        }else{
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0{
            let cell:PaymentTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PaymentTableViewCell") as! PaymentTableViewCell
            
       
            
            let costText = shipmentMethodViewModel.getShipmentMethod[indexPath.row].shipmentCost ?? ""
            let productName = shipmentMethodViewModel.getShipmentMethod[indexPath.row].shipNewTitle ?? ""
            let productTitle =  shipmentMethodViewModel.getShipmentMethod[indexPath.row].shipmentTitle.stripOutHtml() ?? ""
            let mainText =  productName + "\n" +  productTitle  +  "\n" + costText
            let range = (mainText as NSString).range(of: costText )
            let titleRange = (mainText as NSString).range(of: productName )
            let shipentTypeRange =  (mainText as NSString).range(of: productTitle )
            let mutableAttributedString = NSMutableAttributedString.init(string: mainText)
            mutableAttributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.systemGreen, range: range)

            mutableAttributedString.addAttribute(NSAttributedString.Key.font, value: UIFont(name: "URWDINArabic-Bold", size: 12 )!  , range: titleRange)
            mutableAttributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.darkGray, range: titleRange)
            mutableAttributedString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.darkGray, range: shipentTypeRange)
            
            cell.methodDescription.attributedText = mutableAttributedString
            
            cell.paymentIconWidth.constant = 0
            

            if self.shipmentMethodViewModel.errorMessage == ""  {
                
                cell.roundImageView.backgroundColor =  shipmentMethodViewModel.getShipmentMethod[indexPath.row].selected ?  UIColor(named: "MainColor") :   .white
            } else {
                cell.roundImageView.backgroundColor = .white
            }
               

            return cell
        }else{
            let cell:CommentCell = tableView.dequeueReusableCell(withIdentifier: "CommentCell") as! CommentCell
            cell.commentField.addTarget(self, action: #selector(self.writeComment), for: UIControl.Event.editingChanged)
            cell.commentField.text = self.shipmentMethodViewModel.commentMessage
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        
        if self.shipmentMethodViewModel.errorMessage == "" {
            
            
//            let Id = shipmentMethodViewModel.getShipmentMethod[indexPath.row].shipSeellerId
//            
//            arrayOfSellerIds
            ///1. ONLY WHEN INITALLY NOT SELECTED
            if !shipmentMethodViewModel.getShipmentMethod[indexPath.row].selected {
                
                
                
                ///2. select the selected index
                shipmentMethodViewModel.getShipmentMethod[indexPath.row].selected = true
                
                ///3. check if similar sellerid with different index have selected then un select that
                let Id = shipmentMethodViewModel.getShipmentMethod[indexPath.row].shipSeellerId
                
                for (indexx, shipment) in shipmentMethodViewModel.getShipmentMethod.enumerated() {
                    
                    if shipment.selected && Id == shipment.shipSeellerId ?? "" && indexx != indexPath.row {
                        shipmentMethodViewModel.getShipmentMethod[indexx].selected = false
                    }
                }
                
            } else {
                shipmentMethodViewModel.getShipmentMethod[indexPath.row].selected = false
            }
            
            
            ///3. CHECK IF FROM SIMILAR SELLER IDs, SELECT ONLY ONE AND FOR OTHERS SELECT ALL
            
            let state = checkShipmentSelection(models: shipmentMethodViewModel.getShipmentMethod)
            if state {
                self.continueButton.backgroundColor = UIColor.black
                self.continueButton.isEnabled = true
                
            }else {
                self.continueButton.isEnabled = false
                self.continueButton.backgroundColor = UIColor.lightGray
            }

            
//            shipmentMethodViewModel.getShipmentMethod[indexPath.row].selected =  shipmentMethodViewModel.getShipmentMethod[indexPath.row].selected ?  false : true
//            if shipmentMethodViewModel.getShipmentMethod.allSatisfy({ $0.selected == true }) {
//                self.continueButton.backgroundColor = UIColor.black
//                self.continueButton.isEnabled = true
//                
//            }else {
//                self.continueButton.isEnabled = false
//                self.continueButton.backgroundColor = UIColor.lightGray
//            }
        }
        self.shippingTableView.reloadData()
    }
    
    
    func checkShipmentSelection(models: [ShipmentMethodModel]) -> Bool {
        // Check if all objects have selected = true
        let allSelected = models.allSatisfy { $0.selected }
        if allSelected {
            return true
        }

        // Group by shipSeellerId and ensure at least one object in each group is selected
        let groupedBySellerId = Dictionary(grouping: models, by: { $0.shipSeellerId })
        
        for (_, group) in groupedBySellerId {
            if !group.allSatisfy({ !$0.selected }) {
                continue
            } else {
                return false
            }
        }

        // If all grouped conditions are satisfied, return true
        return true
    }
    
    
    
}










extension Date.ISO8601FormatStyle {
    static let iso8601withFractionalSeconds: Self = .init(includingFractionalSeconds: true)
}
extension ParseStrategy where Self == Date.ISO8601FormatStyle {
    static var iso8601withFractionalSeconds: Date.ISO8601FormatStyle { .iso8601withFractionalSeconds }
}
extension FormatStyle where Self == Date.ISO8601FormatStyle {
    static var iso8601withFractionalSeconds: Date.ISO8601FormatStyle { .iso8601withFractionalSeconds }
}
extension Date {

    init(iso8601withFractionalSeconds parseInput: ParseStrategy.ParseInput) throws {
        try self.init(parseInput, strategy: .iso8601withFractionalSeconds)
    }

    var iso8601withFractionalSeconds: String {
        formatted(.iso8601withFractionalSeconds)
    }
}
extension String {
    func iso8601withFractionalSeconds() throws -> Date {
        try .init(iso8601withFractionalSeconds: self)
    }
}
extension JSONDecoder.DateDecodingStrategy {
    static let iso8601withFractionalSeconds = custom {
        try .init(iso8601withFractionalSeconds: $0.singleValueContainer().decode(String.self))
    }
}
extension JSONEncoder.DateEncodingStrategy {
    static let iso8601withFractionalSeconds = custom {
        var container = $1.singleValueContainer()
        try container.encode($0.iso8601withFractionalSeconds)
    }
}
extension ShipmentController  {
    func changeTextColor (text : String) -> NSMutableAttributedString {
        var myMutableString = NSMutableAttributedString()

        myMutableString = NSMutableAttributedString(string: text  )

        myMutableString.setAttributes([NSAttributedString.Key.font : UIFont(name: "HelveticaNeue-Light", size: CGFloat(17.0))!
                                       , NSAttributedString.Key.foregroundColor : UIColor(red: 232 / 255.0, green: 117 / 255.0, blue: 40 / 255.0, alpha: 1.0)], range: NSRange(location:12,length:8)) // What ever range you want to give

        return  myMutableString
    }
}
extension String {

    func stripOutHtml() -> String? {
        do {
            guard let data = self.data(using: .unicode) else {
                return nil
            }
            let attributed = try NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding: String.Encoding.utf8.rawValue], documentAttributes: nil)
            return attributed.string
        } catch {
            return nil
        }
    }
}
