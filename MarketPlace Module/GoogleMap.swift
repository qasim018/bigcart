//
//  GoogleMap.swift
//  DondoloMarket
//
//  Created by Kunal Parsad on 11/09/17.
//  Copyright © 2017 Kunal Parsad. All rights reserved.
//

import UIKit
import GoogleMaps
import CoreLocation

class GoogleMap: UIViewController, GMSMapViewDelegate {
    var countryName:String = ""
    
    public var longitude:Double = 12.01
    public var latitude:Double = 11.01
    let geoCoder = CLGeocoder()
    var mapView: GMSMapView?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        let geoCoder = CLGeocoder()
        NetworkManager.sharedInstance.showLoader()
        geoCoder.geocodeAddressString(countryName) { (placemarks, error) in
            if let placemarks = placemarks{
                if let location = placemarks.first?.location{
                    self.latitude = location.coordinate.latitude
                    self.longitude = location.coordinate.longitude
                    self.drawMap()
                    NetworkManager.sharedInstance.dismissLoader()
                }
            }
            else {
                NetworkManager.sharedInstance.dismissLoader()
                return
            }
            NetworkManager.sharedInstance.dismissLoader()
        }
    }
    
    fileprivate func switchMapApperence() {
        if let mapData = NetworkManager.sharedInstance.googleMapApperenceData,
           let mapStyle = try? GMSMapStyle(jsonString: traitCollection.userInterfaceStyle == .dark ? mapData : "[]") {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                self?.mapView?.mapStyle = mapStyle
            }
        }
    }
    
    fileprivate func drawMap() {
        let camera = GMSCameraPosition.camera(withLatitude:self.latitude, longitude: self.longitude, zoom: 8)
        mapView = GMSMapView.map(withFrame: self.view.frame, camera: camera)
        mapView?.delegate = self
        switchMapApperence()
        self.view.addSubview(mapView ?? UIView())
        let marker = GMSMarker()
        marker.position = CLLocationCoordinate2D(latitude: self.latitude, longitude:self.longitude)
        marker.map = mapView
    }
    
    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        guard UIApplication.shared.applicationState == .active else {
            return
        }
        switchMapApperence()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NetworkManager.sharedInstance.dismissLoader()
    }
    
//    func getCoordinates() {
//        let post = NSMutableString();
//        cityName = cityName.trimmSpace().replacingOccurrences(of: " ", with: "%20")
//        post .appendFormat("https://maps.google.com/maps/api/geocode/json?sensor=false&address=%@", cityName as CVarArg)
//        post.appendFormat("&key=%@", GoogleSearchKey as CVarArg)
//        guard let requestUrl = URL(string:post as String) else { return }
//        let request = URLRequest(url:requestUrl)
//        let task = URLSession.shared.dataTask(with: request) {
//            (data, response, error) in
//            if error == nil,let usableData = data {
//                do {
//                    let json = try JSONSerialization.jsonObject(with: usableData, options:JSONSerialization.ReadingOptions()) as (AnyObject)
//                    let googleJson:JSON = JSON(json);
//                    let dict = googleJson["results"][0];
//                    self.latitude = dict["geometry"]["location"]["lat"].doubleValue
//                    self.longitude = dict["geometry"]["location"]["lng"].doubleValue
//                    DispatchQueue.main.async {
//                        self.drawMap()
//                    }
//
//                }catch {
//                }
//            }
//        }
//        task.resume()
//    }
}
