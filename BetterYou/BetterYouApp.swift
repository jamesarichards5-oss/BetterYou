import SwiftUI

@main
struct BetterYouApp: App {
    // Inject the AppDelegate to capture lifecycle events
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    // Observe the PaywallManager
    @StateObject var paywall = paywallManager
    
    var body: some Scene {
        WindowGroup {
            // Your existing main app content (e.g., MainTabView)
            MainTabView()
                // Use .sheet to present the paywall over the entire view
                .sheet(isPresented: $paywall.shouldShowPaywall) {
                    UnlockFullAccessPopup(isPresented: $paywall.shouldShowPaywall)
                        // Use detention to make it look like a customized sheet as in the screenshot
                        .presentationDetents([.height(400)])
                        .presentationDragIndicator(.visible) // Add the drag bar
                }
                .accentColor(Color(hex: "8b5cf6")) // Your existing accent color
        }
    }
}
