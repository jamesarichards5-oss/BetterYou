import SwiftUI

struct DayDetailSheet: View {
    let day: DayChallenge
    let initialTasks: [ChallengeTask]
    let userLevel: ExperienceLevel
    let onClose: () -> Void
    let onSave: ([ChallengeTask]) -> Void
    
    @State private var tasks: [ChallengeTask] = []
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "f8fafc").ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        // Header Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text(day.category.title.uppercased())
                                .font(.caption.bold())
                                .foregroundStyle(.indigo)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.indigo.opacity(0.1))
                                .clipShape(Capsule())
                            
                            Text(day.title)
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                            
                            Text(day.description)
                                .font(.body)
                                .foregroundStyle(.secondary)
                                .lineSpacing(4)
                        }
                        .padding(.horizontal)
                        
                        // Tasks Section
                        VStack(alignment: .leading, spacing: 16) {
                            Text("TODAY'S OBJECTIVES")
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)
                                .padding(.horizontal)
                            
                            ForEach(tasks.indices, id: \.self) { i in
                                Button {
                                    withAnimation(.spring(response: 0.3)) {
                                        tasks[i].completed.toggle()
                                    }
                                    onSave(tasks)
                                } label: {
                                    HStack(spacing: 16) {
                                        Image(systemName: tasks[i].completed ? "checkmark.circle.fill" : "circle")
                                            .font(.system(size: 24))
                                            .foregroundStyle(tasks[i].completed ? Color.emerald : .secondary.opacity(0.5))
                                        
                                        Text(tasks[i].text)
                                            .font(.body)
                                            .strikethrough(tasks[i].completed)
                                            .foregroundStyle(tasks[i].completed ? .secondary : .primary)
                                            .multilineTextAlignment(.leading)
                                        
                                        Spacer()
                                    }
                                    .padding(20)
                                    .background(Color.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 20))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 20)
                                            .stroke(tasks[i].completed ? Color.emerald.opacity(0.2) : Color.clear, lineWidth: 1)
                                    )
                                    .shadow(color: .black.opacity(0.03), radius: 8, y: 4)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { onClose() }.fontWeight(.medium)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Reset") {
                        tasks = tasks.map { ChallengeTask(text: $0.text, completed: false) }
                        onSave(tasks)
                    }
                    .foregroundStyle(.red)
                }
            }
            .onAppear {
                if tasks.isEmpty { self.tasks = initialTasks }
            }
        }
    }
}
