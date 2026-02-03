import Foundation
import Combine

@MainActor
final class ProgressStore: ObservableObject {

    @Published private(set) var progressByDay: [Int: UserDayProgress] = [:]

    init() {
        loadGuestProgressIfNeeded()
    }

    // MARK: - Stats used by ChallengeView
    var completedDaysCount: Int {
        progressByDay.values.filter { $0.isDayCompleted }.count
    }

    var currentStreak: Int {
        var streak = 0
        for day in 1...31 {
            if progressByDay[day]?.isDayCompleted == true {
                streak += 1
            } else {
                break
            }
        }
        return streak
    }

    var allProgress: [UserDayProgress] {
        Array(progressByDay.values)
    }

    func progress(for dayNumber: Int) -> UserDayProgress? {
        progressByDay[dayNumber]
    }

    func setProgress(_ progress: UserDayProgress) {
        // REMOVE the 'if progress != progress' check entirely.
        progressByDay[progress.dayNumber] = progress
        saveGuestProgressIfNeeded(dayNumber: progress.dayNumber)
    }

    func resetDay(_ dayNumber: Int) {
        guard var p = progressByDay[dayNumber] else { return }
        p.tasks = p.tasks.map { ChallengeTask(text: $0.text, completed: false) }
        // REMOVE the line: p.isDayCompleted = false
        progressByDay[dayNumber] = p
        saveGuestProgressIfNeeded(dayNumber: dayNumber)
    }

    // MARK: - Guest persistence (Days 1-3 only)
    func loadGuestProgressIfNeeded() {
        for day in 1...3 {
            let key = "guest_day_\(day)_progress_v1"
            guard let data = UserDefaults.standard.data(forKey: key) else { continue }
            if let decoded = try? JSONDecoder().decode(UserDayProgress.self, from: data) {
                progressByDay[day] = decoded
            }
        }
    }

    private func saveGuestProgressIfNeeded(dayNumber: Int) {
        guard (1...3).contains(dayNumber),
              let progress = progressByDay[dayNumber],
              let data = try? JSONEncoder().encode(progress)
        else { return }

        let key = "guest_day_\(dayNumber)_progress_v1"
        UserDefaults.standard.set(data, forKey: key)
    }
}
