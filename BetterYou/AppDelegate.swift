import UIKit
import SwiftUI
import Combine

// Class to manage the paywall state centrally
class PaywallManager: ObservableObject {
    @Published var shouldShowPaywall: Bool = false
}

// Global instance to be shared across views
let paywallManager = PaywallManager()

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        // App finished launching
        return true
    }
    
    // This is called whenever the app enters the foreground (including first launch)
    func applicationDidBecomeActive(_ application: UIApplication) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                paywallManager.shouldShowPaywall = true
            }
    }
}
