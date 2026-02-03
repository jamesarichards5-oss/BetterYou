import SwiftUI

struct MainDashboardView: View {
    @ObservedObject var vm: ChallengeViewModel
    @ObservedObject var progressStore: ProgressStore
    @State private var selectedDay: DayChallenge?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Gamification Bar from your previous code
                    if let user = vm.user {
                        GamificationHeaderView(user: user)
                    }

                    // The Swiper component
                    SwipeableCalendarView(
                        days: vm.days,
                        daysUnlocked: vm.daysUnlocked,
                        progressStore: progressStore,
                        onDayTap: { day in selectedDay = day },
                        onLockedTap: { /* Show Upgrade Modal */ }
                    )
                    .frame(height: 380)

                    CategoryLegendView(preferred: .constant(Set(vm.user?.preferredCategories ?? [])))
                }
                .padding()
            }
            .background(Color(hex: "f8fafc"))
            .navigationTitle("BetterYou")
            .sheet(item: $selectedDay) { day in
                // This connects the swiper to the actual task list!
                DayDetailSheet(
                    day: day,
                    initialTasks: progressStore.progress(for: day.dayNumber)?.tasks ?? [],
                    userLevel: vm.userLevel,
                    onClose: { selectedDay = nil },
                    onSave: { updatedTasks in
                        // Save progress logic here
                    }
                )
            }
        }
    }
}
