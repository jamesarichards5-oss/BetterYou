import SwiftUI

struct DailyQuoteCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "quote.opening")
                    .foregroundStyle(.indigo)
                Text("Daily Reflection")
                    .font(.caption.bold())
                    .foregroundStyle(.secondary)
            }
            
            Text("The secret of getting ahead is getting started.")
                .font(.system(.body, design: .serif))
                .italic()
                .fontWeight(.medium)
            
            Text("- Mark Twain")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .tailwindCard()
    }
}
