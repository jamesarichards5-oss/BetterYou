import SwiftUI

struct SwipeableCalendarView: View {
    let days: [DayChallenge]
    let daysUnlocked: Int
    @ObservedObject var progressStore: ProgressStore
    let onDayTap: (DayChallenge) -> Void
    let onLockedTap: () -> Void

    @State private var currentIndex: Int = 0

    var body: some View {
        VStack(spacing: 20) {
            // 1. THE SWIPER
            TabView(selection: $currentIndex) {
                ForEach(0..<days.count, id: \.self) { index in
                    dayCard(for: days[index])
                        .tag(index) // Important for tracking which card is active
                }
            }
            .frame(height: 420) // Adjust height to fit your card content
            .tabViewStyle(.page(indexDisplayMode: .never)) // Enables the horizontal slide
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: currentIndex)

            // 2. CUSTOM PAGE INDICATOR (Pills/Dots)
            HStack(spacing: 8) {
                ForEach(0..<min(days.count, 7), id: \.self) { i in
                    Capsule()
                        .fill(i == (currentIndex % 7) ? Color.uiIndigo : Color.gray.opacity(0.2))
                        .frame(width: i == (currentIndex % 7) ? 20 : 7, height: 7)
                        .animation(.spring(), value: currentIndex)
                }
            }
        }
    }

    // 3. THE CARD DESIGN (Logic from our previous steps)
    @ViewBuilder
    private func dayCard(for day: DayChallenge) -> some View {
        let locked = day.dayNumber > daysUnlocked
        let style = AppTheme.style(for: day.category.rawValue)
        let brandColor = style.colors[0]
        
        let progressObj = progressStore.progress(for: day.dayNumber)
        let completedCount = progressObj?.tasks.filter { $0.completed }.count ?? 0
        let totalTasks = progressObj?.tasks.count ?? 0
        let progressValue = totalTasks > 0 ? Double(completedCount) / Double(totalTasks) : 0.0

        VStack(alignment: .leading, spacing: 20) {
            // Header with Square and Breadcrumb
            HStack(alignment: .top, spacing: 12) {
                Text("\(day.dayNumber)")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 55, height: 55)
                    .background(brandColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("Day \(day.dayNumber) of 31")
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(.secondary)
                        .textCase(.uppercase)
                    
                    Text(day.category.title)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(brandColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(brandColor.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(brandColor.opacity(0.4), lineWidth: 1))
                }
                .padding(.vertical, 4)
                Spacer()
            }

            // Title & Description
            VStack(alignment: .leading, spacing: 8) {
                Text(day.title)
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                Text(day.description)
                    .font(.system(size: 15))
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            }
            
            // Internal Progress
            VStack(spacing: 8) {
                HStack {
                    Text("Daily Progress").font(.caption.bold()).foregroundStyle(.secondary)
                    Spacer()
                    Text("\(Int(progressValue * 100))%").font(.caption.bold()).foregroundStyle(brandColor)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(brandColor.opacity(0.1))
                        Capsule().fill(brandColor).frame(width: geo.size.width * progressValue)
                    }
                }
                .frame(height: 8)
            }

            // Button
            Button {
                if locked { onLockedTap() } else { onDayTap(day) }
            } label: {
                HStack {
                    Text(locked ? "Unlock Full Challenge" : "Review Tasks").fontWeight(.bold)
                    if locked { Image(systemName: "lock.fill") }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(brandColor)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(24)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 32))
        .overlay(RoundedRectangle(cornerRadius: 32).stroke(brandColor.opacity(0.25), lineWidth: 2))
        .padding(.horizontal) // This creates the "peek" effect of the next card
        .shadow(color: .black.opacity(0.05), radius: 15, x: 0, y: 10)
    }
}
