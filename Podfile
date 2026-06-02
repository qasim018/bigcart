# Uncomment the next line to define a global platform for your project
# platform :ios, '9.0'



# source 'https://cdn.cocoapods.org/'

source 'https://github.com/CocoaPods/Specs.git'

target 'bigcart' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for bigcart



  pod 'Alamofire',  '~> 4.9'
 
  pod 'Firebase/Core'
  pod 'Firebase/Database'
  pod 'Firebase/Messaging'
  pod 'FirebaseInstanceID'
  pod "Firebase/MLVision"
  pod "Firebase/MLVisionLabelModel"
  pod "Firebase/MLVisionTextModel"
  pod 'Firebase/Analytics'
  pod 'Firebase/Crashlytics'
  pod 'MaterialComponents/ActivityIndicator'
  pod 'IQKeyboardManagerSwift'
  pod 'FSPagerView'
  pod 'WhatsNewKit'
  pod 'TransitionButton'
  pod 'SDWebImage'
  pod 'ActionSheetPicker-3.0'
  pod 'Siren' , '4.2.2'
  pod 'RealmSwift'
  pod 'SwiftKeychainWrapper'
  pod 'SwiftMessages'
  pod 'lottie-ios'
  pod 'Protobuf', '= 3.22.1'
  pod 'MaterialComponents/TextFields'
  pod 'MaterialComponents/TextControls+FilledTextAreas'
  pod 'MaterialComponents/TextControls+FilledTextFields'
  pod 'MaterialComponents/TextControls+OutlinedTextAreas'
  pod 'MaterialComponents/TextControls+OutlinedTextFields'
  pod 'VBRRollingPit'
  pod 'CHIPageControl/Jaloro'
  pod 'PureLayout'
  pod 'TamaraSDK'
  
  pod 'ProgressHUD', '~> 14.1'
  pod 'PayTabsSDK', '~> 6.6.6'
  pod 'GoogleMaps'
  pod 'GooglePlaces'
  pod 'GoogleSignIn'
  pod 'GoogleSignInSwiftSupport'
  pod 'FBSDKCoreKit'
  pod 'FBSDKLoginKit'
  
  
 
          
             
  post_install do |installer_representation|
      installer_representation.pods_project.targets.each do |target|
          target.build_configurations.each do |config|
            config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '13.0'
              config.build_settings['ONLY_ACTIVE_ARCH'] = 'NO'
              config.build_settings['BUILD_LIBRARY_FOR_DISTRIBUTION'] = 'YES'
              config.build_settings['CODE_SIGNING_ALLOWED'] = "NO"
              config.build_settings['EXPANDED_CODE_SIGN_IDENTITY'] = ""
              config.build_settings["EXCLUDED_ARCHS[sdk=iphonesimulator*]"] = "arm64"
          end
      end
  end
  
  
  
end
 


