import SwiftUI

struct MainTabView: View {
    @StateObject private var vm = ChallengeViewModel()
    @StateObject private var progressStore = ProgressStore()
    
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
            
        }
        .accentColor(Color(hex: "8b5cf6")) // Optional: Makes the active tab purple
        .task {
            // This is the "Engine" - without this, days = 0 and nothing shows up
            await vm.load()
        }
    }
}
