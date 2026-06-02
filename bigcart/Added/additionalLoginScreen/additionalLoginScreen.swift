//
//  additionalLoginScreen.swift
//  bigcart
//
//  Created by Reham Ayman on 01/10/2023.
//

import UIKit
import GoogleSignIn
import AuthenticationServices
import FirebaseAnalytics
import FBSDKLoginKit
import FBSDKCoreKit

class additionalLoginScreen: UIViewController {
  
//MARK: - OUTLETS
    @IBOutlet weak var emailLoginOutlet: UIButton!
        
    @IBOutlet weak var createAnAccountOutlet: UIButton!
    
    @IBOutlet weak var faceBookOutlet: UIButton!
    
   
    
    let facebookLoginButton = FBLoginButton(frame: .zero)
    
   
    
    
//MARK: - MAIN VIEW CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationController?.isNavigationBarHidden = true
        self.tabBarController?.tabBar.isHidden = true
        self.emailLoginOutlet.layer.cornerRadius = 10
       
        self.createAnAccountOutlet.layer.cornerRadius = 10
        self.createAnAccountOutlet.layer.borderColor = UIColor.black.cgColor
        self.createAnAccountOutlet.layer.borderWidth = 1
        emailLoginOutlet.setTitle("LoginWithEmail".localized, for: .normal)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        self.tabBarController?.tabBar.isHidden = true
    }
    
    
//MARK: - ACTIONS

    @IBAction func createAnAccount(_ sender: UIButton) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "CreateAccount") as! CreateAccount
        self.navigationController?.pushViewController(vc, animated: true )
        
    }
    
    
    
    @IBAction func emailLoginAction(_ sender: Any) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        let vc = storyboard.instantiateViewController(withIdentifier: "CustomerLogin") as! CustomerLogin
        self.navigationController?.pushViewController(vc, animated: true )
    }
    
    
    
    @IBAction func back(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func actionLoginGoogle(_ sender: UIButton) {
        print("goooo")
        self.googleLogin()
    }
    
    @IBAction func actionLoginWhatsApp(_ sender: UIButton) {
        print("goooo")
        
//        performSegue(withIdentifier: "showotpscreen", sender: self)
    }
    
    @IBAction func googleLogin(_ sender: UIButton) {
        print("goooo")
        self.googleLogin()
        
    }
    
    @IBAction func facebookLogin(_ sender: UIButton) {
        self.loginWithFacebook()
    }
    

    @IBAction func appleLogin(_ sender: UIButton) {
        self.loginWithApple()
    }
    
    
    
    

    
    
    // MARK: - SERVIRE SIDE
    func servireSocialAction ( socialType : String , social_account_id : String , userName : String  , lastName : String , firstName : String , phone : String ) {
        
        let sessionId = sharedPrefrence.object(forKey:"wk_token")
        var requstParams = [String:Any]()
        requstParams["wk_token"] = sessionId
        requstParams["email"] = userName
        requstParams["social_type"] = socialType
        requstParams["social_account_id"] = social_account_id
        requstParams["username"] = userName
        requstParams["isSubscribe"] = "1"
        requstParams["agree"] =  "1"
        requstParams["lastname"] = lastName
        requstParams["firstname"] = firstName
        
  
        NetworkManager.sharedInstance.showLoader()
        NetworkManager.sharedInstance.callingHttpRequest(params:requstParams, apiname:"customer/customerSocial", cuurentView: self){success,responseObject in
            if success == 1 {
               
                let dict = responseObject as! NSDictionary;
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool;
                    if fault {
                    //    self.loginRequest()
                    }
                }else{
                    print("✅✅✅✅✅ server side social login ✅✅✅✅")
                    //  i need two response
                    // 1 - if he an old user back with the same response if he  logged in  successfully
                    // 2 - if he  a new user go to the a  registeration form to fill all additional params
                    // ( register need the following ) 1- first name 2- last name 3- email  4- mobile , 5- fax( optional )
                    
                    self.doFurtherProcessingWithResult(data:responseObject!, socialFirstName: firstName , socialSecName:lastName , socialEmail: userName  , socialPhone: "" )
                }
                
            }else if success == 2{
                NetworkManager.sharedInstance.dismissLoader()
                print(" 🥺 success == 2  ")
             //   self.callingHttppApi()
            }
        }
    }
    
    
    func doFurtherProcessingWithResult(data:AnyObject , socialFirstName : String , socialSecName : String  , socialEmail : String , socialPhone :String) {
        self.view.isUserInteractionEnabled = true
        let resultDict = data as! NSDictionary
        let resultJson : JSON = JSON(resultDict)
        if resultJson["error"].number == 1{
            NetworkManager.sharedInstance.dismissLoader()
            let message = resultJson["message"].stringValue
            NetworkManager.sharedInstance.showInfoSnackBar(msg: message)
           
            
        }else{
            
            
            NotificationCenter.default.post(name: Notification.Name(rawValue: "removewishlistdata"), object: self)
            NetworkManager.sharedInstance.dismissLoader()
            
            
            defaults.set(resultJson["customer_id"].stringValue, forKey: "customer_id")
            
            
            
            // check if response back with no additional info add the socail info
            if resultJson["email"].stringValue == "" {
                print("--- no email back from the server response--- ")
                defaults.set(socialEmail, forKey: "email")
            } else {
                defaults.set(resultJson["email"].stringValue, forKey: "email" )
            }
            
            if resultJson["firstname"].stringValue == "" {
                defaults.set(socialFirstName, forKey: "firstname")
            } else {
                defaults.set(resultJson["firstname"].stringValue, forKey: "firstname")
            }
            
            if resultJson["lastname"].stringValue == "" {
                defaults.set(socialSecName , forKey: "lastname")
            } else {
                defaults.set(resultJson["lastname"].stringValue, forKey: "lastname")
            }
                    
           
            defaults.set(resultJson["phone"].stringValue, forKey: "phone")
            defaults.set(resultJson["wallet_balance"].stringValue, forKey: "wallet_balance")
            defaults.set(resultJson["image"].stringValue, forKey: "profileImage")
            defaults.set(resultJson["image"].stringValue, forKey: "image")
            
            
            
            defaults.synchronize()
            let welcomMsg = NetworkManager.sharedInstance.language(key: "welcome")+"  "+(resultJson["firstname"].stringValue)+" "+(resultJson["lastname"].stringValue)
            NetworkManager.sharedInstance.showSuccessSnackBar(msg:welcomMsg)
            
            if resultJson["partner"].intValue  == 1{
                defaults.set("true", forKey: "partner")
            }else{
                defaults.set("false", forKey: "partner")
            }
            
            if resultJson["partner_approve_required"].intValue  == 0{
                defaults.set("true", forKey: "partnerapprove")
            }else{
                defaults.set("false", forKey: "partnerapprove")
            }
            
            if resultJson["cart_total"].intValue > 0{
                self.tabBarController!.tabBar.items?[3].badgeValue = resultJson["cart_total"].stringValue
            }
            
            
            
            
            //MARK:- Analytic Event
    
            Analytics.logEvent(AnalyticsEventScreenView,
                               parameters: [AnalyticsParameterScreenName: "CustomerLogin",
                                            AnalyticsParameterScreenClass: "CustomerLogin.class"])
            Analytics.logEvent("LOGIN",
                               parameters: [AnalyticsParameterItemName: (String.init(format: "%@ %@",
                                                                                     resultJson["firstname"].stringValue,
                                                                                     resultJson["lastname"].stringValue)),
                                            AnalyticsParameterItemID: resultJson["customer_id"].stringValue])
            
            
            
            // dismiss and go to home 
            self.navigationController?.popToRootViewController(animated: true)
            
             
        }
    }
    
    
    
    
}





//MARK: -  GOOGLE LOGIN METHOD
extension additionalLoginScreen   {
    
   
   private func googleLogin () {
        
        print("------")
        GIDSignIn.sharedInstance.signIn(withPresenting: self) { signInResult, error in
            guard error == nil else { return }
            // If sign in succeeded, display the app's main content View.
            guard let signInResult = signInResult else { return }
            print("🧐🧐🧐 google user info 🧐🧐🧐🧐")
            let userId = signInResult.user.userID
            let access = signInResult.user.accessToken.tokenString
            let user = signInResult.user
            let emailAddress = user.profile?.email
            let firstName = user.profile?.givenName
            let familyName = user.profile?.familyName
           
            let profilePicUrl = user.profile?.imageURL(withDimension: 320)
            
            // back end service + home screen
            print(userId ?? "" ) // social id send it to the server
            self.servireSocialAction(socialType: "google", social_account_id: userId ?? "" , userName:  emailAddress  ?? "", lastName: familyName ?? "", firstName: firstName ?? "", phone: ""  )
            
            
        }
        
    }
   // customerSocial
    
}




//MARK: - LOGIN WITH APPLE


extension additionalLoginScreen  : ASAuthorizationControllerDelegate{
    
    private func loginWithApple () {
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        let authorizationController = ASAuthorizationController(authorizationRequests: [request])
        authorizationController.delegate = self
        authorizationController.performRequests()
    }
    
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as?  ASAuthorizationAppleIDCredential {
            let userIdentifier = appleIDCredential.user
            let fullName = appleIDCredential.fullName
            let email = appleIDCredential.email
           
            print("User id is \(userIdentifier) \n Full Name is \(String(describing: fullName)) \n Email id is \(String(describing: email))")
            var nameToSent = ""
            print(userIdentifier) // == social id
          //  self.SocialID = userIdentifier
            if email != nil {
                print("✅")
            } else {
                print("❌")
            }
            self.servireSocialAction(socialType: "apple", social_account_id: userIdentifier , userName:  email ?? ""  , lastName: appleIDCredential.fullName?.familyName ?? "" , firstName: appleIDCredential.fullName?.givenName ?? "", phone: ""  )
          
        }
    }
    
    
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        print(error)
    }
}

//MARK: - LOGIN WITH FACEBOOK



extension additionalLoginScreen   {
    
    
//    func loginButton(_ loginButton: FBSDKLoginKit.FBLoginButton, didCompleteWith result: FBSDKLoginKit.LoginManagerLoginResult?, error: (Error)?) {
//        fetchFacebookUserData()
//    }
//    
//    func loginButtonDidLogOut(_ loginButton: FBSDKLoginKit.FBLoginButton) {
//        
//    }
    
    

    func loginWithFacebook () {
        print("🎁🎁🎁🎁")
        let loginManager = LoginManager()
        loginManager.logIn(permissions: ["public_profile", "email" ], from: self) { (result, error) in
                       print("🎁🎁🎁🎁")
                       print(result)
                       print(result?.token)
                       if let error = error {
                           // Handle login error here
                           print("Error: \(error.localizedDescription)")
                       } else if let result = result, !result.isCancelled {
                           // Login successful, you can access the user's Facebook data here
                           self.fetchFacebookUserData()
                       } else {
                           // Login was canceled by the user
                           print("Login was cancelled.")
                       }
                   }
    }
    
    
    
     func fetchFacebookUserData() {
        if AccessToken.current != nil {
            // You can make a Graph API request here to fetch user data
            GraphRequest(graphPath: "me", parameters: ["fields": "id, name, email"]).start { (connection, result, error) in
                if let error = error {
                    print("🎁")
                    // Handle API request error here
                    print("Error: \(error.localizedDescription)")
                } else if let userData = result as? [String: Any] {
                    print("🎁🎁🎁🎁")
                    // Access the user data here
                    let userID = userData["id"] as? String
                    let name = userData["name"] as? String

                    // Handle the user data as needed
                    print("User ID: \(userID ?? "")")
                    print("Name: \(name ?? "")")
                    
                }
            }
        } else {
            print("🎁🎁🎁🎁")
            print("No active Facebook access token.")
        }
    }
}

