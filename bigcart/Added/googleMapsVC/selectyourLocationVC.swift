//
//  selectyourLocationVC.swift
//  bigcart
//
//  Created by Reham Ayman on 09/01/2024.
//

import UIKit
import GoogleMaps
import GooglePlaces
import CoreLocation
import MapKit


protocol sendDataBackDelegate {
    func finishPassing(location: String , lat:Double , lng:Double , postalCode : String , country : String  , state : String , city : String )
}

class SelectLocationViewController: UIViewController ,CLLocationManagerDelegate,UIGestureRecognizerDelegate , GMSMapViewDelegate{
    @IBOutlet weak var confirmationBtn: UIButton!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var googleMap: GMSMapView!

    @IBOutlet weak var exitOutlet: UIButton!
    @IBOutlet weak var mainView: UIView!
    // let googleKey = defaults.string(forKey: "AIzaSyBrEyBXL7xP6XwzTnybqmYciGjjxsYF5xI")
    let locationManager = CLLocationManager()
    var matchingItems: [MKMapItem] = [MKMapItem]()
    var delegate: sendDataBackDelegate?
    let Storeannotation = ImageAnnotation()
    let userAnnotaion = ImageAnnotation()
    var lat:Double?
    var lng:Double?
    var marker = GMSMarker()
    var titleView = ""
    var isRecive = ""
    var postalCode = ""
    var Country = ""
    var city = ""
    var state = ""
    
  
    override func viewDidLoad() {
        requestLocationAccess()
        self.mainView.layer.addBasicShadow(cornerRadius: 20)
        locationManager.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.requestLocation()
        setMapview()
        self.exitOutlet.layer.addBasicShadow(cornerRadius: 20 )
    }
    
    
    
    func setMapview() {
        locationManager.requestLocation()
        locationManager.startUpdatingLocation()
        googleMap.delegate = self
        self.locationLabel.isUserInteractionEnabled = true
        let imageView = UIImageView(image: UIImage(named: "Gro"))
        imageView.center = self.view.center
        self.googleMap?.addSubview(imageView)
        self.googleMap.settings.myLocationButton = true
        googleMap.isMyLocationEnabled = true
        self.locationLabel.text = "Your Location".localized
        
      //  self.confirmationBtn.setTitle("Confirmation".localized, for: .normal)
        do {
                    // Set the map style by passing the URL of the local file.
                    if let styleURL = Bundle.main.url(forResource: "googleMapsStyle", withExtension: "json") {
                        googleMap.mapStyle = try GMSMapStyle(contentsOfFileURL: styleURL)

                    } else {
                        NSLog("Unable to find style.json")
                    }
                } catch {
                    NSLog("One or more of the map styles failed to load. \(error)")
                }
        
        
        
    }
    
    

    
    
    
    func makeButtonSelected(btn:UIButton){
        btn.backgroundColor = UIColor(named: "MainColor")
        btn.setTitleColor(#colorLiteral(red: 0.968627451, green: 0.968627451, blue: 0.968627451, alpha: 1), for: .normal)
    }
    
    func makeButtonUnSelected(btn:UIButton){
        btn.backgroundColor = #colorLiteral(red: 0.968627451, green: 0.968627451, blue: 0.968627451, alpha: 1)
        btn.setTitleColor(UIColor(named: "MainColor"), for: .normal)
        
    }
    
    
    func mapView(_ mapView: GMSMapView, idleAt position: GMSCameraPosition) {
        
        self.lat = mapView.camera.target.latitude
        self.lng = mapView.camera.target.longitude
        let position = CLLocationCoordinate2DMake(self.lat!, self.lng!)
        marker.position = position
        print("geeetAdddress")
       
        
        getAddress(lat:self.lat! , Lng: self.lng!)
    }
    
    
    
    
    func getAddress(lat: Double , Lng: Double){
        
        let geocoder = GMSGeocoder()
        geocoder.reverseGeocodeCoordinate(CLLocationCoordinate2D(latitude: lat, longitude: Lng )) { response, error in
         
        if error != nil {
                        print("reverse geodcode fail: \(error!.localizedDescription)")
                    } else {
                        if let places = response?.results() {
                            if let place = places.first {
                                if let lines = place.lines {
                                    
                                    print("GEOCODE: Formatted Address: \(lines)")
                                    self.locationLabel.text = lines[0]
                                    self.Country =  place.country ?? ""
                                    self.postalCode = place.postalCode ?? ""
                                    self.city =   place.subLocality ?? ""
                                    self.state =  place.locality ?? ""
                                    print("-----------")
                                    print(place.country ?? "")
                                    print(place.locality ?? "")
                                    print(place.subLocality ?? "")
                                    print(place.thoroughfare ?? "" )
                                    
                                }

                            } else {
                                print("GEOCODE: nil first in places")
                            }
                        } else {
                            print("GEOCODE: nil in places")
                        }
                    }
        }
        
        
        
        
        
        
    }
    
 
    
    @IBAction func exitGoogleMaps(_ sender: UIButton) {
        self.dismiss(animated: true )
    }
    
    @IBAction func chooseLocationBtnPressed(_ sender: Any) {
        if self.locationLabel.text?.isEmpty == false  {
            if (self.locationLabel.text == "موقعك" || self.locationLabel.text == "Your Location") {
                Alert.showAlertOnVC(target: self, title: "You must choose a Location".localized, message: "Mark the location on the map".localized)            }else{
                    delegate?.finishPassing(location: locationLabel.text! , lat: self.lat! , lng: self.lng! , postalCode:  self.postalCode , country:  self.Country , state : self.state, city : self.city )
                self.dismiss(animated: true)
                
               // self.navigationController?.popViewController(animated: true)
            }
            
        }
        else{
            Alert.showAlertOnVC(target: self, title: "You must choose a Location".localized, message: "Mark the location on the map".localized)
        }
    }
    
    func requestLocationAccess() {
        let manager = CLLocationManager()
     
        let status = manager.authorizationStatus
        
        switch status {
        case .authorizedAlways, .authorizedWhenInUse :
            return
            
        case .denied, .restricted:
            print("location access denied")
            
        default:
            locationManager.requestWhenInUseAuthorization()
        }
    }
    let regionRadius: CLLocationDistance = 100
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        print("listen")
        
        
        
        centerMapOnLocation(location: locationManager.location!)
        self.locationManager.stopUpdatingLocation()
        
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("☹️")
        print(error)
        Alert.showAlertOnVC(target: self, title: "Make sure GPS is open".localized, message: "")
    }
    
    func centerMapOnLocation(location: CLLocation){
        let camera = GMSCameraPosition.camera(withLatitude: location.coordinate.latitude, longitude: location.coordinate.longitude, zoom: 17.0)
        self.googleMap.camera = camera
        
    }
    
    
    
    
    
    func getCoordinateBounds(latitude:CLLocationDegrees ,
                             longitude:CLLocationDegrees,
                             distance:Double = 0.23)->GMSCoordinateBounds{
        let center = CLLocationCoordinate2D(latitude: latitude,
                                            longitude: longitude)
        let northEast = CLLocationCoordinate2D(latitude: latitude + distance, longitude: longitude + distance)
        let southWest = CLLocationCoordinate2D(latitude: latitude - distance, longitude: longitude - distance)
        
        
        return GMSCoordinateBounds(coordinate: northEast,
                                   coordinate: southWest)
        
    }
    
    
}


class Alert {
    
    class func showAlertOnVC(target: UIViewController, title: String, message: String) {
        let title = title
        let message = message
        
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ok".localized, style: .default, handler: nil))
        target.present(alert, animated: true, completion: nil)
    }
    
    class func showAlert(target: UIViewController, title: String, message: String, okAction: String, actionCompletion: ((UIAlertAction) -> Void)?) {
        
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: okAction, style: .default, handler: actionCompletion))
        target.present(alert, animated: true, completion: nil)
    }
    
    class func openSetting(target:UIViewController){
        
            let alertController = UIAlertController(title: "I can not locate you 📍".localized, message: "Open GPS".localized, preferredStyle: .alert)
            let okAction = UIAlertAction(title: "Open Setting".localized, style: UIAlertAction.Style.default) {
                UIAlertAction in
                guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                    return
                }
                if UIApplication.shared.canOpenURL(settingsUrl) {
                    UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                    })
                }
            }
            let cancelAction = UIAlertAction(title: "Cancel".localized, style: UIAlertAction.Style.cancel) {
                UIAlertAction in
              
            }
            // Add the actions
            alertController.view.tintColor = UIColor(named:  "MainColor")
            alertController.addAction(okAction)
            alertController.addAction(cancelAction)

            // Present the controller
            target.present(alertController, animated: true, completion: nil)
            
    }
    
    
}
class ImageAnnotation : NSObject, MKAnnotation {
    var coordinate: CLLocationCoordinate2D
    var title: String?
    var annotationImage: UIImage?
    var isClicked: Bool = false
    var viewTag: Int?
    
    override init() {
        self.coordinate = CLLocationCoordinate2D()
        self.title = nil
        self.annotationImage = nil
        self.viewTag = nil
    }
}
