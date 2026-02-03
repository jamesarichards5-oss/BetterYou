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
            withAnimation(.linear(duration: 2.0).delay(particles[i].delay)) {
                particles[i].y = 900
                particles[i].x += Double.random(in: -50...50)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            isActive = false
        }
    }
}
