import SwiftUI

struct AppTheme {
    struct CategoryStyle {
        let colors: [Color]
        let bgLight: Color
        let textDark: Color
        let border: Color
        let icon: String
    }
    
    static func style(for category: String) -> CategoryStyle {
        switch category.lowercased() {
        case "wellness":
            return CategoryStyle(colors: [Color(hex: "10b981"), Color(hex: "14b8a6")], bgLight: Color(hex: "f0fdf4"), textDark: Color(hex: "065f46"), border: Color(hex: "bbf7d0"), icon: "dumbbell.fill")
        case "productivity":
            return CategoryStyle(colors: [Color(hex: "3b82f6"), Color(hex: "06b6d4")], bgLight: Color(hex: "eff6ff"), textDark: Color(hex: "1e40af"), border: Color(hex: "bfdbfe"), icon: "bolt.fill")
        case "relationships":
            return CategoryStyle(colors: [Color(hex: "8b5cf6"), Color(hex: "a855f7")], bgLight: Color(hex: "f5f3ff"), textDark: Color(hex: "5b21b6"), border: Color(hex: "ddd6fe"), icon: "heart.fill")
        case "mindfulness":
            return CategoryStyle(colors: [Color(hex: "f59e0b"), Color(hex: "f97316")], bgLight: Color(hex: "fffbeb"), textDark: Color(hex: "92400e"), border: Color(hex: "fde68a"), icon: "brain.head.profile")
        case "growth":
            return CategoryStyle(colors: [Color(hex: "f43f5e"), Color(hex: "ec4899")], bgLight: Color(hex: "fff1f2"), textDark: Color(hex: "9f1239"), border: Color(hex: "fecdd3"), icon: "arrow.up.forward.circle.fill")
        default:
            return style(for: "productivity")
        }
    }
}

extension Color {
    // Only one 'init(hex:)' for the whole project
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }

    // Only one 'emerald' for the whole project
    static let emerald = Color(hex: "10b981")
}

extension View {
    func tailwindCard() -> some View {
        self.background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
    }
}

extension Color {
    static let uiBackground = Color(hex: "F8FAFC") // Slate 50
    static let uiIndigo = Color(hex: "4F46E5")     // Indigo 600
    static let uiPurple = Color(hex: "9333EA")     // Purple 600
    
    // Add this to match the web app's shadow exactly
    static let uiShadow = Color.black.opacity(0.08)
}
