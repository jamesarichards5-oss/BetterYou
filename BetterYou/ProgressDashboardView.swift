import SwiftUI

struct ProgressDashboardView: View {
    // MARK: - Dependencies
    let days: [DayChallenge]
    @ObservedObject var progressStore: ProgressStore
    
    // MARK: - Computed Stats
    
    // 1. Total Days Completed
    private var daysCompleted: Int {
        days.filter { day in
            if let dayProgress = progressStore.progress(for: day.dayNumber) {
                return !dayProgress.tasks.isEmpty && dayProgress.tasks.allSatisfy { $0.completed }
            }
            return false
        }.count
    }
    
    // 2. Total Tasks Checked Off
        private var totalTasksCompleted: Int {
            // Since allProgress is an Array, we reduce it directly
            progressStore.allProgress.reduce(0) { count, dayProgress in
                count + dayProgress.tasks.filter { $0.completed }.count
            }
        }
        
        // 3. Current Streak
        private var currentStreak: Int {
            var streak = 0
            for i in 1...days.count {
                if let prog = progressStore.progress(for: i),
                   !prog.tasks.isEmpty,
                   prog.tasks.allSatisfy({ $0.completed }) {
                    streak += 1
                } else {
                    break
                }
            }
            return streak
        }
    
    // 2. Current Day (First incomplete day)
    private var currentDayNumber: Int {
        for i in 1...31 {
            // If day is not complete, that's our "Current" day
            if !isDayComplete(dayNumber: i) {
                return i
            }
        }
        return 31 // If all done, show last day
    }
    
    // 3. Stats for new cards
    private var completionRate: Int {
        Int((Double(daysCompleted) / 31.0) * 100)
    }
    
    // 4. Progress Percentage
        private var totalProgressPercent: Double {
            let total = Double(days.count > 0 ? days.count : 31)
            return Double(daysCompleted) / total
        }
    
    private var daysRemaining: Int {
        max(0, 31 - daysCompleted)
    }
    
    // Helper to check specific day completion
    private func isDayComplete(dayNumber: Int) -> Bool {
        if let prog = progressStore.progress(for: dayNumber) {
            return !prog.tasks.isEmpty && prog.tasks.allSatisfy { $0.completed }
        }
        return false
    }

    // MARK: - View Body
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) { // Reduced spacing slightly to fit more content
                    
                    // 1. HERO CARD
                    heroProgressCard
                    
                    // 2. CATEGORY GRID
                    categoryGridSection
                    
                    // 3. JOURNEY MAP (New)
                    journeySection
                    
                    // 4. MONTHLY STATS (New)
                    monthlyStatsSection
                    
                    // 5. ACHIEVEMENTS (New)
                    achievementsSection
                    
                }
                .padding(20)
                .padding(.bottom, 40) // Extra padding at bottom for scrolling
            }
            .background(Color(hex: "F8FAFC"))
            .navigationTitle("Your Progress")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
    
    // MARK: - EXISTING COMPONENTS (Hero & Grid)
    
    var heroProgressCard: some View {
            ZStack {
                LinearGradient(
                    colors: [Color(hex: "6366f1"), Color(hex: "d946ef")],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                
                VStack(spacing: 25) {
                    VStack(spacing: 4) {
                        Text("\(daysCompleted) / 31")
                            .font(.system(size: 42, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        
                        Text("Days Completed")
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    
                    HStack(spacing: 12) {
                        glassStatBox(icon: "flame.fill", color: .orange, value: "\(currentStreak)", label: "Day Streak")
                        glassStatBox(icon: "trophy.fill", color: .yellow, value: "\(daysCompleted / 7)", label: "Milestones")
                        glassStatBox(icon: "bolt.fill", color: .cyan, value: "\(totalTasksCompleted)", label: "Tasks Done")
                    }
                    
                    VStack(spacing: 8) {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.white.opacity(0.2))
                                Capsule()
                                    .fill(Color.white)
                                    .frame(width: geo.size.width * totalProgressPercent)
                            }
                        }
                        .frame(height: 12)
                        
                        HStack {
                            Text("0%").foregroundStyle(.white.opacity(0.6))
                            Spacer()
                            Text("\(Int(totalProgressPercent * 100))%").foregroundStyle(.white)
                            Spacer()
                            Text("100%").foregroundStyle(.white.opacity(0.6))
                        }
                        .font(.caption.bold())
                    }
                }
                .padding(24)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: Color(hex: "6366f1").opacity(0.3), radius: 15, x: 0, y: 10)
        }
    
    func glassStatBox(icon: String, color: Color, value: String, label: String) -> some View {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(color)
                
                Text(value)
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(.ultraThinMaterial.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(.white.opacity(0.1), lineWidth: 1))
        }
    
    var categoryGridSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 12) {
                Image(systemName: "trophy.circle.fill")
                    .font(.largeTitle)
                    .foregroundStyle(Color(hex: "8b5cf6"))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Category Progress")
                        .font(.title3.bold())
                    Text("Your performance by focus area")
                        .font(.subheadline).foregroundStyle(.secondary)
                }
            }
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                ForEach(ChallengeCategory.allCases, id: \.self) { category in
                    CategoryProgressCard(category: category, days: days, progressStore: progressStore)
                }
            }
        }
    }

    // MARK: - NEW SECTIONS
    
    // 3. YOUR 31-DAY JOURNEY
    var journeySection: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack(spacing: 12) {
                Image(systemName: "chart.xyaxis.line")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Color(hex: "6366F1")) // Purple
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Your 31-Day Journey")
                        .font(.headline)
                    Text("Visual map of your transformation path")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .padding(20)
            
            // Scrollable Day Circles
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(1...31, id: \.self) { dayNum in
                        VStack(spacing: 6) {
                            ZStack {
                                Circle()
                                    .strokeBorder(borderColor(for: dayNum), lineWidth: 1)
                                    .background(Circle().fill(fillColor(for: dayNum)))
                                    .frame(width: 36, height: 36)
                                
                                Text("\(dayNum)")
                                    .font(.caption.bold())
                                    .foregroundStyle(textColor(for: dayNum))
                            }
                            
                            // "Current" Label
                            if dayNum == currentDayNumber {
                                Text("Current")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundStyle(Color(hex: "3B82F6")) // Blue
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color(hex: "3B82F6").opacity(0.1))
                                    .clipShape(Capsule())
                            } else {
                                Text(" ") // Spacer to keep alignment
                                    .font(.system(size: 9))
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 20)
            }
            
            Divider()
            
            // Legend
            HStack(spacing: 20) {
                Spacer()
                legendItem(color: Color(hex: "10B981"), text: "Completed") // Green
                legendItem(color: Color(hex: "3B82F6"), text: "Current")   // Blue
                legendItem(color: Color(hex: "E2E8F0"), text: "Upcoming")  // Gray
                Spacer()
            }
            .padding(.vertical, 16)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05), radius: 10, x: 0, y: 5)
    }
    
    // 4. MONTHLY STATS
    var monthlyStatsSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Header
            HStack(spacing: 12) {
                Image(systemName: "target")
                    .font(.title2)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Color(hex: "3B82F6")) // Blue
                    .clipShape(Circle()) // Circle shape as per screenshot
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Monthly Stats")
                        .font(.headline)
                    Text("Your commitment level")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            // Stats Grid
            HStack(spacing: 0) {
                statColumn(value: "\(completionRate)%", label: "Completion Rate")
                statColumn(value: "\(daysCompleted)", label: "Days Active") // Using completed days as active days
                statColumn(value: "\(daysRemaining)", label: "Days Remaining")
                statColumn(value: "\(daysCompleted)", label: "Challenges Done")
            }
            .padding(.top, 10)
        }
        .padding(20)
        .background(Color(hex: "EFF6FF")) // Very Light Blue Background
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(hex: "3B82F6").opacity(0.15), lineWidth: 1)
        )
    }
    
    // 5. ACHIEVEMENTS (Placeholder for now)
    var achievementsSection: some View {
        HStack(spacing: 12) {
            Image(systemName: "trophy.fill")
                .font(.title2)
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(Color(hex: "EAB308")) // Gold/Yellow
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Achievements Unlocked")
                    .font(.headline)
                Text("Celebrate your milestones")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
        }
        .padding(20)
        .background(Color(hex: "FEFCE8")) // Very Light Yellow Background
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color(hex: "EAB308").opacity(0.15), lineWidth: 1)
        )
    }

    // MARK: - HELPERS
    
    func legendItem(color: Color, text: String) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(text).font(.caption).foregroundStyle(.secondary)
        }
    }
    
    func statColumn(value: String, label: String) -> some View {
        VStack(spacing: 6) {
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(.primary)
            
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
    
    // Logic for Day Circle Colors
    func fillColor(for day: Int) -> Color {
        if day == currentDayNumber {
            return Color(hex: "3B82F6") // Blue for Current
        } else if isDayComplete(dayNumber: day) {
            return Color(hex: "10B981") // Green for Complete
        } else {
            return Color.white // White for upcoming
        }
    }
    
    func borderColor(for day: Int) -> Color {
        if day == currentDayNumber || isDayComplete(dayNumber: day) {
            return .clear
        } else {
            return Color.gray.opacity(0.2) // Gray outline for upcoming
        }
    }
    
    func textColor(for day: Int) -> Color {
        if day == currentDayNumber || isDayComplete(dayNumber: day) {
            return .white
        } else {
            return .secondary
        }
    }
}

struct CategoryProgressCard: View {
    let category: ChallengeCategory
    let days: [DayChallenge]
    @ObservedObject var progressStore: ProgressStore
    
    private var categoryStats: (completed: Int, total: Int) {
        let categoryDays = days.filter { $0.category == category }
        let total = categoryDays.count
        let completed = categoryDays.filter { day in
            if let prog = progressStore.progress(for: day.dayNumber) {
                // Returns true if all tasks for this day are done
                return !prog.tasks.isEmpty && prog.tasks.allSatisfy { $0.completed }
            }
            return false
        }.count
        return (completed, total)
    }
    
    private var progressValue: Double {
        categoryStats.total > 0 ? Double(categoryStats.completed) / Double(categoryStats.total) : 0
    }
    
    var body: some View {
        let style = AppTheme.style(for: category.rawValue)
        let themeColor = style.colors[0]
        
        VStack(spacing: 16) {
            // Icon matching your screenshot proportions
            Image(systemName: style.icon)
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(width: 50, height: 50)
                .background(themeColor)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            
            VStack(spacing: 4) {
                Text(category.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                // Progress Bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(themeColor.opacity(0.1))
                            .frame(height: 6)
                        
                        Capsule()
                            .fill(themeColor)
                            .frame(width: geo.size.width * progressValue, height: 6)
                    }
                }
                .frame(height: 6)
                .padding(.vertical, 8)
                
                Text("\(categoryStats.completed) of \(categoryStats.total) completed")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity)
        .background(themeColor.opacity(0.05))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .preferredColorScheme(.light)
    }
}
