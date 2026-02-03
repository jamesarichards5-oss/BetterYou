import Foundation
import SwiftUI
import Combine

final class ChallengeViewModel: ObservableObject {

    @Published var days: [DayChallenge] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    // Guest vs logged-in (stubbed / wired elsewhere)
    @Published var user: User? = nil

    private let service: ChallengeServiceProtocol

    init(service: ChallengeServiceProtocol = ChallengeService()) {
        self.service = service
    }

    // Guest = 3, logged in = 31 (match your web logic)
    var daysUnlocked: Int {
        user == nil ? 3 : 31
    }

    var userLevel: ExperienceLevel {
        user?.experienceLevel ?? .beginner
    }

    var userPreferences: [ChallengeCategory] {
        user?.preferredCategories ?? []
    }

    func load() async {
        await MainActor.run {
            self.isLoading = true
            self.errorMessage = nil
        }

        do {
            let result = try await service.fetchDays()
            let sorted = result.sorted { $0.dayNumber < $1.dayNumber }

            await MainActor.run {
                self.days = sorted
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
}
