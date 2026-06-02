//
//  OrderReview.swift
//  OpenCartMpV3
//
//  Created by kunal on 20/12/17.
//  Copyright © 2017 kunal. All rights reserved.
//





import UIKit
import PaymentSDK

import TamaraSDK


class OrderReview: UIViewController {
 
    

    
    //MARK:- Outlets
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
    
    @IBOutlet weak var billingLabel: UILabel!
    @IBOutlet weak var shippingLabel: UILabel!
    @IBOutlet weak var shipmentLabel: UILabel!
    @IBOutlet weak var paymentLabel: UILabel!
    @IBOutlet weak var reviewLabel: UILabel!
    
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var view2: UIView!
    @IBOutlet weak var view3: UIView!
    @IBOutlet weak var view4: UIView!
    @IBOutlet weak var view5: UIView!
    
    @IBOutlet weak var orderReviewTableView: UITableView!
    @IBOutlet weak var continueButton: UIButton!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    
    //MARK:- Properties
    var orderReviewViewModel:OrderReviewViewModel!
    var dynamicCellHeight:CGFloat = 0
    var dynamicSummaryHeight:CGFloat = 0
    let defaults = UserDefaults.standard;
    var successMessage:String = ""
    var isShipmentThere:Bool = true
    var paymentCode:String = ""
    var isPulse:Bool = false
    var orderStatus = false
    let htmlString = ""
    
    var tabbySesstionId : String = ""
    var tabbyPaymentId : String = ""
    var timer = Timer()
    var returnedStatus  : String = ""
    
  
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationItem.title = "ordersummary".localized
        self.orderReviewTableView.layer.addBasicShadow(cornerRadius: 10 )
        setUpView()
        settingUpTableView()
        billingLabel.text = "billingadd".localized
        shippingLabel.text = "shippingadd".localized
        paymentLabel.text = "payment".localized
        shipmentLabel.text = "shipment".localized
        reviewLabel.text = "reviews".localized
        isPulse = false
    }
    
    
    
    override func viewDidAppear(_ animated: Bool) {
        if !isPulse{
            NetworkManager.sharedInstance.ApplyPulseAnimation(parentView: self.view5, childView: self.reviewView)
            isPulse = true
        }
        let billingNavigationController = self.tabBarController?.viewControllers?[0]
        let navigation = billingNavigationController as! UINavigationController;
        let billingController = navigation.viewControllers[0] as! BillingInformation
        if billingController.billingAddressViewModel.isShippingRequired == 1{
            self.isShipmentThere = true
        }else{
            self.isShipmentThere = false
        }
        let paymentNavigationController = self.tabBarController?.viewControllers?[3]
        let nav = paymentNavigationController as! UINavigationController;
        let paymentViewController = nav.viewControllers[0] as! PaymentController
        orderReviewViewModel = paymentViewController.orderReviewViewModel;
        paymentCode = paymentViewController.paymentId
        self.doSetup()
    }
    
    
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        billingView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        billingView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        shippingView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        shippingView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        shipmentView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        shipmentView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        paymentView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        paymentView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        reviewView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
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
        shipmentView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        shipmentView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        
        paymentView.layer.borderWidth = 2.0
        paymentView.layer.backgroundColor = UIColor(named: "MainColor")?.cgColor
        paymentView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        
        reviewView.layer.borderWidth = 2.0
        reviewView.layer.backgroundColor = UIColor.white.cgColor
        reviewView.layer.borderColor = UIColor(named: "MainColor")?.cgColor
        continueButton.layer.addBasicShadow(cornerRadius: 15 )
        continueButton.initializeBtn(with: "continue".localized)
    }
    
    fileprivate func applyCorner(views: [UIView]) {
        if views.isEmpty { return }
        for view in views {
            view.layer.cornerRadius = 10
            view.layer.masksToBounds = true
        }
    }
    
    private func settingUpTableView() {
        orderReviewTableView.register(UINib(nibName: "ItemListTableViewCell", bundle: nil), forCellReuseIdentifier: "ItemListTableViewCell")
        orderReviewTableView.register(UINib(nibName: "OrderSummaryCell", bundle: nil), forCellReuseIdentifier: "OrderSummaryCell")
        orderReviewTableView.register(UINib(nibName: "AddressesTableViewCell", bundle: nil), forCellReuseIdentifier: "AddressesTableViewCell")
        orderReviewTableView.register(UINib(nibName: "PriceCellTableViewCell", bundle: nil), forCellReuseIdentifier: "PriceCellTableViewCell")
        
        orderReviewTableView.rowHeight = UITableView.automaticDimension
        self.orderReviewTableView.estimatedRowHeight = 50
        orderReviewTableView.separatorColor = UIColor.clear
    }
    
    func doSetup(){
        orderReviewTableView.dataSource = self
        orderReviewTableView.delegate = self
        orderReviewTableView.reloadData()
    }
    
    //MARK:- IBActions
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
    
    @IBAction func shipmentClick(_ sender: UITapGestureRecognizer) {
        self.tabBarController!.selectedIndex = 2
    }
    
    @IBAction func paymentClick(_ sender: UITapGestureRecognizer) {
        self.tabBarController!.selectedIndex = 3
    }
    
    @IBAction func continueClick(_ sender: UIButton) {
        
       
        
        //MARK: - HRER THE PAYMENT SDK INTERACT
        
        print("========== total cost  =========")
        print( orderReviewViewModel.total)
        print("========== orderId  =========")
        print( orderReviewViewModel.orderId)
        print("========== clientEmail  =========")
        print(orderReviewViewModel.email)
        print("========== client phone  =========")
        print(orderReviewViewModel.phone)
        print("========== client name  =========")
        print(orderReviewViewModel.name)
        print("========== client postalCode  =========")
        print(orderReviewViewModel.postalCode)
        print("========== client shipping city  =========")
        print(orderReviewViewModel.city)
        print("========== client shipping zone  =========")
        print(orderReviewViewModel.zone)
        print("========== billing address =========")
        print(orderReviewViewModel.billingAddress)
        print("========== payment code  =========")
        print(paymentCode)
        print("========== payment url   =========")
        print(orderReviewViewModel.paymentURL)
        print("========== first products id  =========")
        print(orderReviewViewModel.getTotalProducts.first?.productId ?? "")
        
        // paytabs_mada // paytabs_creditcard  // paytabs_stcpay // paytabs_applepay // tabby_installments // tamarapay
        
     
        let totalCost = orderReviewViewModel.total
        if paymentCode == "tabby_installments" {
            
        // tabby integration
            
            
            self.tabbyIntegration(postalCode: orderReviewViewModel.postalCode ,
                                  city: orderReviewViewModel.city ,
                                  itemsCount: orderReviewViewModel.getTotalProducts.count ,
                                  cardId: orderReviewViewModel.orderId ,
                                  clientEmail: orderReviewViewModel.email ,
                                  clientPhone:  orderReviewViewModel.phone ,
                                  clientName: orderReviewViewModel.name ,
                                  totalAmount:  totalCost ,
                                  address: orderReviewViewModel.billingAddress,
                                  allItemsString: orderReviewViewModel.getTotalProducts.map { $0.productName })
            
        } else if paymentCode == "tamarapay" { // tamara integration
            self.tamaraIntegration(clientFirstName: orderReviewViewModel.firstName
                                   , clientsecName: orderReviewViewModel.secName
                                   , phone: orderReviewViewModel.phone  
                                   , allItemsString: orderReviewViewModel.getTotalProducts.map { $0.productName }
                                   , email: orderReviewViewModel.email
                                   , addressLine: orderReviewViewModel.billingAddress
                                   , shippingAmmount: ""
                                   , city: orderReviewViewModel.city
                                   , regon : orderReviewViewModel.zone 
                                   , cartId:  orderReviewViewModel.orderId,
                                   shippingAddress: orderReviewViewModel.shippingAddress
                                   
            )
            
            
            
        } else if paymentCode == "paytabs_creditcard" || paymentCode == "paytabs_mada" ||  paymentCode == "paytabs_stcpay"  || paymentCode == "paytabs_applepay"  { // paytabs integration
            
            self.payTabsIntegration(totalCost: totalCost ,
                                    orderId : orderReviewViewModel.orderId,
                                    clientEmail: orderReviewViewModel.email ,
                                    name : orderReviewViewModel.name,
                                    phone : orderReviewViewModel.phone ,
                                    postalCode: orderReviewViewModel.postalCode ,
                                    city: orderReviewViewModel.city ,
                                    zone: orderReviewViewModel.zone, 
                                    addressLine: orderReviewViewModel.billingAddress, 
                                    items: orderReviewViewModel.getTotalProducts.map { $0.productName }
            )
        } else { // pay on deliver
            callingHttppApi(state: 2 , message: "", amount: "\(totalCost) SAR") { orderId in
                
            }
        }
    }
    
    
    
    
    //MARK:- Network Calls
    func callingHttppApi(state : Int  , message : String, amount: String , _ completion : @escaping(String)->()  ){
        self.view.isUserInteractionEnabled = false
        self.activityIndicator.startAnimating()   //
        let sessionId = self.defaults.object(forKey:"wk_token")
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId 
        if message != "" {
            requstParams["message"] =  message
        }
        if state != 2 {
            requstParams["state"] =  state
        }
        
        requstParams["gateway_amount"] = amount
        if paymentCode == "tabby_installments" {
            requstParams["installment_count"] = installmentCountTaddy
            requstParams["gateway_order_id"] = idTaddy
        }
        else if paymentCode == "tamarapay" {
            requstParams["installment_count"] = "4" //this is cardcoded.
            requstParams["gateway_order_id"] = orderidTammara
        }
        
        
        
        
        
        
        

        
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname: "checkout/confirmOrder" , cuurentView: self){success,responseObject in
       
            
            if success == 1 {
                
                let dict = responseObject as! NSDictionary
                if let errorKey = dict.object(forKey: "fault") as? Bool,
                   errorKey {
                    NetworkManager.sharedInstance.loginRequest(
                        currentView: self) {
                            self.callingHttppApi(state: state, message: message, amount: amount) { orderid in
                                
                            }
                    }
                } else {
                    
                    self.view.isUserInteractionEnabled = true
                    self.activityIndicator.stopAnimating()
                    
                    if let data = responseObject {
                        let dict = JSON( data as! NSDictionary)
                        let orderId = dict["order_id"].stringValue
                        print("--------")
                        print(orderId)
                        completion( orderId)
                    }
                    
                    self.doFurtherProcessingWithresult(data:responseObject!)
                }
            }else if success == 2{
               
                self.activityIndicator.stopAnimating()
                self.callingHttppApi(state: state , message: message, amount: amount) { orderid in
                    
                }
            }
        }
                
    }
    
    func doFurtherProcessingWithresult(data:AnyObject){
        let dict = JSON(data as! NSDictionary)
        self.view.isUserInteractionEnabled = true
        
        
        
        
        
        
        if dict["error"].intValue != 1{
           
//            let orderId =  dict["success"]
//            NotificationCenter.default.post(name: Notification.Name(rawValue: "cartclearnotification"), object: self)
            
            
            
            
            
            
          //  successMessage = subDict["text_message"].stringValue
            
          //  orderStatus = true
          //  self.performSegue(withIdentifier: "orderConfirmation", sender: self)
        }else{
            
         NetworkManager.sharedInstance.showErrorMessage(view: self, message:dict["message"].stringValue)
        }
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if (segue.identifier! == "orderConfirmation") {
            let viewController:OrderConfirmation = segue.destination as UIViewController as! OrderConfirmation
            viewController.successMessage = successMessage
            viewController.status = orderStatus
        }else if (segue.identifier! == "webviewpayment") {
            let viewController:PayPalPaymentWebView = segue.destination as UIViewController as! PayPalPaymentWebView
            viewController.paymentURL = orderReviewViewModel.paymentURL
            viewController.successURL = orderReviewViewModel.successURL
            viewController.failureURL = orderReviewViewModel.failureURL
        }
    }
}

//MARK:- Table View Methods
extension OrderReview: UITableViewDelegate, UITableViewDataSource {
    public func numberOfSections(in tableView: UITableView) -> Int{
        return orderReviewViewModel.bank_instruction != "" ? 7 : 6
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int{
        if section == 0{
            return orderReviewViewModel.getTotalProducts.count
        }else if section == 1{
            return orderReviewViewModel.getTotalAmount.count
        }else if section == 3 || section == 5{
            if isShipmentThere{
                return 1
            }else{
                return 0
            }
        }
        else{
            return 1;
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.section == 0{
            let cell:ItemListTableViewCell = tableView.dequeueReusableCell(withIdentifier: "ItemListTableViewCell") as! ItemListTableViewCell
            cell.name.text = orderReviewViewModel.getTotalProducts[indexPath.row].productName
            cell.priceValue.text = orderReviewViewModel.getTotalProducts[indexPath.row].price
            cell.qtyValue.text  = orderReviewViewModel.getTotalProducts[indexPath.row].quantity
            cell.subTotalValue.text = orderReviewViewModel.getTotalProducts[indexPath.row].subTotal
            cell.productImage.loadImageFrom(url:orderReviewViewModel.getTotalProducts[indexPath.row].image , dominantColor: "fffff")
            var optionData:String = ""
            for data in orderReviewViewModel.getTotalProducts[indexPath.row].option{
                optionData += data.name+" : "+data.value + "\n"
            }
            if !optionData.isEmpty {
                optionData.removeLast(2)
            }
            cell.optionDataLabel.text = optionData
            
            return cell
        }
        else if indexPath.section == 1{
            let cell:PriceCellTableViewCell = tableView.dequeueReusableCell(withIdentifier: "PriceCellTableViewCell") as! PriceCellTableViewCell
            cell.title.text = orderReviewViewModel.getTotalAmount[indexPath.row].title
            cell.value.text = orderReviewViewModel.getTotalAmount[indexPath.row].text
          
        
            return cell;
            
        }else if indexPath.section == 2{
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderReviewViewModel.getBillingAddress
            cell.title.text =  NetworkManager.sharedInstance.language(key: "billingaddress")
            return cell
        }else if indexPath.section == 3 {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderReviewViewModel.getShippingAdress
            cell.title.text =   NetworkManager.sharedInstance.language(key: "shippingaddress")
            return cell
        }else if indexPath.section == 4 {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderReviewViewModel.getPaymentMethodData
            cell.title.text = NetworkManager.sharedInstance.language(key: "payment")
            
            
            
            return cell
        }else if indexPath.section == 5 {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderReviewViewModel.getShipmentMethodData
          
            return cell
        } else {
            let cell:AddressesTableViewCell = tableView.dequeueReusableCell(withIdentifier: "AddressesTableViewCell") as! AddressesTableViewCell
            cell.addressLabel.text = orderReviewViewModel.bank_instruction
            cell.title.text = NetworkManager.sharedInstance.language(key: "shipment")
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        if section == 0{
            return  "" //NetworkManager.sharedInstance.language(key: "itemlist")
        }else if section == 1{
            return NetworkManager.sharedInstance.language(key: "ordersummary")
        }else if section == 2{
            return "" //NetworkManager.sharedInstance.language(key: "billingaddress")
        }else if section == 3 {
            if isShipmentThere{
                return ""  //NetworkManager.sharedInstance.language(key: "shippingaddress")
            }else{
                return ""
            }
        }else if section == 4 {
            return "" // NetworkManager.sharedInstance.language(key: "payment")
        }else if section == 6 {
            return NetworkManager.sharedInstance.language(key: "bankTransferInstruction")
        }else {
            if isShipmentThere{
                return NetworkManager.sharedInstance.language(key: "shipment")
            }else{
                return ""
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat{
        if section == 3 || section == 5 {
            if isShipmentThere{
                return 40
            }else{
                return CGFloat.leastNonzeroMagnitude
            }
        }else{
            return 40.00
        }
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return CGFloat.leastNonzeroMagnitude
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1{
            return 40
        }
        else{
            return UITableView.automaticDimension
        }
    }
}






//MARK: - PAYMENT METHODS




extension Double {
    func removeZerosFromEnd() -> String {
        let formatter = NumberFormatter()
        let number = NSNumber(value: self)
        formatter.locale = NSLocale(localeIdentifier: "EN") as Locale
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 16 //maximum digits in Double after dot (maximum precision)
        return String(formatter.string(from: number) ?? "")
    }
}



let tokenTammara =
"eyJ0eXAiOiJKV1QiLCJhbGciOiJSUzI1NiJ9.eyJhY2NvdW50SWQiOiJiZGU5NTkzMC00YzNiLTRjMDUtYWE4MC02OTdlYzUxNDM0MGUiLCJ0eXBlIjoibWVyY2hhbnQiLCJzYWx0IjoiOTkxYjQzOTJjM2Q3Y2NlNzljOTk3ZGE2MDY5MTIzNDQiLCJpYXQiOjE2Nzc2NDQxNzcsImlzcyI6IlRhbWFyYSBQUCJ9.Ssn55EUhYxriIzACIsfHoVJuVYlFLSxvv50NBjZr9XuPv8ki0yueaLNpYvJBabZ91tTGSBM-1GSTkF8mF2P6i3OyRx0tQuw2ZrztRmPMtxlgev21ZyNVbbuCFJ7yIoO1lMeQzjUijmuaYf7c2H4YRLbKdBpqls46SlDP-PrQfOoIP1ynvGqzSLnKzx30d3LPnGu86qNTrpVsE3HYOqzz6yMMWDoRQkxAH25NyzlTYGXWsGyhBn0vnpjfeAmXTcN4oUzvlvm3BgJ51_Ftd5QdCA4IC0dZxn_uLHL7tqA4ftKt32Yvzy6bxng0H9O8nv-vdMveLdydriU20V2Ok66Rew"

//TamaraSDKPayment.shared.token

// Define a completion handler type for the response
typealias TamaraCheckoutResponseModel = (Result<[String: Any], Error>) -> Void

// Function to create checkout request to Tamara API
func createCheckoutRequest(
    totalAmount: Double,
    currency: String,
    items: [[String: Any]],
    consumer: [String: Any],
    paymentMethod: String,
    locale: String,
    completion: @escaping TamaraCheckoutResponseModel
) {
    // API Endpoint for Checkout
    let url = URL(string: "https://api.tamara.co/checkout")!
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    
    // Set required headers
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("Bearer \(tokenTammara)", forHTTPHeaderField: "Authorization")
    
    // Prepare the request body with parameters
    let requestBody: [String: Any] = [
        "total_amount": [
            "amount": totalAmount,
            "currency": currency
        ],
        "items": items,
        "consumer": consumer,
        "payment_method": paymentMethod,
        "locale": locale
    ]
    
    // Convert the request body into JSON data
    do {
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
    } catch {
        // If there is an error in JSON serialization, return failure
        completion(.failure(error))
        return
    }
    
    // Create the network data task
    let task = URLSession.shared.dataTask(with: request) { data, response, error in
        if let error = error {
            // Return error if network request fails
            completion(.failure(error))
            return
        }
        
        guard let data = data else {
            // Handle case where no data is returned
            let error = NSError(domain: "TamaraAPI", code: -1, userInfo: [NSLocalizedDescriptionKey: "No data received"])
            completion(.failure(error))
            return
        }
        
        // Try to parse the JSON response
        do {
            if let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                // Return the response in case of success
                completion(.success(jsonResponse))
            } else {
                // Handle case where response is not in expected format
                let error = NSError(domain: "TamaraAPI", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response format"])
                completion(.failure(error))
            }
        } catch {
            // Handle any errors that occur during JSON parsing
            completion(.failure(error))
        }
    }
    
    // Start the network task
    task.resume()
}

