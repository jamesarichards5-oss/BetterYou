import Foundation
import SwiftUI
import Combine // <--- THIS IS THE MISSING IMPORT

@MainActor
final class SubscriptionViewModel: ObservableObject {
    @Published var currentSubscription: Subscription?
    @Published var transactions: [Transaction] = []
    @Published var isLoading = false
    @Published var syncMessage: (type: SyncMessageType, text: String)?
    
    enum SyncMessageType { case success, error }

    func fetchSubscriptionData() async {
        isLoading = true
        // Simulated network delay
        try? await Task.sleep(nanoseconds: 500_000_000)
        
        // Mocking a subscription
        self.currentSubscription = Subscription(
            id: "sub_123",
            plan_type: .monthly,
            status: .active,
            start_date: Date(),
            end_date: Calendar.current.date(byAdding: .month, value: 1, to: Date()),
            payment_amount: 19.99,
            days_unlocked: 31,
            auto_renew: true,
            stripe_subscription_id: "si_999"
        )
        
        self.transactions = [
            Transaction(id: "1", title: "Monthly Plan", date: Date(), amount: 19.99, status: "Paid", isResource: false)
        ]
        isLoading = false
    }

    func syncWithStripe() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 500_000_000)
        syncMessage = (.success, "Subscription updated successfully")
        isLoading = false
    }
    
    func cancelSubscription() async {
        // Implement backend call here
    }
}
