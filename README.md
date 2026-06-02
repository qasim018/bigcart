# Opencart

# Minimum Version 13.0

### For setup the application:

- Go to `AppConfiguration.swift` file:
- write your key credential:

```
var BASE_DOMAIN = "xxxxxx:xxxxxxxxxxxxxxxxxxxxxxxxx"
var HOST_NAME = BASE_DOMAIN
var API_USER_NAME  = "xxxxx"
var API_KEY = "xxxxxxx"
```
# Add GoogleServices-Info.plist in the app:
Please follow https://firebase.google.com/docs/ios/setup
Add the GoogleServices-Info.plist file in your project.

# For setup color code in the app:

I have set some default color:  (All are Hexa form-data)

- Go To `Colors.xcassets` File

Follow the steps mentioned in the image.

- For **Primary Color:**    ![Click Here](https://prnt.sc/11fum9p)
    
- For **Accent Color:**    ![Click Here](https://prnt.sc/11ftqxg)
    
To Use these colors in code see `ThemeManager.swift` file code:

```
enum Colors {
    static let PRIMARY_COLOR =  UIColor(named: "PRIMARY_COLOR") 
    static let ACCENT_COLOR = UIColor(named: "ACCENT_COLOR")
 
    static let GRADIENTCOLOR: [UIColor] = [.white]
    static let STARGRADIENT: [UIColor] = [UIColor().HexToColor(hexString: "93BC4B"),
                                            UIColor().HexToColor(hexString: "9ED836")]
}

```

# For google Map key:

- Go to `AppDelegate.swift` file:
- change the:
- GMSServices.provideAPIKey("xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx");


# For Add New Localization:

i. Select project

ii. under project select **"localization"**

iii. click on "+"

iv. Add your required file.

v.  Now open `Localizable.strings (your_selected_lang)` file and then change the value according to your requirement. For Ex:

        home = "Home";
        
** to **

        home = "Required language";

ii. under project select **"localization"**

iii. click on "+"

iv. Add your required file.

v.  Now open `Localizable.strings (your_selected_lang)` file and then change the value according to your requirement. For Ex:

        home = "Home";
        
** to **

        home = "Required language";

## For change value

1: Select `Localizable.string` file

2: And change the value with the respective key.


# For Push Notification.
[Set UP Push Notification check ](https://mobikul.com/use-rich-push-notification-ios-using-swift-3-4/)


# For App icon & SplashScreen 

- Go to `Assets.xcassets`  folder and change this.


# For Placeholder 

- Go to  `Assets.xcassets`  Folder and change `placeholder` image.


# For Bundle ID & App Name :

- Select Projecrt & Targets 
- Change the Display name & BundleIdentifier
