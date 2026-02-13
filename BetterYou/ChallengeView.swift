import SwiftUI

struct ChallengeView: View {
    @ObservedObject var vm: ChallengeViewModel
    @ObservedObject var progressStore: ProgressStore
    @State private var selectedDay: DayChallenge?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.uiBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // 1. TOP STAT ROW (XP, Level, Coins as separate floating pills)
                        if let user = vm.user {
                            HStack(spacing: 12) {
                                StatPill(icon: "bolt.fill", val: "\(user.xpPoints) XP", color: .yellow)
                                StatPill(icon: "trophy.fill", val: "Lvl \(user.level)", color: .uiIndigo)
                                StatPill(icon: "bitcoinsign.circle.fill", val: "\(user.coins)", color: .orange)
                            }
                            .padding(.horizontal)
                        }

                        // 2. THE HERO CARD (1:1 with your "Start Your Journey" screenshot)
                        HeroJourneyCard(
                            progress: Double(progressStore.completedDaysCount) / 31.0,
                            daysDone: progressStore.completedDaysCount
                        )
                        .padding(.horizontal)

                        // 3. THE DAILY CHALLENGE SWIPER
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Your Daily Progress")
                                .font(.system(size: 20, weight: .bold, design: .rounded))
                                .padding(.horizontal)
                            
                            SwipeableCalendarView(
                                days: vm.days,
                                daysUnlocked: vm.daysUnlocked,
                                progressStore: progressStore,
                                onDayTap: { day in selectedDay = day },
                                onLockedTap: { /* Trigger upgrade */ }
                            )
                            .frame(height: 360) // Matches web card aspect ratio
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationBarHidden(true) // Makes it look like a web app, not a standard iOS app
        }
    }
}

// Replicating the web "Stat Pill" style
struct StatPill: View {
    let icon: String; let val: String; let color: Color
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(color).font(.system(size: 12, weight: .bold))
            Text(val).font(.system(size: 14, weight: .bold, design: .rounded))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.white)
        .clipShape(Capsule())
        .shadow(color: .uiShadow, radius: 4, y: 2)
    }
}

struct HeroJourneyCard: View {
    let progress: Double
    let daysDone: Int
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Start Your Journey")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                    Text("Day \(daysDone + 1) of 31")
                        .font(.subheadline).opacity(0.8)
                }
                Spacer()
                // Circle Progress Ring like the web app
                ZStack {
                    Circle().stroke(Color.white.opacity(0.2), lineWidth: 4)
                    Circle().trim(from: 0, to: progress)
                        .stroke(Color.white, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(progress * 100))%").font(.system(size: 10, weight: .bold))
                }
                .frame(width: 44, height: 44)
            }
            
            // Progress Bar
            VStack(alignment: .leading, spacing: 8) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Capsule().fill(.white.opacity(0.2))
                        Capsule().fill(.white).frame(width: geo.size.width * progress)
                    }
                }
                .frame(height: 6)
            }
        }
        .padding(24)
        .foregroundStyle(.white)
        .background(
            LinearGradient(colors: [.uiIndigo, .uiPurple], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: Color.uiIndigo.opacity(0.3), radius: 15, y: 10)
    }
}
