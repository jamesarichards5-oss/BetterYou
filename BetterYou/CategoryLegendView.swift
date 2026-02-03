import SwiftUI

struct CategoryLegendView: View {

    @Binding var preferred: Set<ChallengeCategory>

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Your Focus Areas")
                .font(.headline)

            Text("Tap categories to prioritize.")
                .font(.caption)
                .foregroundStyle(.secondary)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
                ForEach(ChallengeCategory.allCases) { cat in
                    let selected = preferred.contains(cat)
                    Button {
                        if selected { preferred.remove(cat) }
                        else { preferred.insert(cat) }
                    } label: {
                        Text(cat.title)
                            .font(.caption.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(selected ? Color.blue.opacity(0.85) : Color.blue.opacity(0.10))
                            .foregroundStyle(selected ? .white : .primary)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .background(.thinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }
}
