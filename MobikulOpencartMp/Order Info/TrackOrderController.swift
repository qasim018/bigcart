//
/**
 * Webkul Software.
 * @package  OC
 * @Category Webkul
 * @author Webkul <support@webkul.com>
 * FileName: TrackOrderController.swift
 * @Copyright (c) 2010-2019 Webkul Software Private Limited (https://webkul.com)
 * @license https://store.webkul.com/license.html ASL Licence
 * @link https://store.webkul.com/license.html
 
 */


import UIKit
import GoogleMaps

class TrackOrderController: UIViewController {
    
    //MARK:- Outlets
    @IBOutlet weak var blurView: UIVisualEffectView!
    @IBOutlet weak var updatingLabel: UILabel!
    @IBOutlet var gmsMapView: GMSMapView!
    
    //MARK:- Properties
    let defaults = UserDefaults.standard;
    var boy_id = ""
    var timer: Timer?
    var savedCoordinates: (Double?, Double?) = (0,0)
    fileprivate var coordinateList = [TrackList]()
    
    //MARK:- View Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        updatingLabel.text = "updating".localised
        blurView.layer.cornerRadius = 5
        blurView.layer.masksToBounds = true
        blurView.isHidden = true
        self.view.bringSubviewToFront(blurView)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        self.callingHttppApi()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        timer?.invalidate()
    }
    
    private func setUpMap(_ origin: (Double, Double), _ destination: (Double, Double)) {
        
        let camera = GMSCameraPosition.camera(withLatitude: origin.0,
                                              longitude: origin.1,
                                              zoom: 5.0,
                                              bearing: 30,
                                              viewingAngle: 40)
        
        gmsMapView.animate(to: camera)
        let marker1 = GMSMarker()
        marker1.position = CLLocationCoordinate2D(latitude: origin.0, longitude: origin.1)
        marker1.map = gmsMapView
        
        let marker2 = GMSMarker()
        marker2.position = CLLocationCoordinate2D(latitude: destination.0, longitude: destination.1)
        marker2.map = gmsMapView
        let path = GMSMutablePath()
        self.coordinateList.forEach {  trackList in
            path.add(CLLocationCoordinate2D(latitude: trackList.lat, longitude: trackList.lon))
        }
        let polygon = GMSPolygon(path: path)
        polygon.strokeColor = .blue
        polygon.strokeWidth = 2
        polygon.map = gmsMapView
    }
    
    private func doFurtherProcessing() {
        guard self.coordinateList.count > 0 else { return }
        let startingCoords = (lat: self.coordinateList.first?.lat ?? 0.00, long: self.coordinateList.first?.lon ?? 0.00)
        let endingCoords = (lat: self.coordinateList.last?.lat ?? 0.00, long: self.coordinateList.last?.lon ?? 0.0)
        
        if (startingCoords) != savedCoordinates {
            setUpMap(startingCoords, endingCoords)
            savedCoordinates = startingCoords
        }
        if timer == nil {
            timer = Timer.scheduledTimer(timeInterval: 10, target: self, selector: #selector(checkPositions), userInfo: nil, repeats: true)
        }
    }
    
    @objc private func checkPositions() {
        callingHttppApi()
    }
    
    
    //MARK:- Network API
    func callingHttppApi() {
        blurView.isHidden = false
        let sessionId = self.defaults.object(forKey:"wk_token");
        var requstParams = [String:Any]();
        requstParams["wk_token"] = sessionId;
        requstParams["id"] = boy_id
        
        NetworkManager.sharedInstance.callingHttpRequest(
            params: requstParams,
            apiname: "deliveryboy/getTrackData",
            cuurentView: self)
        { success, responseObject in
            if success == 1 {
                let dict = responseObject as! NSDictionary;
                if dict.object(forKey: "fault") != nil{
                    let fault = dict.object(forKey: "fault") as! Bool;
                    if fault {
//                        self.loginRequest()
                        NetworkManager.sharedInstance.loginRequest(
                            currentView: self) {
                            self.callingHttppApi()
                        }
                    }
                } else {
                    self.blurView.isHidden = true
                    let resultDict : JSON = JSON(responseObject!)
                    if resultDict["error"].number == 1{
                        NetworkManager.sharedInstance.showWarningSnackBar(msg:resultDict["message"].stringValue)
                    } else {
                        let json = JSON(responseObject as! NSDictionary)
                        if let array = json["track"].array {
                            self.coordinateList = array.map({
                                TrackList(data: $0)
                            })
                        }
                        self.doFurtherProcessing()
                    }
                }
            } else if success == 2 {
                NetworkManager.sharedInstance.dismissLoader()
                self.callingHttppApi();
            }
        }
    }
    
    func loginRequest() {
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
        NetworkManager.sharedInstance.callingHttpRequest(
            params: loginRequest,
            apiname: "common/apiLogin",
            cuurentView: self)
        { val, responseObject in
            if val == 1{
                let dict = responseObject as! NSDictionary
                self.defaults.set(dict.object(forKey: "wk_token") as! String, forKey: "wk_token")
                self.defaults.set(dict.object(forKey: "language") as! String, forKey: "language")
                self.defaults.set(dict.object(forKey: "currency") as! String, forKey: "currency")
                self.defaults.synchronize();
                self.callingHttppApi()
            } else if val == 2 {
                NetworkManager.sharedInstance.dismissLoader()
                self.loginRequest();
            }
        }
    }
    
    //MARK:- Model
    fileprivate struct TrackList {
        var lat: Double
        var lon: Double
        init(data: JSON) {
            lat = data["lat"].doubleValue
            lon = data["lon"].doubleValue
        }
    }
}
