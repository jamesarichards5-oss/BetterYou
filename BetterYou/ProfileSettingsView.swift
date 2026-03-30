import SwiftUI

struct ProfileSettingsView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 25) {
                    // Profile Card (Screenshot 3)
                    profileHeader
                    
                    // Priority Areas (Screenshot 3)
                    priorityAreasSection
                    
                    // Preferences (Screenshot 4)
                    preferencesSection
                    
                    // Action Buttons
                    VStack(spacing: 12) {
                        Button(action: {}) {
                            Text("Save Changes")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(LinearGradient(colors: [.indigo, .purple, .pink], startPoint: .leading, endPoint: .trailing))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        
                        Button(action: {}) {
                            Text("Logout")
                                .font(.headline)
                                .foregroundStyle(.red)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.red.opacity(0.2)))
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.vertical)
            }
            .background(Color(hex: "F8FAFC"))
            .navigationTitle("Profile & Settings")
        }
    }
    
    // MARK: - Subview: Profile Header
    private var profileHeader: some View {
        VStack(spacing: 20) {
            // Precise Profile Avatar
            LinearGradient(colors: [Color(hex: "a855f7"), Color(hex: "d946ef")], startPoint: .top, endPoint: .bottom)
                .frame(width: 80, height: 80)
                .mask(Image(systemName: "person.fill").font(.system(size: 40)))
                .background(Color.white)
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
            
            VStack(spacing: 2) {
                Text("James Richards")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(.primary)
                
                Text("jamjar432@gmail.com")
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(
            LinearGradient(colors: [Color(hex: "dbeafe").opacity(0.5), Color(hex: "f5f3ff").opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal)
    }
    
    private var priorityAreasSection: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Priority Areas").font(.headline)
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                PriorityTile(title: "Wellness", icon: "leaf.fill", color: .green, isSelected: true)
                PriorityTile(title: "Productivity", icon: "bolt.fill", color: .blue, isSelected: true)
                PriorityTile(title: "Relationships", icon: "heart.fill", color: .purple, isSelected: true)
                PriorityTile(title: "Mindfulness", icon: "brain.head.profile", color: .orange, isSelected: false)
            }
        }
        .padding(.horizontal)
    }
    
    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Preferences").font(.headline)
            
            PreferenceGroup(title: "Experience Level", options: ["Beginner", "Intermediate", "Advanced"], icons: ["trophy", "target", "flame"], selected: "Beginner")
            
            PreferenceGroup(title: "Preferred Time", options: ["Morning", "Afternoon", "Evening"], icons: ["sun.max", "cloud", "moon"], selected: "Morning")
        }
        .padding()
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .padding(.horizontal)
    }
}

// MARK: - Preference Component: Priority Tile
struct PriorityTile: View {
    let title: String
    let icon: String
    let color: Color
    let isSelected: Bool
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.primary)
            
            Spacer()
            
            // Precise Cyan Checkmark
            if isSelected {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(Color(hex: "06b6d4")) // Cyan
            }
        }
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        // Subtle grey border for non-selected
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.blue.opacity(0.5) : Color(hex: "e2e8f0"), lineWidth: isSelected ? 2 : 1)
        )
        // Precise drop shadow from screenshot
        .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 3)
    }
}
// MARK: - Preference Components
// MARK: - Preference Components: Preference Group & Tile
struct PreferenceGroup: View {
    let title: String
    let options: [String]
    let icons: [String]
    let selected: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.primary)
            
            HStack(spacing: 12) {
                ForEach(0..<options.count, id: \.self) { index in
                    PreferenceTile(
                        title: options[index],
                        icon: icons[index],
                        isSelected: options[index] == selected
                    )
                }
            }
        }
    }
}

struct PreferenceTile: View {
    let title: String
    let icon: String
    let isSelected: Bool
    
    var body: some View {
        VStack(spacing: 10) {
            // Precise Icon
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(isSelected ? Color.purple : .secondary)
                .frame(width: 44, height: 44)
                .background(isSelected ? Color.purple.opacity(0.1) : Color(hex: "f1f5f9"))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(isSelected ? .primary : .secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        // All-white cards need precise border control
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isSelected ? Color.purple : Color(hex: "e2e8f0"), lineWidth: isSelected ? 2 : 1)
        )
    }
}
