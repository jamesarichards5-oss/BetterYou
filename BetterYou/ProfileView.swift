import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: "f8fafc").ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Profile Header
                        VStack {
                            Image(systemName: "person.circle.fill")
                                .font(.system(size: 80))
                                .foregroundStyle(.indigo.gradient)
                            Text("User Name").font(.title2.bold())
                            Text("Free Member").font(.subheadline).foregroundStyle(.secondary)
                        }
                        .padding(.top)
                        
                        // Settings Card
                        VStack(spacing: 0) {
                            ProfileRow(icon: "bell.fill", title: "Notifications", color: .blue)
                            Divider().padding(.leading, 50)
                            ProfileRow(icon: "lock.fill", title: "Privacy", color: .gray)
                            Divider().padding(.leading, 50)
                            ProfileRow(icon: "envelope.fill", title: "Support", color: .indigo)
                        }
                        .background(Color.white)
                        .clipShape(RoundedRectangle(cornerRadius: 24))
                        .shadow(color: .black.opacity(0.05), radius: 15, y: 5)
                        
                        Button("Sign Out") {}
                            .foregroundStyle(.red)
                            .font(.headline)
                            .padding()
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ProfileRow: View {
    let icon: String; let title: String; let color: Color
    var body: some View {
        HStack(spacing: 15) {
            Image(systemName: icon).foregroundStyle(color)
                .frame(width: 30)
            Text(title).font(.body)
            Spacer()
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.secondary)
        }
        .padding()
    }
}
