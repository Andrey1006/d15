
import SwiftUI
import FirebaseCore
import FirebaseInstallations
import FirebaseRemoteConfigInternal

@main
class AppDelegate: UIResponder, UIApplicationDelegate, UNUserNotificationCenterDelegate {
    weak var initialVC: ViewController?
    static var orientationLock = UIInterfaceOrientationMask.all
    private(set) var remoteConfig: RemoteConfig?
    private let hasRequestedReviewKey = "hasRequestedReview"
    private let launchCountKey = "launchCount"

    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {

        FirebaseApp.configure()

        remoteConfig = RemoteConfig.remoteConfig()
        setupRemoteConfig()

        return true
    }

    func application(_ application: UIApplication,
                     configurationForConnecting connectingSceneSession: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "Default", sessionRole: connectingSceneSession.role)
        config.delegateClass = DOPSceneDelegate.self
        return config
    }
    
    func setupRemoteConfig() {
        let settings = RemoteConfigSettings()
        settings.minimumFetchInterval = 0
        remoteConfig?.configSettings = settings
    }
    
    func application(_ application: UIApplication,
                     supportedInterfaceOrientationsFor window: UIWindow?) -> UIInterfaceOrientationMask {
        return AppDelegate.orientationLock
    }
    
    
    func start(viewController: ViewController) {
        let defaults = UserDefaults.standard
        
        if defaults.bool(forKey: "alwaysOpenApp") == true {
            DispatchQueue.main.async {
                viewController.openApp()
            }
            return
        }
        
        remoteConfig?.fetch { [weak self] status, error in
            guard let self = self else { return }
            
            if let _ = error {
                defaults.set(true, forKey: "alwaysOpenApp")
                DispatchQueue.main.async {
                    viewController.openApp()
                }
                return
            }
            
            if status == .success {
                self.remoteConfig?.activate { _, error in
                    DispatchQueue.main.async {
                        
                        if error != nil {
                            defaults.set(true, forKey: "alwaysOpenApp")
                            viewController.openApp()
                            return
                        }
                        
                        guard let stringFire = self.remoteConfig?.configValue(forKey: "bingo").stringValue,
                              !stringFire.isEmpty else {
                            defaults.set(true, forKey: "alwaysOpenApp")
                            viewController.openApp()
                            return
                        }
                        
                        if let finalURL = defaults.string(forKey: "value") {
                            viewController.openWebIfValid(stringURL: finalURL)
                            return
                        }
                        
                        let stringURL = viewController.createURL(mainURL: stringFire)
                        
                        guard let url = URL(string: stringURL) else {
                            defaults.set(true, forKey: "alwaysOpenApp")
                            viewController.openApp()
                            return
                        }
                        
                        if UIApplication.shared.canOpenURL(url) {
                            viewController.openWebIfValid(stringURL: stringURL)
                        } else {
                            defaults.set(true, forKey: "alwaysOpenApp")
                            viewController.openApp()
                        }
                    }
                }
                
            } else {
                defaults.set(true, forKey: "alwaysOpenApp")
                DispatchQueue.main.async {
                    viewController.openApp()
                }
            }
        }
    }
}
