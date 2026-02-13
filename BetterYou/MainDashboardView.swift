import SwiftUI

struct MainDashboardView: View {
    @ObservedObject var vm: ChallengeViewModel
    @ObservedObject var progressStore: ProgressStore
    
    @State private var viewMode: ViewMode = .swipe
    @State private var showUpgrade = false
    @State private var selectedDay: DayChallenge? = nil
    
    enum ViewMode: String {
        case swipe, grid
    }
    
    // Logic mirrored from ChallengePage.js
    private var progressPercent: Double {
        guard !vm.days.isEmpty else { return 0 }
        return Double(progressStore.completedDaysCount) / 31.0
    }
    
    private var motivationalMessage: String {
        let p = progressPercent
        if p == 0 { return "Your transformation begins today" }
        if p < 0.25 { return "Every step forward is progress" }
        if p < 0.50 { return "You're building something beautiful" }
        if p < 0.75 { return "Momentum is on your side" }
        if p < 1.0 { return "The finish line is in sight" }
        return "You've completed your journey!"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "f8fafc").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        headerCard
                        
                        // Custom Pill View Switcher (React style)
                        HStack(spacing: 4) {
                            viewSwitcherButton(title: "Cards", icon: "square.stack", mode: .swipe)
                            viewSwitcherButton(title: "Grid", icon: "square.grid.3x3", mode: .grid)
                            
                            Spacer()
                        }
                        .padding(4)
                        .background(Color.emerald.opacity(0.1))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .padding(.horizontal)
                        
                        if viewMode == .swipe {
                            SwipeableCalendarView(
                                days: vm.days,
                                daysUnlocked: vm.daysUnlocked,
                                progressStore: progressStore,
                                onDayTap: { selectedDay = $0 },
                                onLockedTap: { showUpgrade = true }
                            )
                        } else {
                            CalendarGridView(
                                days: vm.days,
                                daysUnlocked: vm.daysUnlocked,
                                progressStore: progressStore,
                                onDayTap: { selectedDay = $0 },
                                onLockedTap: { showUpgrade = true }
                            )
                        }
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("BetterYou")
            .navigationBarTitleDisplayMode(.inline)
            .task { await vm.load() }
            .sheet(item: $selectedDay) { day in
                DayDetailSheet(
                    day: day,
                    initialTasks: progressStore.progress(for: day.dayNumber)?.tasks ?? day.tasks(for: vm.userLevel),
                    userLevel: vm.userLevel,
                    onClose: { selectedDay = nil },
                    onSave: { updatedTasks in
                        let p = UserDayProgress(dayNumber: day.dayNumber, tasks: updatedTasks)
                        progressStore.setProgress(p)
                    }
                )
            }
            .sheet(isPresented: $showUpgrade) {
                // We are now passing the 'onClose' argument that the modal expects
                UpgradeModal(onClose: { showUpgrade = false })
            }
        }
    }
    
    private var headerCard: some View {
        VStack(spacing: 0) {
            // Top Section: Multi-color Gradient + Progress
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(Date().formatted(.dateTime.weekday(.wide).month(.wide).day()))
                            .font(.caption)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                        
                        Text(vm.user == nil ? "Start Your Journey" : "Welcome, \(vm.user?.fullName?.split(separator: " ").first ?? "User")")
                            .font(.system(size: 32, weight: .light, design: .rounded))
                    }
                    Spacer()
                }
                
                Text(motivationalMessage)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                
                // Progress Bar
                VStack(spacing: 8) {
                    HStack {
                        Text("Your Progress").font(.caption).bold()
                        Spacer()
                        Text("\(progressStore.completedDaysCount) of 31 days").font(.caption)
                    }
                    
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(.white.opacity(0.5)).frame(height: 8)
                            Capsule()
                                .fill(LinearGradient(colors: [Color(hex: "34d399"), Color(hex: "14b8a6")], startPoint: .leading, endPoint: .trailing))
                                .frame(width: geo.size.width * CGFloat(progressPercent), height: 8)
                        }
                    }
                    .frame(height: 8)
                }
            }
            .padding(24)
            .background(
                LinearGradient(colors: [Color(hex: "eef2ff"), Color(hex: "f5f3ff"), Color(hex: "fdf2f8")],
                               startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            
            // Bottom Section: 3-Column Stats Grid
            HStack(spacing: 0) {
                statColumn(value: "\(progressStore.completedDaysCount)", label: "Days Complete", icon: "target", color: .blue)
                Divider().background(Color.indigo.opacity(0.2)).padding(.vertical, 15)
                statColumn(value: "\(progressStore.currentStreak)", label: "Day Streak", icon: "sparkles", color: .orange)
                Divider().background(Color.indigo.opacity(0.2)).padding(.vertical, 15)
                statColumn(value: "\(Int(progressPercent * 100))%", label: "Journey", icon: "chart.line.uptrend.xyaxis", color: .emerald)
            }
            .frame(height: 90)
            .background(Color.white.opacity(0.4))
            .border(width: 1, edges: [.top], color: Color.indigo.opacity(0.1))
        }
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.indigo.opacity(0.2), lineWidth: 1))
        .padding(.horizontal)
        .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
    }
    
    private func statColumn(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(color)
                .padding(8)
                .background(color.opacity(0.1))
                .clipShape(Circle())
            
            Text(value).font(.headline).bold()
            Text(label).font(.system(size: 10)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func viewSwitcherButton(title: String, icon: String, mode: ViewMode) -> some View {
        Button { withAnimation(.spring(response: 0.3)) { viewMode = mode } } label: {
            HStack {
                Image(systemName: icon)
                Text(title)
            }
            .font(.caption.bold())
            .foregroundStyle(viewMode == mode ? .primary : .secondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(viewMode == mode ? Color.white : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .shadow(color: viewMode == mode ? .black.opacity(0.05) : .clear, radius: 2)
        }
        .buttonStyle(.plain)
    }
}
