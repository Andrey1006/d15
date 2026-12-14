
import UIKit
import SwiftUI

class DOPSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let viewController = ViewController()

        let window = UIWindow(windowScene: windowScene)
        window.rootViewController = viewController
        window.makeKeyAndVisible()
        self.window = window

        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        appDelegate.initialVC = viewController
        appDelegate.start(viewController: viewController)
    }
}
