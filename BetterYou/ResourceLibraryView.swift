import SwiftUI

struct ResourceLibraryView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "f8fafc").ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        Text("Knowledge Hub")
                            .font(.system(size: 28, weight: .bold))
                            .padding(.top)
                        
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            ForEach(0..<6) { _ in
                                ResourceCard()
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ResourceCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("📚").font(.largeTitle)
            Text("Mastery Guide").font(.headline)
            Text("Advanced techniques for daily growth.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            
            Button("Learn More") {}
                .font(.caption.bold())
                .foregroundStyle(.indigo)
                .padding(.top, 4)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.05), radius: 10, y: 5)
    }
}
