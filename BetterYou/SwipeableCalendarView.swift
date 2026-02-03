import SwiftUI

struct SwipeableCalendarView: View {
    let days: [DayChallenge]
    let daysUnlocked: Int
    @ObservedObject var progressStore: ProgressStore
    let onDayTap: (DayChallenge) -> Void
    let onLockedTap: () -> Void

    @State private var index: Int = 0

    private var currentDay: DayChallenge? {
        guard !days.isEmpty else { return nil }
        return days[max(0, min(index, days.count - 1))]
    }

    var body: some View {
        VStack(spacing: 20) {
            if let day = currentDay {
                let locked = day.dayNumber > daysUnlocked
                let completed = progressStore.progress(for: day.dayNumber)?.isDayCompleted == true

                VStack(alignment: .leading, spacing: 16) {
                    HStack {
                        Text("Day \(day.dayNumber)")
                            .font(.headline)
                            .foregroundStyle(Color.indigo) // Explicit Color
                        Spacer()
                        if completed {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(Color.emerald)
                        } else if locked {
                            Image(systemName: "lock.fill")
                                .foregroundStyle(Color.secondary)
                        }
                    }

                    Text(day.title)
                        .font(.title2.bold())
                    
                    Text(day.description)
                        .font(.subheadline)
                        .foregroundStyle(Color.secondary)
                        .lineLimit(2)

                    Button {
                        if locked { onLockedTap() } else { onDayTap(day) }
                    } label: {
                        Text(completed ? "Review Day" : (locked ? "Unlock Full Access" : "Start Today"))
                            .font(.callout.bold())
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(locked ? Color.gray.opacity(0.1) : Color.indigo)
                            .foregroundStyle(locked ? Color.secondary : Color.white) // Fixed: Explicit Color.white
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                }
                .padding(24)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .shadow(color: Color.black.opacity(0.06), radius: 12, y: 6)
                .padding(.horizontal)
                .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)))
            }

            // Custom Page Indicator
            HStack(spacing: 6) {
                // Showing a window of 7 dots to keep it clean
                ForEach(0..<min(days.count, 7), id: \.self) { i in
                    Circle()
                        .fill(i == (index % 7) ? Color.indigo : Color.gray.opacity(0.3))
                        .frame(width: 6, height: 6)
                }
            }
        }
        .gesture(
            DragGesture().onEnded { value in
                if value.translation.width < -50 {
                    withAnimation(.spring()) {
                        index = min(index + 1, days.count - 1)
                    }
                }
                if value.translation.width > 50 {
                    withAnimation(.spring()) {
                        index = max(index - 1, 0)
                    }
                }
            }
        )
    }
}
