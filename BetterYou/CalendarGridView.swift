import SwiftUI

struct CalendarGridView: View {
    let days: [DayChallenge]
    let daysUnlocked: Int
    @ObservedObject var progressStore: ProgressStore
    let onDayTap: (DayChallenge) -> Void
    let onLockedTap: () -> Void

    private let columns = [GridItem(.adaptive(minimum: 70), spacing: 12)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 12) {
            ForEach(days) { day in
                let locked = day.dayNumber > daysUnlocked
                let completed = progressStore.progress(for: day.dayNumber)?.isDayCompleted ?? false

                Button {
                    if locked { onLockedTap() } else { onDayTap(day) }
                } label: {
                    VStack(spacing: 8) {
                        Text("\(day.dayNumber)")
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                        
                        Circle()
                            .fill(completed ? Color.emerald : (locked ? Color.clear : Color.indigo.opacity(0.1)))
                            .frame(width: 8, height: 8)
                            .overlay(locked ? Image(systemName: "lock.fill").font(.system(size: 8)).foregroundStyle(.secondary) : nil)
                    }
                    .frame(height: 70)
                    .frame(maxWidth: .infinity)
                    .background(completed ? Color.emerald.opacity(0.1) : Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(completed ? Color.emerald.opacity(0.3) : Color.indigo.opacity(0.05), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal)
    }
}
