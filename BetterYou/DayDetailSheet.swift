import SwiftUI

struct DayDetailSheet: View {
    // MARK: - Properties
    let day: DayChallenge
    let initialTasks: [ChallengeTask]
    let userLevel: ExperienceLevel
    let onClose: () -> Void
    let onSave: ([ChallengeTask]) -> Void
    
    @State private var tasks: [ChallengeTask] = []
    @State private var showConfetti = false
    
    // Theme colors based on category
    private var style: AppTheme.CategoryStyle {
        AppTheme.style(for: day.category.rawValue)
    }
    private var brandColor: Color { style.colors[0] }

    private var progress: Double {
        guard !tasks.isEmpty else { return 0 }
        let completed = tasks.filter { $0.completed }.count
        return Double(completed) / Double(tasks.count)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Background color for the whole sheet
                Color(hex: "F8FAFC").ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 1. HEADER SECTION (Mirrors Swipe Card)
                    VStack(alignment: .leading, spacing: 20) {
                        HStack(alignment: .top, spacing: 12) {
                            // Day Square (Left)
                            Text("Day \(day.dayNumber)")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 55, height: 55)
                                .background(brandColor)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            
                            VStack(alignment: .leading, spacing: 6) {
                                // Day X out of 31 Label
                                Text("Day \(day.dayNumber) out of 31")
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(.secondary)
                                    .textCase(.uppercase)
                                
                                // Category Tag with Border
                                Text(day.category.title)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundStyle(brandColor)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 4)
                                    .background(brandColor.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 6))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(brandColor.opacity(0.4), lineWidth: 1)
                                    )
                            }
                            .padding(.vertical, 4)
                            Spacer()
                        }
                        
                        // Title & Description
                        VStack(alignment: .leading, spacing: 8) {
                            Text(day.title)
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundStyle(.primary)
                            
                            Text(day.description)
                                .font(.system(size: 16))
                                .foregroundStyle(.secondary)
                                .lineLimit(nil)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        
                        // Internal Progress Bar
                        VStack(spacing: 8) {
                            HStack {
                                Text("Daily Progress")
                                    .font(.caption.bold())
                                    .foregroundStyle(.secondary)
                                Spacer()
                                Text("\(Int(progress * 100))%")
                                    .font(.caption.bold())
                                    .foregroundStyle(brandColor)
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule().fill(brandColor.opacity(0.1))
                                    Capsule()
                                        .fill(brandColor)
                                        .frame(width: geo.size.width * progress)
                                }
                            }
                            .frame(height: 8)
                        }
                    }
                    .padding(24)
                    .background(Color.white)
                    .shadow(color: .black.opacity(0.03), radius: 10, y: 5)
                    
                    // 2. TASK LIST
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(tasks.indices, id: \.self) { i in
                                TaskRowView(task: $tasks[i], brandColor: brandColor)
                            }
                        }
                        .padding(20)
                    }
                    
                    // 3. ACTION BUTTON
                    Button {
                        if progress == 1.0 {
                            showConfetti = true
                            // Delay to allow your ConfettiOverlay animation to play
                            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                                onSave(tasks)
                                onClose()
                            }
                        } else {
                            onSave(tasks)
                            onClose()
                        }
                    } label: {
                        Text(progress == 1.0 ? "Complete Day! 🚀" : "Save Progress")
                            .fontWeight(.bold)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(brandColor)
                            .foregroundStyle(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .padding(20)
                    }
                }
                
                // CONFETTI OVERLAY (Using your existing struct)
                if showConfetti {
                    ConfettiOverlay(isActive: $showConfetti)
                        .ignoresSafeArea()
                        .zIndex(10)
                }
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { onClose() }
                }
            }
            .onAppear {
                if tasks.isEmpty { tasks = initialTasks }
            }
        }
    }
}

// MARK: - Task Row View
struct TaskRowView: View {
    @Binding var task: ChallengeTask
    let brandColor: Color
    
    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                task.completed.toggle()
            }
        } label: {
            HStack(spacing: 16) {
                // Circular Checkbox with Green Fill
                ZStack {
                    Circle()
                        .stroke(task.completed ? Color.green : Color.gray.opacity(0.3), lineWidth: 2)
                        .frame(width: 26, height: 26)
                    
                    if task.completed {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 26, height: 26)
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(.white)
                    }
                }
                
                Text(task.text)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .foregroundStyle(task.completed ? .secondary : .primary)
                    .strikethrough(task.completed)
                
                Spacer()
            }
            .padding(20)
            // Themed Background & Border
            .background(task.completed ? brandColor.opacity(0.08) : Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(task.completed ? brandColor.opacity(0.2) : Color.clear, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
