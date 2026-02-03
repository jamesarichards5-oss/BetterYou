import SwiftUI

struct UpgradeModal: View {
    // This allows ChallengeView to pass a "dismiss" action to this modal
    let onClose: () -> Void
    
    var body: some View {
        VStack(spacing: 25) {
            Spacer()
            
            Text("👑")
                .font(.system(size: 80))
            
            VStack(spacing: 10) {
                Text("Unlock the Full 31 Days")
                    .font(.title.bold())
                
                Text("Days 4–31, advanced resources, and streak tracking are available with a premium plan.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
            }
            
            Button(action: {
                onClose()
                // You can add logic here to switch the Tab to Account if you want
            }) {
                Text("View Plans")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.indigo)
                    .clipShape(RoundedRectangle(cornerRadius: 15))
            }
            
            Button("Maybe Later") {
                onClose()
            }
            .foregroundStyle(.secondary)
            
            Spacer()
        }
        .padding(30)
    }
}
