import SwiftUI

struct MainTabView: View {
    @StateObject private var vm = ChallengeViewModel()
    @StateObject private var progressStore = ProgressStore()
    
    var body: some View {
        TabView {
            // Tab 1: The Interactive Dashboard (Home)
            MainDashboardView(vm: vm, progressStore: progressStore)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
            
            // Tab 2: The 31-Day Challenge List/Grid
            ChallengeView()
                .tabItem {
                    Label("Challenges", systemImage: "calendar")
                }
            
            // Tab 3: Progress & Stats
            ProgressDashboardView(progressStore: progressStore, vm: vm)
                .tabItem {
                    Label("Stats", systemImage: "chart.bar.fill")
                }
        }
        .task {
            // This is the "Engine" - without this, days = 0 and nothing shows up
            await vm.load()
        }
    }
}
