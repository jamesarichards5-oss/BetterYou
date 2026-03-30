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
                        DashboardBottomSection()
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

struct DashboardBottomSection: View {
    // State variables to make the cards interactive
    @State private var selectedEnergy: String? = nil
    @State private var selectedMood: String? = nil
    @State private var selectedFocusAreas: Set<String> = ["Relationships", "Productivity", "Mindfulness"]
    
    var body: some View {
        VStack(spacing: 24) {
            dailyCheckInCard
            gamificationBanner
            focusAreasSection
        }
        .padding(.horizontal)
        .padding(.bottom, 30)
    }
    
    // MARK: - 1. Daily Check-in Card
    private var dailyCheckInCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack(spacing: 12) {
                LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .frame(width: 44, height: 44)
                    .mask(Image(systemName: "heart.fill").font(.system(size: 20)))
                    .background(Color.pink.opacity(0.1))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Daily Check-in")
                        .font(.system(size: 16, weight: .bold))
                    Text("How are you feeling today?")
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)
                }
            }
            
            // Energy Level
            VStack(alignment: .leading, spacing: 12) {
                Text("Energy Level")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 12) {
                    energyButton(emoji: "😴", label: "Low Energy")
                    energyButton(emoji: "😊", label: "Medium Energy")
                    energyButton(emoji: "⚡️", label: "High Energy")
                }
            }
            
            // Overall Mood
            VStack(alignment: .leading, spacing: 12) {
                Text("Overall Mood")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.secondary)
                
                HStack(spacing: 10) {
                    moodButton(emoji: "😰", label: "Stressed")
                    moodButton(emoji: "😐", label: "Neutral")
                    moodButton(emoji: "😊", label: "Good")
                    moodButton(emoji: "🤩", label: "Great")
                }
            }
            
            // Save Button
            Button(action: {
                // Save action here
            }) {
                HStack {
                    Image(systemName: "checkmark.circle")
                    Text("Save Check-in")
                }
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    LinearGradient(colors: [Color.purple.opacity(0.6), Color.pink.opacity(0.8)], startPoint: .leading, endPoint: .trailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .padding(.top, 4)
        }
        .padding(20)
        .background(
            LinearGradient(colors: [Color.purple.opacity(0.03), Color.pink.opacity(0.05)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.pink.opacity(0.1), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.03), radius: 10, x: 0, y: 5)
    }
    
    // MARK: - 2. Gamification Banner
    private var gamificationBanner: some View {
        VStack(spacing: 16) {
            HStack(spacing: 0) {
                statItem(icon: "trophy", title: "Level", value: "1")
                Spacer()
                statItem(icon: "bolt", title: "XP", value: "0")
                Spacer()
                statItem(icon: "circle.hexagongrid", title: "Coins", value: "0")
                Spacer()
                statItem(icon: "star", title: "Badges", value: "0")
            }
            
            VStack(spacing: 8) {
                HStack {
                    Text("Progress to Level 2")
                    Spacer()
                    Text("0%")
                }
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white.opacity(0.9))
                
                // Progress Bar Track
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.2))
                            .frame(height: 6)
                        
                        Capsule()
                            .fill(Color.white)
                            .frame(width: 0, height: 6) // Change 0 to geometry.size.width * progress for actual progress
                    }
                }
                .frame(height: 6)
            }
        }
        .padding(20)
        .background(
            LinearGradient(colors: [Color(red: 0.5, green: 0.3, blue: 0.9), Color(red: 0.9, green: 0.2, blue: 0.6)], startPoint: .leading, endPoint: .trailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: Color.purple.opacity(0.3), radius: 8, x: 0, y: 4)
    }
    
    // MARK: - 3. Focus Areas
    private var focusAreasSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your Focus Areas")
                    .font(.system(size: 16, weight: .bold))
                Text("Select areas to prioritize in your calendar")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    focusCard(title: "Wellness", icon: "leaf", color: .green)
                    focusCard(title: "Productivity", icon: "bolt", color: .blue)
                    focusCard(title: "Relationships", icon: "heart", color: .purple)
                    focusCard(title: "Mindfulness", icon: "brain.head.profile", color: .orange)
                    focusCard(title: "Growth", icon: "chart.line.uptrend.xyaxis", color: .red)
                }
            }
            
            // Footer Text
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                Text("\(selectedFocusAreas.count) areas prioritized")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.green)
            }
            .frame(maxWidth: .infinity)
        }
    }
    
    // MARK: - Helper View Builders
    
    private func energyButton(emoji: String, label: String) -> some View {
        let isSelected = selectedEnergy == label
        return Button(action: { selectedEnergy = label }) {
            VStack(spacing: 8) {
                Text(emoji).font(.system(size: 24))
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(isSelected ? .black : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.purple : Color.clear, lineWidth: 2)
            )
            .shadow(color: Color.black.opacity(0.02), radius: 5, x: 0, y: 2)
        }
    }
    
    private func moodButton(emoji: String, label: String) -> some View {
        let isSelected = selectedMood == label
        return Button(action: { selectedMood = label }) {
            VStack(spacing: 8) {
                Text(emoji).font(.system(size: 24))
                Text(label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(isSelected ? .black : .secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.pink : Color.clear, lineWidth: 2)
            )
            .shadow(color: Color.black.opacity(0.02), radius: 5, x: 0, y: 2)
        }
    }
    
    private func statItem(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(Color.white.opacity(0.2))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.8))
                Text(value)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
    }
    
    private func focusCard(title: String, icon: String, color: Color) -> some View {
        let isSelected = selectedFocusAreas.contains(title)
        
        return Button(action: {
            if isSelected {
                selectedFocusAreas.remove(title)
            } else {
                selectedFocusAreas.insert(title)
            }
        }) {
            ZStack(alignment: .topTrailing) {
                VStack(alignment: .leading) {
                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundStyle(color)
                    Spacer()
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(color.opacity(0.8))
                }
                .padding(12)
                .frame(width: 130, height: 80, alignment: .topLeading)
                .background(isSelected ? color.opacity(0.05) : Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isSelected ? color.opacity(0.5) : Color.gray.opacity(0.2), lineWidth: 1)
                )
                
                if isSelected {
                    Image(systemName: "star")
                        .font(.system(size: 10))
                        .foregroundStyle(color)
                        .padding(8)
                }
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}
