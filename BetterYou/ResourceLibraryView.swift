import SwiftUI

// MARK: - Resource Library View
struct ResourceLibraryView: View {
    // This uses your existing ChallengeCategory and AppTheme logic
    // Updated mock data to match your existing model structure
    let resources = [
        ResourceGuide(category: .productivity, title: "The Productivity System", description: "Master Your Time. Maximize Your Focus. Achieve More. The Productivity System is your all-in-one framework for turning busy days into balanced, high-performance routines.", features: ["Time Blocking", "Focus Techniques", "Task Prioritization"], pageCount: 32, isUnlocked: true, price: "$10.00"),
        ResourceGuide(category: .relationships, title: "Relationship Building Blueprint", description: "Your guide to creating meaningful, fulfilling connections. Learn emotional awareness, communication frameworks, and practical exercises to build trust and nurture relationships.", features: ["Communication Skills", "Emotional Intelligence", "Conflict Resolution"], pageCount: 28, isUnlocked: false, price: "10.00"),
        ResourceGuide(category: .mindfulness, title: "Meditation Mastery", description: "A step-by-step system to unlock peace, focus, and clarity through consistent mindfulness practice. Perfect for beginners and experienced meditators alike.", features: ["Daily Practices", "Breathing Techniques", "Guided Sessions"], pageCount: 24, isUnlocked: false, price: "10.00"),
        ResourceGuide(category: .growth, title: "Goal Achievement Framework", description: "A clear roadmap to set, plan, and execute your biggest goals with confidence. Combines proven psychology with practical strategy for consistent success.", features: ["SMART Goals", "Action Planning", "Progress Tracking"], pageCount: 36, isUnlocked: false, price: "10.00"),
        ResourceGuide(category: .wellness, title: "Habit Stacking Secrets", description: "Your step-by-step guide to mastering effortless consistency. Anchor new habits to existing routines making growth automatic, sustainable, and rewarding.", features: ["Habit Chains", "Trigger Systems", "Consistency Hacks"], pageCount: 30, isUnlocked: false, price: "10.00")
        ]
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 30) {
                    
                    // 1. HEADER (Matches your screenshot)
                    headerSection
                    
                    // 2. UNLOCK BANNER
                    unlockAllBanner
                    
                    // 3. RESOURCE GRID
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 20), GridItem(.flexible(), spacing: 20)], spacing: 25) {
                        ForEach(resources) { resource in
                            ResourceCard(resource: resource)
                        }
                    }
                    .padding(.horizontal, 20)
                }
                .padding(.bottom, 30)
            }
            .background(Color(hex: "F8FAFC"))
        }
    }
    
    // Header Component
    private var headerSection: some View {
        VStack(spacing: 12) {
            // Icon with purple gradient glow
            Image(systemName: "book.closed.fill")
                .font(.system(size: 28))
                .foregroundStyle(.white)
                .frame(width: 60, height: 60)
                .background(
                    LinearGradient(colors: [Color(hex: "8b5cf6"), Color(hex: "d946ef")], startPoint: .topLeading, endPoint: .bottomTrailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .shadow(color: Color(hex: "8b5cf6").opacity(0.3), radius: 10, y: 5)
            
            Text("Resource Library")
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(Color(hex: "8b5cf6"))
            
            Text("Premium guides and frameworks to accelerate your transformation")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .padding(.top, 20)
    }
    
    // Banner Component
    private var unlockAllBanner: some View {
        HStack(spacing: 15) {
            Image(systemName: "sparkles")
                .font(.title2)
                .foregroundStyle(Color(hex: "8b5cf6"))
            
            VStack(alignment: .leading, spacing: 2) {
                Text("Unlock All Resources")
                    .font(.headline)
                Text("Upgrade to access our complete library or buy individual guides")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Button("View Plans") {}
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(LinearGradient(colors: [Color(hex: "6366f1"), Color(hex: "d946ef")], startPoint: .leading, endPoint: .trailing))
                .clipShape(Capsule())
        }
        .padding(18)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(LinearGradient(colors: [Color(hex: "8b5cf6").opacity(0.3), Color(hex: "d946ef").opacity(0.3)], startPoint: .leading, endPoint: .trailing), lineWidth: 1)
        )
        .padding(.horizontal, 20)
    }
}

// MARK: - Resource Card Component
struct ResourceCard: View {
    let resource: ResourceGuide
    
    var body: some View {
        let style = AppTheme.style(for: resource.category.rawValue)
        let themeColor = style.colors[0]
        
        // Helper to check if it's unlocked based on your 'tier' property
        let isUnlocked = resource.isUnlocked
        
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Image(systemName: style.icon)
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(themeColor)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                
                Spacer()
                
                if isUnlocked {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle")
                        Text("Unlocked")
                    }
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color.green)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.green.opacity(0.1))
                    .clipShape(Capsule())
                }
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text(resource.title)
                    .font(.system(size: 17, weight: .bold))
                    .lineLimit(2)
                
                Text(resource.description)
                    .font(.system(size: 13))
                    .foregroundStyle(.secondary)
                    .lineLimit(5)
            }
            
            // Highlights section (renamed from features)
            VStack(alignment: .leading, spacing: 8) {
                ForEach(resource.features, id: \.self) { highlight in
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(.orange)
                        Text(highlight)
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            
            HStack(spacing: 6) {
                Image(systemName: "doc.text")
                Text("\(resource.pageCount) pages") // Renamed from pageCount
            }
            .font(.caption2)
            .foregroundStyle(.tertiary)
            
            Spacer(minLength: 10)
            
            Button(action: {}) {
                HStack(spacing: 8) {
                    Image(systemName: isUnlocked ? "arrow.down.to.line" : "lock.fill")
                    Text(isUnlocked ? "Download Guide" : "Buy for \(resource.price)")
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(isUnlocked ?
                            LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing) :
                            LinearGradient(colors: [Color(hex: "6366f1"), Color(hex: "a855f7")], startPoint: .leading, endPoint: .trailing))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
        .padding(20)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.04), radius: 15, x: 0, y: 8)
        .preferredColorScheme(.light)
    }
}
