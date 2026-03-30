import SwiftUI

// MARK: - Paywall View
struct UnlockFullAccessPopup: View {
    // Binding to control the sheet's visibility
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 0) {
                // MARK: - Header Section
                headerSection
                
                Spacer(minLength: 16)
                
                // MARK: - Plans Section
                HStack(spacing: 12) {
                    // Monthly Plan Card
                    PlanCard(
                        title: "Monthly",
                        originalPrice: "$9.99",
                        discountedPrice: "$4.99",
                        
                        frequency: "month",
                        badge: .discount,
                        borderColor: Color(hex: "d1a6ff") // Light Purple
                    )
                    
                    // Yearly Plan Card
                    PlanCard(
                        title: "Yearly",
                        originalPrice: nil,
                        discountedPrice: "$25.99",
                        frequency: "year",
                        badge: .bestValue,
                        borderColor: .clear, // No distinct border on example
                        buttonGradient: LinearGradient(colors: [Color(hex: "d946ef"), Color(hex: "c026d3")], startPoint: .leading, endPoint: .trailing) // Pink-ish Gradient
                    )
                }
                .padding(.horizontal, 16)
                
                Spacer()
                
                // MARK: - Privacy/Footer Section
                Divider()
                    .background(Color.secondary.opacity(0.1))
                
                HStack {
                    Image(systemName: "lock.shield")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    
                    Text("Secure • Cancel anytime • Instant access")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity)
                .background(Color.white)
                
            }
            .padding(.top, 24)
            
            // MARK: - Close Button (Top Trailing ZStack)
            Button(action: { isPresented = false }) {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.primary)
                    .frame(width: 32, height: 32)
                    .background(Circle().fill(.white))
                    .overlay(Circle().stroke(Color.secondary.opacity(0.15), lineWidth: 1))
            }
            .padding(16)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .frame(height: 380) // Approximate fixed height matching screenshot proportions
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 16) // Padding around the modal
    }
    
    // Header Component
    private var headerSection: some View {
        HStack(spacing: 12) {
            // Icon
            LinearGradient(colors: [Color(hex: "a855f7"), Color(hex: "d946ef")], startPoint: .topLeading, endPoint: .bottomTrailing)
                .frame(width: 50, height: 50)
                .mask(Image(systemName: "crown.fill").font(.system(size: 24)))
                .background(Color(hex: "a855f7").opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 1) {
                Text("Unlock Full Access")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(.primary)
                
                Text("No account needed")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Main Discount Badge
            HStack(spacing: 5) {
                Image(systemName: "flame.fill")
                Text("50% OFF")
            }
            .font(.caption2.bold())
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Color(hex: "ef4444")) // Red
            .clipShape(Capsule())
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Subview: Plan Card
struct PlanCard: View {
    // Enum for badge logic
    enum Badge {
        case discount, bestValue
    }
    
    let title: String
    let originalPrice: String? // Optional original price for discount display
    let discountedPrice: String
    let frequency: String
    let badge: Badge
    let borderColor: Color
    var buttonGradient: LinearGradient = LinearGradient(colors: [.cyan, Color(hex: "3b82f6")], startPoint: .leading, endPoint: .trailing) // Default Cyan/Blue
    
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text(title)
                    .font(.system(size: 20, weight: .bold))
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 2) {
                if let original = originalPrice {
                    Text(original)
                        .font(.caption)
                        // Change .tertiary to .secondary.opacity(0.5)
                        .foregroundStyle(Color.secondary.opacity(0.5))
                        .strikethrough(true, color: Color.secondary.opacity(0.5))
                }
                
                // Discounted Price
                HStack(alignment: .bottom, spacing: 3) {
                    Text(discountedPrice)
                        .font(.system(size: 28, weight: .bold))
                    
                    Text("/\(frequency)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .padding(.bottom, 6)
                }
            }
            
            Button(action: {}) {
                HStack(spacing: 8) {
                    Text("Login to Subscribe")
                    Image(systemName: "arrow.right")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(buttonGradient)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(borderColor, lineWidth: borderColor == .clear ? 0 : 2))
        // MARK: - Plan Badge (Top Trailing ZStack)
        .overlay(alignment: .topTrailing) {
            Group {
                if badge == .discount {
                    // Discount Badge
                    HStack(spacing: 3) {
                        Text("50% OFF")
                    }
                    .font(.caption2.bold())
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(Color(hex: "ef4444")) // Red
                    .clipShape(Capsule())
                    .padding(.top, -10) // Offset upwards
                    .padding(.trailing, 10)
                } else {
                    // Best Value Badge
                    Text("BEST VALUE")
                        .font(.caption2.bold())
                        .foregroundStyle(Color(hex: "10b981")) // Green
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(Color(hex: "10b981").opacity(0.1))
                        .clipShape(Capsule())
                        .padding(.top, -10) // Offset upwards
                        .padding(.trailing, 10)
                }
            }
        }
    }
}
