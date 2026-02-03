import SwiftUI

struct GamificationHeaderView: View {
    let user: User
    @State private var animateShimmer = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Main Stat Bar
            HStack(spacing: 12) {
                statItem(title: "LVL", val: "\(user.level)", icon: "trophy.fill", color: .white)
                statItem(title: "XP", val: "\(user.xpPoints)", icon: "bolt.fill", color: .yellow)
                statItem(title: "COINS", val: "\(user.coins)", icon: "bitcoinsign.circle.fill", color: .orange)
            }
            .padding()
            .background(
                ZStack {
                    LinearGradient(colors: [Color(hex: "6366f1"), Color(hex: "a855f7")], startPoint: .leading, endPoint: .trailing)
                    Color.white.opacity(0.2)
                        .offset(x: animateShimmer ? 400 : -400)
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .onAppear {
                withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                    animateShimmer = true
                }
            }
        }
    }
    
    private func statItem(title: String, val: String, icon: String, color: Color) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon).foregroundStyle(color).font(.caption)
            VStack(alignment: .leading) {
                Text(val).font(.system(.subheadline, design: .rounded).bold())
            }
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
    }
}
