//
//  CheckoutMainVC.swift
//  bigcart
//
//  Created by Muhammad Qasim on 23/12/2024.
//

enum checkoutFlowRows: CaseIterable {
    
    case billingAddress
    case shippingAddress
    case shipmentMethod
    case paymentMethod
    case confirmationStep
}


import UIKit

class CheckoutMainVC: UIViewController, BillingAddressPickerDelegate, ShippingAddressPickerDelegate {
    
    
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var buttonContinue: UIButton!
    
    var checkoutRows : [checkoutFlowRows] = checkoutFlowRows.allCases
    let defaults = UserDefaults.standard;
    
    var billingAddressViewModel:BillingAddressViewModel!
    var shippingAddressViewModel:ShippingAddressViewModel!
    
    
    //Step 1
    var step_1_BillingAddress = ""
    var step_1_addressId:String = ""
    var whichApiToProcess = ""
    var defaultCountryIndex:Int = 0
    
    
    
    //Step 2
    var Step_2_shippingId:String = ""
    var paymentMethodViewModel :PaymentMethodViewModel!
    var step_2_ShippingAddress = ""
    var step_2_addressId:String = ""
    
    
    //step 3
    var shipmentMethodViewModel:ShipmentMethodViewModel!
    var arrayOfShippingString : [String] = []

    // step 4
    var isTabbyAvailableV = true
    var tabbyRejectionKeyV : String  = ""
    var paymentId = ""
    
    
    // Step 6
    var orderReviewViewModel:OrderReviewViewModel!
    var isShipmentThere:Bool = true
    var paymentCode:String = ""
    
    //Step Final
    var tabbySesstionId : String = ""
    var tabbyPaymentId : String = ""
    var returnedStatus  : String = ""
    var timer = Timer()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        tableview.delegate = self
        tableview.dataSource = self
        registerTVCells()
        let sessionId = defaults.object(forKey:"wk_token")
        whichApiToProcess = ""
        
        if(sessionId == nil) {
            loginRequest();
        } else {
            ApiCallBillingAddress();
        }
        
        disableContinueButton()
    }
    
    func registerTVCells() {
        
        tableview.register(UINib(nibName: "BillingAddressTVCell", bundle: nil), forCellReuseIdentifier: "BillingAddressTVCell")
        tableview.register(UINib(nibName: "ShippingTVCell", bundle: nil), forCellReuseIdentifier: "ShippingTVCell")
        tableview.register(UINib(nibName: "PaymentMethodTVCell", bundle: nil), forCellReuseIdentifier: "PaymentMethodTVCell")
        tableview.register(UINib(nibName: "ConfirmationTVCell", bundle: nil), forCellReuseIdentifier: "ConfirmationTVCell")
    }
    

    @IBAction func buttonCross(_ sender: UIButton) {
//        self.navigationController?.popViewController(animated: true)
        dismiss(animated: true)
    }
    
    
    func taddySetup() {
        
        if sharedPrefrence.object(forKey: "customer_id") != nil {
            
            print("---------- my cart ammount ------")
            print(MyCart.tabbyData.totalAmount)
            tabbyIntegration(postalCode:  MyCart.tabbyData.postalCode ,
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
            
//            let shippingNavigationController = self.tabBarController?.viewControllers?[1]
//            let nav = shippingNavigationController as! UINavigationController;
//            let shippingViewController = nav.viewControllers[0] as! ShippingInformation
//            shipmentMethodViewModel = shippingViewController.shipmentMethodViewModel;
//            self.doFurtherWork()
        } else {
//            let billingNavigationController = self.tabBarController?.viewControllers?[0]
//            let navBilling = billingNavigationController as! UINavigationController;
//            let billingViewController = navBilling.viewControllers[0] as! BillingInformation
            
//            if billingViewController.billingShippingSameFlag == "1"{
//                shipmentMethodViewModel = billingViewController.shipmentMethodViewModel;
//                self.doFurtherWork()
//            }
//            else{
//                let shippingNavigationController = self.tabBarController?.viewControllers?[1]
//                let nav = shippingNavigationController as! UINavigationController;
//                let shippingViewController = nav.viewControllers[0] as! ShippingInformation
//                shipmentMethodViewModel = shippingViewController.shipmentMethodViewModel;
//                self.doFurtherWork()
//            }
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
                    self.tabbyRejectionKeyV = s.rejectionReson ?? ""
                    self.isTabbyAvailableV = false
                }else if (s.status == .created){
                    if (s.tabbyProductTypes.contains(.installments)) {
                        self.isTabbyAvailableV = true
                    }
                }
            case .failure(let error):
                // Do something when Tabby checkout session POST requiest failed
                UserDefaults.standard.setValue( "" , forKey: "tabbyPaymentId")
                print(" ❌tabby error ❌")
                print("🚀🚀🚀🚀\(customerPayment)")
                print(error)
                self.isTabbyAvailableV = false
            }
        }
    }
    
    @IBAction func buttonContinue(_ sender: UIButton) {
        confirmationTapped()
    }
    
    //MARK: FINAL STEP
    
    func confirmationTapped() {
        
        
        let totalCost = orderReviewViewModel.total
        if paymentCode == "tabby_installments" {
            
            
            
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
        self.activityIndicator.startAnimating()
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
    
    func doFurtherProcessingWithresult(data:AnyObject)
    {
        let dict = JSON(data as! NSDictionary)
        self.view.isUserInteractionEnabled = true
        
        if dict["error"].intValue != 1 { }
        
        else{
            NetworkManager.sharedInstance.showErrorMessage(view: self, message:dict["message"].stringValue)
        }
    }
    
    
    func changeBillingAddress() {
        
        
        if let storyboard = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "BillingAddressPicker") as? BillingAddressPicker {
            
            storyboard.billingAddressViewModel = GlobalVariables.billingAddressViewModel
            storyboard.addressID = self.step_1_addressId
            storyboard.addressPickerDelegate = self
            storyboard.modalPresentationStyle = .overCurrentContext
            self.present(storyboard, animated: false)
        }
    }
    
    func selectBillingAddress(data: Bool, addressId: String, address: String, postalCode: String, addressWithoutSpace: String, city: String) {
        
        self.step_1_addressId = addressId
        step_1_BillingAddress = address
        MyCart.tabbyData.address = addressWithoutSpace
        MyCart.tabbyData.postalCode = postalCode
        MyCart.tabbyData.city = city
        tableview.reloadData()
//        tableview.reloadRows(at: [IndexPath(row: 1, section: 0)], with: .none)
        
        
        
        whichApiToProcess = "shippingAddress"
        if self.step_1_addressId == ""{
            let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message:NetworkManager.sharedInstance.language(key: "youdonthaveaddress") , preferredStyle: .alert)
            let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
            })
            AC.addAction(okBtn)
            self.present(AC, animated: true, completion: nil)
        } else {
            ApiCallBillingAddress()
        }
        
    }
    
    
    func selectShippingAddress(data:Bool,addressId:String,address:String) 
    {
        Step_2_shippingId = addressId
        step_2_ShippingAddress = address
        tableview.reloadData()
        
        //signInViewHeight.constant = (shippingAddress.text?.height(withConstrainedWidth: SCREEN_WIDTH - 40, font: UIFont.systemFont(ofSize: 15)))! + 70
        
        whichApiToProcess = "shippingmethod"
        ApiCallBillingAddress()
    }
    
    func changeShippingAddress() {
        
        
        if let viewController = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "ShippingAddressPicker") as? ShippingAddressPicker {
            
            viewController.shippingAddressViewModel = GlobalVariables.shippingAddressViewModel
            viewController.shippingId = self.Step_2_shippingId
            viewController.addressPickerDelegate = self
            viewController.modalPresentationStyle = .overCurrentContext
            self.present(viewController, animated: false)
        }
    }
    
    func enableContinueButton() {
        self.buttonContinue.backgroundColor = UIColor.black
        self.buttonContinue.isEnabled = true
    }
    
    func disableContinueButton() {
        self.buttonContinue.backgroundColor = UIColor.gray
        self.buttonContinue.isEnabled = false
    }
    
}



extension CheckoutMainVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return checkoutRows.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        switch checkoutRows[indexPath.row] {
            
        case .billingAddress:
            let cell = tableView.dequeueReusableCell(withIdentifier: "BillingAddressTVCell", for: indexPath) as! BillingAddressTVCell
            
            cell.setupViewBillingAddress(billingAddress: step_1_BillingAddress)
            cell.selectionStyle = .none
            
            cell.changeAddressTapped = {
                self.changeBillingAddress()
            }
            return cell
            
        case .shippingAddress:
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "BillingAddressTVCell", for: indexPath) as! BillingAddressTVCell
            
            cell.setupViewShippingAddress(shippingaddress: step_2_ShippingAddress)
            cell.selectionStyle = .none
            cell.changeAddressTapped = {
                self.changeShippingAddress()
            }
            return cell
            
        case .shipmentMethod:
            let cell = tableView.dequeueReusableCell(withIdentifier: "ShippingTVCell", for: indexPath) as! ShippingTVCell
            
            cell.setupView(shippingmethod: shipmentMethodViewModel)
            if let _ = shipmentMethodViewModel {
                self.taddySetup()
            }
            cell.continueTapped = { shipment in
                
                if shipment?.getShipmentMethod.count ?? 0 > 0{
                    
                    for i in shipment!.getShipmentMethod {
                   
                        if !self.arrayOfShippingString.contains(i.shipmentCode ?? "" ) {
                            self.arrayOfShippingString.append(i.shipmentCode ?? "" )
                        }
                    }
                    self.whichApiToProcess = "paymentMethod"
                    self.ApiCallBillingAddress()
                }
            }
            
            cell.clearNextCotent = {
                self.paymentMethodViewModel = nil
                self.orderReviewViewModel = nil
                self.tableview.reloadData()
                self.disableContinueButton()
            }

            return cell
            
        case .paymentMethod:
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "PaymentMethodTVCell", for: indexPath) as! PaymentMethodTVCell
            
            cell.setupView(paymentMethodViewModels: paymentMethodViewModel, TabbyAvailable: isTabbyAvailableV, tabbymessageKey: tabbyRejectionKeyV)
            
            cell.continueTapped = { payment_ID , isAgree in
                self.paymentId = payment_ID
                if payment_ID  == "" {
                    NetworkManager.sharedInstance.showErrorSnackBar(msg: "selectpaymentmethod".localized)
                } else if isAgree == false {
                    NetworkManager.sharedInstance.showWarningSnackBar(msg: NetworkManager.sharedInstance.language(key: "pleasecheckprivacypolicy"))
                } else{
                    self.whichApiToProcess = "confirmStep"
                    self.ApiCallBillingAddress()
                }
            }
            return cell
        case .confirmationStep:
            
            let cell = tableView.dequeueReusableCell(withIdentifier: "ConfirmationTVCell", for: indexPath) as! ConfirmationTVCell
            
            cell.setupView(orderReviewViewModelValue: orderReviewViewModel, isShipmentTher: isShipmentThere)
            
//            cell.continueTapped = {
//                self.confirmationTapped()
//            }
            
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        switch checkoutRows[indexPath.row] {
            
        case .billingAddress:
            /*
            let cell = tableView.cellForRow(at: indexPath) as! BillingAddressTVCell
            cell.signInView.layer.borderWidth = 1
            cell.signInView.layer.borderColor = #colorLiteral(red: 0.3411764801, green: 0.6235294342, blue: 0.1686274558, alpha: 1).cgColor

            whichApiToProcess = "shippingAddress"
            if self.step_1_addressId == ""{
                let AC = UIAlertController(title: NetworkManager.sharedInstance.language(key: "warning"), message:NetworkManager.sharedInstance.language(key: "youdonthaveaddress") , preferredStyle: .alert)
                let okBtn = UIAlertAction(title: NetworkManager.sharedInstance.language(key: "ok"), style: .default, handler: {(_ action: UIAlertAction) -> Void in
                })
                AC.addAction(okBtn)
                self.present(AC, animated: true, completion: nil)
            } else {
                ApiCallBillingAddress()
                
                // Clear next Content
                self.shippingAddressViewModel = nil
                self.shipmentMethodViewModel = nil
                self.paymentMethodViewModel = nil
                self.orderReviewViewModel = nil
            }
            */
            print("")
            
        case .shippingAddress:
            /*
            let cell = tableView.cellForRow(at: indexPath) as! BillingAddressTVCell
            cell.signInView.layer.borderWidth = 1
            cell.signInView.layer.borderColor = #colorLiteral(red: 0.3411764801, green: 0.6235294342, blue: 0.1686274558, alpha: 1).cgColor
            
            whichApiToProcess = "shippingmethod"
            ApiCallBillingAddress()
            
            // Clear next Content
            self.shipmentMethodViewModel = nil
            self.paymentMethodViewModel = nil
            self.orderReviewViewModel = nil*/
            print("")
        case .shipmentMethod:
            print("")
            
        case .paymentMethod:
            print("")
        case .confirmationStep:
            print()
        }
    }
}


//MARK:- Network Calls
extension CheckoutMainVC {
    
    func loginRequest(){
        var loginRequest = [String:String]();
        loginRequest["apiKey"] = API_USER_NAME;
        loginRequest["apiPassword"] = API_KEY.md5;
        if self.defaults.object(forKey: "language") != nil{
            loginRequest["language"] = self.defaults.object(forKey: "language") as? String;
        }
        if self.defaults.object(forKey: "currency") != nil{
            loginRequest["currency"] = self.defaults.object(forKey: "currency") as? String;
        }
        if self.defaults.object(forKey: "customer_id") != nil{
            loginRequest["customer_id"] = self.defaults.object(forKey: "customer_id") as? String;
        }
        NetworkManager.sharedInstance.callingHttpRequest(params:loginRequest, apiname:"common/apiLogin", cuurentView: self){val,responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                self.defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                self.defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                self.defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                self.defaults.synchronize();
                self.ApiCallBillingAddress()
            }else if val == 2{
                self.activityIndicator.stopAnimating()
                self.activityIndicator.isHidden = true
                self.loginRequest();
                
            }
        }
    }
    
    func ApiCallBillingAddress(){
        self.view.isUserInteractionEnabled = false
        self.activityIndicator.startAnimating()
        self.activityIndicator.isHidden = false
        let customerId = self.defaults.object(forKey:"customer_id");
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        
        //Step 2
        if whichApiToProcess == "shippingAddress"{
            if customerId != nil{
                requstParams["function"] = "shippingAddress"
                requstParams["address_id"] = self.step_1_addressId
                requstParams["payment_address"] = "existing"
            }
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.ApiCallBillingAddress()
                            }
                        }
                    }else{
                        self.view.isUserInteractionEnabled = true
                        self.activityIndicator.stopAnimating()
                        self.activityIndicator.isHidden = true
                        self.shippingAddressViewModel = ShippingAddressViewModel(data:JSON(responseObject as! NSDictionary))
                        GlobalVariables.shippingAddressViewModel = self.shippingAddressViewModel
                        if self.billingAddressViewModel.isShippingRequired == 0{
                            self.paymentMethodViewModel = PaymentMethodViewModel(data:JSON(responseObject as! NSDictionary))
                        }
                        
                        
                        /////// Update Content
                        
                        if self.shippingAddressViewModel.getShippingAddressData.count > 0 {
                            let indx = self.shippingAddressViewModel.defaultSelectedIndex > self.shippingAddressViewModel.getShippingAddressData.count ? 0 : self.shippingAddressViewModel.defaultSelectedIndex
                            self.step_2_ShippingAddress = self.shippingAddressViewModel.getShippingAddressData[indx].addressData
                            self.Step_2_shippingId = self.shippingAddressViewModel.getShippingAddressData[indx].addressId
                        }
                        //signInViewHeight.constant = (shippingAddress.text?.height(withConstrainedWidth: SCREEN_WIDTH - 40, font: UIFont.systemFont(ofSize: 15)))! + 70
                        self.tableview.reloadData()
                        ///////
                        self.disableContinueButton()
                        self.doFurtherWork()
                        
                        
                        //Call Api Again
                        self.whichApiToProcess = "shippingmethod"
                        self.ApiCallBillingAddress()
                        
                        // Clear next Content
                        self.shipmentMethodViewModel = nil
                        self.paymentMethodViewModel = nil
                        self.orderReviewViewModel = nil
                        
                        
                    }
                }else if success == 2{
                    self.activityIndicator.stopAnimating()
                    self.activityIndicator.isHidden = true
                    self.ApiCallBillingAddress();
                }
            }
        } 
        //Step 3
        else if whichApiToProcess == "shippingmethod"{
            if customerId != nil{
                requstParams["function"] = "shippingMethod"
                requstParams["address_id"] = self.Step_2_shippingId
                requstParams["shipping_address"] = "existing"
            }
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
//                            self.loginRequest()
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.ApiCallBillingAddress()
                            }
                        }
                    }else{
                        self.view.isUserInteractionEnabled = true
                        self.activityIndicator.stopAnimating()
                        self.activityIndicator.isHidden = true
                        self.shipmentMethodViewModel = ShipmentMethodViewModel(data:JSON(responseObject as! NSDictionary))
//                        self.doFurtherWork()
                        self.disableContinueButton()
                        self.tableview.reloadData()
                    }
                }else if success == 2{
                    self.activityIndicator.stopAnimating()
                    self.ApiCallBillingAddress()
                }
            }
        }
        //Step 5
        else if whichApiToProcess == "paymentMethod" {
            
            requstParams["function"] = "paymentMethod"
            requstParams["shipping_method"] =  self.arrayOfShippingString
            requstParams["comment"] = self.shipmentMethodViewModel.commentMessage
            
            
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self)
            { success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if let errorKey = dict.object(forKey: "fault") as? Bool,
                       errorKey {
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                                self.ApiCallBillingAddress()
                        }
                    } else {
                        self.view.isUserInteractionEnabled = true
                        self.activityIndicator.stopAnimating()
                        self.activityIndicator.isHidden = true
                        self.paymentMethodViewModel = PaymentMethodViewModel(data:JSON(responseObject as! NSDictionary))
                        self.paymentMethodViewModel.isTabbyAvilable = self.isTabbyAvailableV
                        self.paymentMethodViewModel.TabbyRejectionKey = self.tabbyRejectionKeyV
                        //self.tabBarController?.tabBar.items?[3].isEnabled = true
                        //GlobalVariables.CurrentIndex = 4;
                        //self.tabBarController!.selectedIndex = 3
                        self.disableContinueButton()
                        self.tableview.reloadData()
                    }
                }else if success == 2{
                    self.activityIndicator.stopAnimating()
                    self.ApiCallBillingAddress()
                }
            }
        } 
        
        //Step 6
        else if whichApiToProcess == "confirmStep" {
            
            
            requstParams["function"] = "confirm"
            requstParams["payment_method"] = self.paymentId
            requstParams["comment"] = self.paymentMethodViewModel.commentMessage
            requstParams["wallet"] = false
            requstParams["agree"] = "1"
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if let errorKey = dict.object(forKey: "fault") as? Bool,
                       errorKey {
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.ApiCallBillingAddress()
                        }
                    } else {
                        self.view.isUserInteractionEnabled = true
                        self.activityIndicator.isHidden = true
                        self.activityIndicator.stopAnimating()
                        self.orderReviewViewModel = OrderReviewViewModel(data:JSON(responseObject as! NSDictionary))
//                        self.tabBarController?.tabBar.items?[4].isEnabled = true
//                        GlobalVariables.CurrentIndex = 5;
//                        self.tabBarController!.selectedIndex = 4
                        
                        self.enableContinueButton()
                        // view load steps
                        
                        if self.billingAddressViewModel.isShippingRequired == 1{
                            self.isShipmentThere = true
                        }else{
                            self.isShipmentThere = false
                        }
                        
                        //orderReviewViewModel = paymentViewController.orderReviewViewModel;
                        self.paymentCode = self.paymentId
                        
                        self.tableview.reloadData()
                    }
                }else if success == 2{
                    self.activityIndicator.stopAnimating()
                    self.ApiCallBillingAddress();
                }
            }
        }
//        else if whichApiToProcess == "saveguest"{
//            requstParams["function"] = "saveGuest"
//            requstParams["address_id"] = ""
//            requstParams["shipping_address"] = self.billingShippingSameFlag
//            requstParams["email"] = self.emailAddresstextField.text
//            requstParams["telephone"] = self.telephoneTextFiel.text
//            requstParams["fax"] = self.faxTextField.text
//            requstParams["firstname"] = self.firstNametextField.text
//            requstParams["lastname"] = self.lastNameTextfield.text
//            requstParams["company"] = self.companyTextField.text
//            requstParams["address_1"] = self.street1Textfield.text
//            requstParams["address_2"] = self.street2textField.text
//            requstParams["city"] = self.citytextField.text
//            requstParams["zone_id"] = self.zoneId
//            requstParams["postcode"] = self.ziptextField.text
//            requstParams["country_id"] = self.countryId
//            
//            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self){success,responseObject in
//                if success == 1 {
//                    let dict = responseObject as! NSDictionary;
//                    if dict.object(forKey: "fault") != nil{
//                        let fault = dict.object(forKey: "fault") as! Bool;
//                        if fault == true{
////                            self.loginRequest()
//                            NetworkManager.sharedInstance.loginRequest(
//                                currentView: self) {
//                                self.callingHttppApi()
//                            }
//                        }
//                    }else{
//                        self.view.isUserInteractionEnabled = true
//                        self.activityIndicator.stopAnimating()
//                        if self.billingShippingSameFlag == "1"{
//                            self.shipmentMethodViewModel = ShipmentMethodViewModel(data:JSON(responseObject as! NSDictionary))
//                        }else{
//                            self.shippingAddressViewModel = ShippingAddressViewModel(data:JSON(responseObject as! NSDictionary))
//                        }
//                        self.doFurtherWork()
//                    }
//                }else if success == 2{
//                    self.activityIndicator.stopAnimating()
//                    self.callingHttppApi();
//                }
//            }
//        }
        else{
            if customerId != nil{
                requstParams["function"] = "paymentAddress"
            }else{
                requstParams["function"] = "guest"
            }
            NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"checkout/checkout", cuurentView: self){success,responseObject in
                if success == 1 {
                    let dict = responseObject as! NSDictionary;
                    if dict.object(forKey: "fault") != nil{
                        let fault = dict.object(forKey: "fault") as! Bool;
                        if fault == true{
                            NetworkManager.sharedInstance.loginRequest(
                                currentView: self) {
                                self.ApiCallBillingAddress()
                            }
                        }
                    }else{
                        self.view.isUserInteractionEnabled = true
                        self.activityIndicator.stopAnimating()
                        self.activityIndicator.isHidden = true
//                        self.mainView.isHidden = false
                        let responseData =  JSON(responseObject as! NSDictionary)
                        
                        if responseData["error"].intValue == 1{
                            NetworkManager.sharedInstance.showWarningSnackBar(msg: "somethingwentwrongpleasetryagain".localized)
                            GlobalVariables.proceedToCheckOut = false
                            self.dismiss(animated: true)
                        }else{
                            self.billingAddressViewModel = BillingAddressViewModel(data:responseData)
                            GlobalVariables.billingAddressViewModel = self.billingAddressViewModel
                            self.doFurtherWork()
                            
                            //No Need
//                            NetworkManager.sharedInstance.ApplyPulseAnimation(parentView: self.view1, childView: self.billingView)
                        }
                    }
                }else if success == 2{
                    self.activityIndicator.stopAnimating()
                    self.activityIndicator.isHidden = true
                    self.ApiCallBillingAddress();
                }
            }
        }
    }
    
    func doFurtherWork(){
        if whichApiToProcess == "shippingAddress"{
            if self.billingAddressViewModel.isShippingRequired == 1{
                GlobalVariables.CurrentIndex = 2;
//                self.tabBarController!.selectedIndex = 1
            }else{
                GlobalVariables.CurrentIndex = 4;
//                self.tabBarController!.selectedIndex = 3
            }
        }
//        else if self.whichApiToProcess == "saveguest"{
//            if self.billingShippingSameFlag == "1"{
//                GlobalVariables.ExecuteShippingAddress = false
//                self.tabBarController?.tabBar.items?[1].isEnabled = true
//                self.tabBarController?.tabBar.items?[2].isEnabled = true
//                self.tabBarController!.selectedIndex = 2
//            }else{
//                self.tabBarController?.tabBar.items?[1].isEnabled = true
//                GlobalVariables.CurrentIndex = 2;
//                self.tabBarController!.selectedIndex = 1
//            }
//        }
        else{
            let customerId = sharedPrefrence.object(forKey:"customer_id");
            if customerId != nil{
                if self.billingAddressViewModel.getBillingAddressData.count > 0{
                    let indx = self.billingAddressViewModel.defaultSelectedIndex > self.billingAddressViewModel.getBillingAddressData.count ? 0 : self.billingAddressViewModel.defaultSelectedIndex
                    step_1_BillingAddress = self.billingAddressViewModel.getBillingAddressData[indx].addressData
                    step_1_addressId = self.billingAddressViewModel.getBillingAddressData[indx].addressId
                   
                    MyCart.tabbyData.clientName = self.billingAddressViewModel.getBillingAddressData[indx].clientName
                    MyCart.tabbyData.city = self.billingAddressViewModel.getBillingAddressData[indx].city
                    MyCart.tabbyData.address = self.billingAddressViewModel.getBillingAddressData[indx].addressWithoutSpace ?? ""
                    MyCart.tabbyData.postalCode = self.billingAddressViewModel.getBillingAddressData[indx].postcode ?? ""
                }else{
                    step_1_addressId = ""
                    step_1_BillingAddress = NetworkManager.sharedInstance.language(key: "youdonthaveaddress");
                }
                
                whichApiToProcess = "shippingAddress"
                if self.step_1_addressId != ""{
                    
                    ApiCallBillingAddress()
                    
                    // Clear next Content
                    self.shippingAddressViewModel = nil
                    self.shipmentMethodViewModel = nil
                    self.paymentMethodViewModel = nil
                    self.orderReviewViewModel = nil
                }
                
                self.tableview.reloadData()
                //signInViewHeight.constant = (billingAddress.text?.height(withConstrainedWidth: SCREEN_WIDTH - 40, font: UIFont.systemFont(ofSize: 15)))! + 70
            }else{
                let defaultCountryID = billingAddressViewModel.countryID
                var pos = -1;
                var i = 0
                
                for data in self.billingAddressViewModel.billingCountryData{
                    if data.countryId == defaultCountryID{
                        pos = i
                        defaultCountryIndex = i;
                        break;
                    }
                    i = i+1
                }
                
                if pos != -1{
//                    countryTextField.text = billingAddressViewModel.getCountryData[pos].countryName
//                    countryId = billingAddressViewModel.getCountryData[pos].countryId
//                    stateArray = billingAddressViewModel.getCountryData[pos].zoneArr! as NSArray
//                    if stateArray.count>0{
//                        let dict = stateArray.object(at: 0) as! NSDictionary;
//                        stateTextField.text = dict.object(forKey: "name") as? String
//                        zoneId = (dict.object(forKey: "zone_id") as? String)!
//                    }
                }
            }
        }
    }
}


