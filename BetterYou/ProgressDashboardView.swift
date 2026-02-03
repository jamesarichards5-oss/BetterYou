import SwiftUI

struct ProgressDashboardView: View {
    @ObservedObject var progressStore: ProgressStore
    @ObservedObject var vm: ChallengeViewModel
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "f8fafc").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Title Section
                        VStack(spacing: 8) {
                            Text("Your Progress")
                                .font(.system(size: 28, weight: .bold))
                            Text("Track your transformation journey")
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top)

                        // Stats Grid (Matching the look of your top card)
                        HStack(spacing: 16) {
                            DashboardStatCard(title: "Current Streak", value: "\(progressStore.currentStreak)", icon: "flame.fill", color: .orange)
                            DashboardStatCard(title: "Days Done", value: "\(progressStore.completedDaysCount)", icon: "checkmark.circle.fill", color: .green)
                        }
                        
                        // Consistency Card (The big card look)
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Consistency")
                                .font(.headline)
                            
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.indigo.opacity(0.05))
                                .frame(height: 180)
                                .overlay(
                                    VStack {
                                        Image(systemName: "chart.line.uptrend.xyaxis")
                                            .font(.largeTitle)
                                            .foregroundStyle(.indigo)
                                        Text("Activity Graph")
                                            .font(.caption.bold())
                                            .foregroundStyle(.indigo)
                                    }
                                )
                        }
                        .padding(20)
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(color: .black.opacity(0.05), radius: 15, y: 5)
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct DashboardStatCard: View {
    let title: String; let value: String; let icon: String; let color: Color
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon).foregroundStyle(color).font(.title2)
            Text(value).font(.system(size: 24, weight: .bold))
            Text(title).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
    }
}
