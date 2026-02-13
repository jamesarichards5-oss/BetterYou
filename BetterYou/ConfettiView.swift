import SwiftUI

struct ConfettiParticle: Identifiable {
    let id = UUID()
    let color: Color
    var x: Double
    var y: Double
    let delay: Double
}

struct ConfettiOverlay: View {
    @Binding var isActive: Bool
    @State private var particles: [ConfettiParticle] = []
    
    let colors: [Color] = [.red, .blue, .green, .yellow, .pink, .purple]
    
    var body: some View {
        ZStack {
            if isActive {
                ForEach(particles) { particle in
                    Circle()
                        .fill(particle.color)
                        .frame(width: 8, height: 8)
                        .position(x: particle.x, y: particle.y)
                }
            }
        }
        .onAppear {
            setupParticles()
            animateParticles()
        }
    }
    
    private func setupParticles() {
        particles = (0..<50).map { _ in
            ConfettiParticle(
                color: colors.randomElement()!,
                x: Double.random(in: 0...400),
                y: -20,
                delay: Double.random(in: 0...0.5)
            )
        }
    }
    
    private func animateParticles() {
        for i in particles.indices {
            // 1. Increase duration from 2.0 to 4.0 or 5.0
            withAnimation(.linear(duration: 5.0).delay(particles[i].delay)) {
                particles[i].y = 1200 // Make sure they fall completely off the screen
                particles[i].x += Double.random(in: -80...80) // Give them more "drift"
            }
        }
        
        // 2. Increase this delay to match or exceed the animation duration
        // If this is too short, the confetti vanishes mid-air!
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.5) {
            isActive = false
        }
    }
}
