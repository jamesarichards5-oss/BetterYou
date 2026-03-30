import SwiftUI

struct MainTabView: View {
    @StateObject private var vm = ChallengeViewModel()
    @StateObject private var progressStore = ProgressStore()
    @StateObject var paywall = paywallManager
        // This looks for the system notification that the app is now in the foreground
        let appForegroundPublisher = NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
    
    var body: some View {
        TabView {
            // Tab 1: The 31-Day Challenge List/Grid
            MainDashboardView(vm: vm, progressStore: progressStore)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            // Tab 2: Progress & Stats
            ProgressDashboardView(
                days: vm.days,         // Pass the actual days array
                progressStore: progressStore        // Pass the progress store
            )
                .tabItem {
                    Label("Progress", systemImage: "chart.line.uptrend.xyaxis")
                }
            
            ResourceLibraryView()
                        .tabItem {
                            Label("Learn", systemImage: "book.fill")
                        }
            
            PlanTabView()
                    .tabItem { Label("Plan", systemImage: "crown") }
                
                ProfileSettingsView()
                    .tabItem { Label("You", systemImage: "person") }
            
        }
        .accentColor(Color(hex: "8b5cf6")) // Optional: Makes the active tab purple
        .task {
            // This is the "Engine" - without this, days = 0 and nothing shows up
            await vm.load()
        }
        
        // Listen for the app coming to the foreground
                .onReceive(appForegroundPublisher) { _ in
                    // Tiny delay to ensure the UI is ready
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        paywall.shouldShowPaywall = true
                    }
                }
                // The sheet itself
                .sheet(isPresented: $paywall.shouldShowPaywall) {
                    UnlockFullAccessPopup(isPresented: $paywall.shouldShowPaywall)
                        .presentationDetents([.height(400)])
                }
        
    }
}
