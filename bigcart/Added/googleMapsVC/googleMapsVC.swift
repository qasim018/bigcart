//
//  googleMapsVC.swift
//  bigcart
//
//  Created by Reham Ayman on 09/01/2024.
//

import UIKit
import CoreLocation
import GoogleMaps

class googleMapsVC: UIViewController  {

    
    
    //MARK: - VARS
    
    let locationManager = CLLocationManager()
    var marker = GMSMarker()
    
    
    //MARK: - OUTLETS
    
    @IBOutlet weak var confirmOutlet: UIButton!
    @IBOutlet weak var locationLabel: UILabel!
    @IBOutlet weak var googleView: GMSMapView!
    
       
    @IBOutlet weak var mainView: UIView!
    //MARK: - MAIN VIEW CYCYLE
    override func viewDidLoad() {
        super.viewDidLoad()

        self.setMapview()
        self.confirmOutlet.layer.cornerRadius = 10
        self.mainView.layer.addBasicShadow(cornerRadius: 20 )
        
    }
    
    
    func setMapview() {
        locationManager.delegate = self
        googleView.delegate = self
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        self.locationLabel.isUserInteractionEnabled = true
        let imageView = UIImageView(image: UIImage(named: "Gro"))
        imageView.center = self.view.center
      
        self.googleView?.addSubview(imageView)
        googleView.isMyLocationEnabled = true
        
     
        
        
        do {
                    // Set the map style by passing the URL of the local file.
                    if let styleURL = Bundle.main.url(forResource: "googleMapsStyle", withExtension: "json") {
                        googleView.mapStyle = try GMSMapStyle(contentsOfFileURL: styleURL)

                    } else {
                        NSLog("Unable to find style.json")
                    }
                } catch {
                    NSLog("One or more of the map styles failed to load. \(error)")
                }
        
        
    }
    

  
    
    
    
    //MARK: - ACTIONS
     

    @IBAction func confirmAction(_ sender: UIButton) {
        
        
    }
    
    
    @IBAction func dismissButton(_ sender: Any) {
        self.dismiss(animated: true )
    }
    
    
}
