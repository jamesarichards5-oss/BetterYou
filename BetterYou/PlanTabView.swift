import SwiftUI

struct PlanTabView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Header Section from Screenshot 1
                    headerSection
                    
                    // Pricing Cards
                    HStack(spacing: 15) {
                        // Monthly Card
                        PlanCard(
                            title: "Monthly",
                            originalPrice: "$9.99",
                            discountedPrice: "$4.99",
                            frequency: "month",
                            badge: .discount, // Use the Enum we created earlier
                            borderColor: Color(hex: "d1a6ff")
                        )
                        
                        // Yearly Card
                        PlanCard(
                            title: "Yearly",
                            originalPrice: nil,
                            discountedPrice: "$25.99",
                            frequency: "year",
                            badge: .bestValue, // Use the Enum we created earlier
                            borderColor: .clear,
                            buttonGradient: LinearGradient(colors: [Color(hex: "d946ef"), Color(hex: "c026d3")], startPoint: .leading, endPoint: .trailing)
                        )
                    }
                    .padding(.horizontal)
                    
                    // Footer Text
                    HStack {
                        Image(systemName: "lock.shield.fill")
                        Text("Secure • Cancel anytime • Instant access")
                    }
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 10)
                    
                    // Subscription Management Section (Screenshot 2)
                    subscriptionManagementSection
                }
                .padding(.vertical)
            }
            .background(Color(hex: "F8FAFC"))
            .navigationTitle("Plan")
        }
    }
    
    private var headerSection: some View {
        HStack(spacing: 15) {
            LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(width: 56, height: 56)
                .mask(Image(systemName: "crown.fill").font(.system(size: 28)))
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .shadow(color: .black.opacity(0.05), radius: 5)
            
            VStack(alignment: .leading) {
                Text("Unlock Full Access")
                    .font(.title2.bold())
                Text("No account needed")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            
            Text("🔥 50% OFF")
                .font(.caption.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color.pink)
                .clipShape(Capsule())
        }
        .padding(.horizontal)
    }
    
    private var subscriptionManagementSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Purchase History")
                .font(.headline)
                .padding(.horizontal)
            
            HStack {
                VStack(alignment: .leading) {
                    Text("The Productivity System")
                        .font(.system(size: 16, weight: .semibold))
                    Text("November 13, 2025")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Text("$10.00")
                    .font(.system(size: 16, weight: .bold))
                
                Button("Receipt") { }
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white)
                    .clipShape(RoundedRectangle(cornerRadius: 5))
                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(Color.gray.opacity(0.3)))
            }
            .padding()
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal)
        }
    }
}
