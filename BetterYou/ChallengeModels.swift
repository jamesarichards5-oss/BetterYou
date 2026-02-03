import Foundation
import SwiftUI

enum ChallengeCategory: String, Codable, CaseIterable, Identifiable {
    case wellness, productivity, relationships, mindfulness, growth
    var id: String { rawValue }
    var title: String { rawValue.capitalized }
}

struct ChallengeTask: Codable, Hashable, Identifiable {
    var id: UUID = UUID()
    var text: String
    var completed: Bool = false
}

struct DayChallenge: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var dayNumber: Int
    var title: String
    var description: String
    var category: ChallengeCategory
    var beginner: [String]
    var intermediate: [String]
    var advanced: [String]

    func tasks(for level: ExperienceLevel) -> [ChallengeTask] {
        let strings: [String]
        switch level {
        case .beginner: strings = beginner
        case .intermediate: strings = intermediate
        case .advanced: strings = advanced
        }
        return strings.map { ChallengeTask(text: $0, completed: false) }
    }
}

enum ExperienceLevel: String, Codable, CaseIterable {
    case beginner, intermediate, advanced
}

struct User: Codable, Equatable {
    var email: String? = nil
    var fullName: String? = nil
    var experienceLevel: ExperienceLevel = .beginner
    var preferredCategories: [ChallengeCategory] = []
    
    // ADD THESE THREE LINES:
    var level: Int = 1
    var xpPoints: Int = 0
    var coins: Int = 0
}

struct UserDayProgress: Codable, Hashable, Identifiable {
    var id: UUID = UUID()
    var dayNumber: Int
    var tasks: [ChallengeTask]
    
    var isDayCompleted: Bool {
        !tasks.isEmpty && tasks.allSatisfy { $0.completed }
    }

    init(dayNumber: Int, tasks: [ChallengeTask]) {
        self.dayNumber = dayNumber
        self.tasks = tasks
    }
}

// MARK: - UI Extensions for React-Style Design

extension View {
    func border(width: CGFloat, edges: [Edge], color: Color) -> some View {
        overlay(EdgeBorder(width: width, edges: edges).foregroundStyle(color))
    }
}

struct EdgeBorder: Shape {
    var width: CGFloat
    var edges: [Edge]
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for edge in edges {
            switch edge {
            case .top: path.addRect(CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: width))
            case .bottom: path.addRect(CGRect(x: rect.minX, y: rect.maxY - width, width: rect.width, height: width))
            case .leading: path.addRect(CGRect(x: rect.minX, y: rect.minY, width: width, height: rect.height))
            case .trailing: path.addRect(CGRect(x: rect.maxX - width, y: rect.minY, width: width, height: rect.height))
            }
        }
        return path
    }
}

// --- NEW: Support for Resources & Subscriptions ---

enum SubscriptionPlanType: String, Codable, CaseIterable {
    case free_trial = "free_trial"
    case monthly = "monthly"
    case yearly = "yearly"
    case lifetime = "lifetime"
    
    var displayName: String {
        self.rawValue.replacingOccurrences(of: "_", with: " ").capitalized
    }
}

enum SubscriptionStatus: String, Codable {
    case active, cancelled, expired
}

struct Subscription: Codable, Identifiable {
    let id: String
    let plan_type: SubscriptionPlanType
    let status: SubscriptionStatus
    let start_date: Date
    let end_date: Date?
    let payment_amount: Double
    let days_unlocked: Int
    let auto_renew: Bool
    let stripe_subscription_id: String?
}

struct ResourceGuide: Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let category: ChallengeCategory
    let tier: String // "free" or "paid"
    let icon: String
    let color: Color
    let price: Double
    let highlights: [String]
    let content: String
}

struct Transaction: Identifiable {
    let id: String
    let title: String
    let date: Date
    let amount: Double
    let status: String
    let isResource: Bool
}
