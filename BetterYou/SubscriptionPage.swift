import SwiftUI

struct SubscriptionPage: View {
    @StateObject private var viewModel = SubscriptionViewModel()
    @State private var selectedReceipt: Transaction?
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "f8fafc").ignoresSafeArea()
                
                if viewModel.currentSubscription == nil && !viewModel.isLoading {
                    guestView
                } else {
                    ScrollView {
                        VStack(spacing: 24) {
                            headerSection
                            
                            if viewModel.isLoading {
                                ProgressView("Loading...")
                                    .padding(50)
                            } else if let sub = viewModel.currentSubscription {
                                activeSubscriptionContent(sub)
                            }
                            
                            if !viewModel.transactions.isEmpty {
                                historySection
                            }
                        }
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .task { await viewModel.fetchSubscriptionData() }
        }
    }
    
    // MARK: - Sub-Views
    
    private var headerSection: some View {
        VStack(spacing: 8) {
            Text("Subscription Management")
                .font(.system(size: 28, weight: .bold))
            Text("Manage your plan and billing")
                .foregroundStyle(.secondary)
        }
        .padding(.top)
    }
    
    @ViewBuilder
    private func activeSubscriptionContent(_ sub: Subscription) -> some View {
        // FIX: sub.plan_type is an Enum, so we use .rawValue to match the String function
        let details = getPlanDetails(sub.plan_type.rawValue)
        
        VStack(alignment: .leading, spacing: 20) {
            HStack(spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(details.color.gradient)
                        .frame(width: 64, height: 64)
                    Image(systemName: details.icon)
                        .foregroundStyle(.white)
                        .font(.title)
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(details.name)
                        .font(.title2.bold())
                    StatusBadge(status: sub.status)
                }
                Spacer()
            }

            Grid(alignment: .leading, horizontalSpacing: 12, verticalSpacing: 12) {
                GridRow {
                    // 1. Start Date (Guaranteed)
                    InfoTile(
                        label: "Start Date",
                        value: sub.start_date.formatted(date: .long, time: .omitted),
                        icon: "calendar"
                    )
                    
                    // 2. End Date (Optional - handles the case where it might be nil)
                    InfoTile(
                        label: sub.status == .cancelled ? "Access Until" : "Renewal Date",
                        value: sub.end_date?.formatted(date: .long, time: .omitted) ?? "N/A",
                        icon: "calendar"
                    )
                }
                GridRow {
                    InfoTile(
                        label: "Amount Paid",
                        value: "$\(String(format: "%.2f", sub.payment_amount))",
                        icon: "creditcard"
                    )
                    InfoTile(label: "Days Unlocked", value: "\(sub.days_unlocked) of 31", icon: "shield.fill")
                }
            }

            VStack(alignment: .leading, spacing: 10) {
                Text("Plan Features").font(.headline).padding(.top, 5)
                ForEach(details.features, id: \.self) { feature in
                    HStack(spacing: 10) {
                        Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                        Text(feature).font(.subheadline).foregroundStyle(.secondary)
                    }
                }
            }

            if sub.stripe_subscription_id != nil {
                syncButton
            }
        }
        .padding(24)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.05), radius: 15, y: 5)
        .padding(.horizontal)
    }

    private var syncButton: some View {
        Button(action: { Task { await viewModel.syncWithStripe() } }) {
            HStack {
                Image(systemName: "arrow.clockwise")
                    .rotationEffect(.degrees(viewModel.isLoading ? 360 : 0))
                Text(viewModel.isLoading ? "Syncing..." : "Sync with Stripe")
            }
            .font(.subheadline.bold())
            .foregroundStyle(.indigo)
            .frame(maxWidth: .infinity)
            .padding()
            .background(RoundedRectangle(cornerRadius: 12).stroke(Color.indigo.opacity(0.2)))
        }
        .disabled(viewModel.isLoading)
    }

    private var guestView: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle().fill(LinearGradient(colors: [.indigo, .purple], startPoint: .top, endPoint: .bottom))
                    .frame(width: 80, height: 80)
                Image(systemName: "crown.fill").foregroundStyle(.white).font(.title)
            }
            Text("Create an Account")
                .font(.title2.bold())
            Text("Create an account to view and manage your subscription.")
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 40)
            
            Button("Create Account") { /* Auth logic */ }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
        }
        .padding(30)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.05), radius: 15)
        .padding()
    }
    
    private var historySection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Purchase History").font(.headline).padding(.horizontal)
            ForEach(viewModel.transactions) { tx in
                HStack {
                    VStack(alignment: .leading) {
                        Text(tx.title).font(.subheadline.bold())
                        Text(tx.date.formatted(date: .abbreviated, time: .omitted)).font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("$\(String(format: "%.2f", tx.amount))").font(.subheadline.bold())
                }
                .padding()
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(.horizontal)
    }

    private func getPlanDetails(_ type: String) -> (name: String, color: Color, features: [String], icon: String) {
        switch type {
        case "free_trial": return ("Free Trial", .green, ["3 days access", "Full feature set", "Auto-converts after trial"], "sparkles")
        case "monthly": return ("Monthly Plan", .blue, ["Full access to all 31 days", "Progress tracking", "Daily reminders", "Cancel anytime"], "calendar")
        case "yearly": return ("Yearly Plan", .purple, ["Everything in Monthly", "Priority support", "Advanced analytics", "Exclusive content"], "chart.line.uptrend.xyaxis")
        case "lifetime": return ("Lifetime Access", .orange, ["Lifetime access", "All future updates", "VIP community", "Premium support"], "crown.fill")
        default: return ("Standard Plan", .gray, [], "star")
        }
    }
}

// MARK: - Helpers

struct StatusBadge: View {
    let status: SubscriptionStatus
    var body: some View {
        Text(status.rawValue.capitalized)
            .font(.caption2.bold())
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(status == .active ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
            .foregroundStyle(status == .active ? .green : .red)
            .clipShape(Capsule())
    }
}

struct InfoTile: View {
    let label: String; let value: String; let icon: String
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon).foregroundStyle(.indigo).font(.subheadline)
            VStack(alignment: .leading) {
                Text(label).font(.caption2).foregroundStyle(.secondary)
                Text(value).font(.system(size: 13, weight: .semibold))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
