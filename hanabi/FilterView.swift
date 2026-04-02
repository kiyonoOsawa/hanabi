import SwiftUI

//更新した花火のエフェクトなどはここに書いていく

enum FireworkPhase {
    case launching
    case exploding
    case finished
}

enum FireworkType {
    case normal
    case shidare
}

struct Firework: Identifiable {
    let id = UUID()
    let launchFrom: CGPoint
    let explodeTo: CGPoint
    let color: Color
    let launchStart: Date
    var phase: FireworkPhase
    var explodeStart: Date?
    let type: FireworkType
    let particles: [FireworkParticle]
    let baseRadius: Double
}

struct FireworkParticle {
    let angle: Double
    let color: Color
    let size: Double
    let opacity: Double
}

struct Star: Identifiable {
    let id = UUID()
    let x: Double
    let y: Double
    let radius: Double
    let baseOpacity: Double
    let twinkleSpeed: Double
}

// MARK: - 星空のView

struct StarFieldView: View, Equatable {
    let stars: [Star]
    init() {
        self.stars = (0..<200).map { _ in
            Star(
                x: Double.random(in: 0...1),
                y: Double.random(in: 0...1),
                radius: Double.random(in: 1.0...2.5),
                baseOpacity: Double.random(in: 0.4...1.0),
                twinkleSpeed: Double.random(in: 0.5...2.0)
            )
        }
    }
    
    static func == (lhs: StarFieldView, rhs: StarFieldView) -> Bool {
        return true // Equatableにして@Stateで使えるように
    }
    
    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation) { _ in
                Canvas { context, size in
                    for star in stars {
                        let twinkle = 0.5 + 0.5 * sin(Date().timeIntervalSinceReferenceDate * star.twinkleSpeed + star.x * 5)
                        let opacity = star.baseOpacity * twinkle
                        context.fill(
                            Path(ellipseIn: CGRect(
                                x: star.x * size.width,
                                y: star.y * size.height,
                                width: star.radius,
                                height: star.radius)),
                            with: .color(Color.white.opacity(opacity))
                        )
                    }
                }
            }
        }
        .ignoresSafeArea()
    }
}


struct NightSkyView: View {
    @State private var fireworks: [Firework] = []
    @State private var starFieldView = StarFieldView()
    
    var body: some View {
        ZStack {
            starFieldView
            
            // 花火
            ForEach(fireworks) { firework in
                FireworkView(firework: firework)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { location in
            addFirework(at: location, type: .normal)
        }
        .onLongPressGesture(minimumDuration: 0.3) {
            let center = CGPoint(x: UIScreen.main.bounds.width/2, y: UIScreen.main.bounds.height/2)
            addFirework(at: center, type: .shidare)
        }
        .simultaneousGesture(
            TapGesture(count: 2).onEnded { _ in
                let center = CGPoint(x: UIScreen.main.bounds.width/2, y: UIScreen.main.bounds.height/2)
                addFirework(at: center, type: .shidare)
            }
        )
    }
    
    func addFirework(at location: CGPoint, type: FireworkType) {
        let color = Color(hue: Double.random(in: 0...1), saturation: 0.8, brightness: 1)
        let numParticles = 60
        let baseHue = Double.random(in: 0...1)
        let baseRadius = Double.random(in: 50...300)
        let particles = (0..<numParticles).map { i in
            let t = Double(i) / Double(numParticles)
            let color = Color(
                hue: baseHue + Double.random(in: -0.03...0.03),
                saturation: 0.7 - t * 0.4 + Double.random(in: -0.05...0.05),
                brightness: 1 - t * 0.2 + Double.random(in: -0.05...0.05)
            )
            return FireworkParticle(
                angle: Double(i) / Double(numParticles) * 2 * .pi,
                color: color,
                size: Double.random(in: 4...8),
                opacity: Double.random(in: 0.7...1.0)
            )
        }
        let firework = Firework(
            launchFrom: CGPoint(x: location.x, y: UIScreen.main.bounds.height),
            explodeTo: location,
            color: color,
            launchStart: Date(),
            phase: .launching,
            explodeStart: nil,
            type: type,
            particles: particles,
            baseRadius: baseRadius
        )
        fireworks.append(firework)
        fireworks.removeAll { $0.phase == .finished }
    }
}

struct FireworkParticleView: View {
    let particle: FireworkParticle
    let type: FireworkType
    let center: CGPoint
    let progress: Double
    let baseRadius: Double
    
    var body: some View {
        let angle = particle.angle
        let radius = progress * baseRadius
        let (x, y): (CGFloat, CGFloat)
        
        switch type {
        case .normal:
            x = center.x + cos(angle) * radius
            y = center.y + sin(angle) * radius
        case .shidare:
            x = center.x + cos(angle) * radius * (1 - progress * 0.7)
            y = center.y + sin(angle) * radius * 0.3 + 2.0 * pow(progress, 2) * 120
        }
        
        return Circle()
            .fill(particle.color.opacity((1 - progress) * particle.opacity))
            .frame(width: particle.size * (1 - progress * 0.7), height: particle.size * (1 - progress * 0.7))
            .position(x: x, y: y)
    }
}


struct FireworkView: View {
    @State private var phase: FireworkPhase
    @State private var explodeStart: Date?
    let firework: Firework
    
    init(firework: Firework) {
        self.firework = firework
        _phase = State(initialValue: firework.phase)
        _explodeStart = State(initialValue: firework.explodeStart)
    }
    
    var body: some View {
        TimelineView(.animation) { timeline in
            let now = Date()
            let launchDuration = 0.7
            let explodeDuration = 1.0
            let launchProgress = min(now.timeIntervalSince(firework.launchStart) / launchDuration, 1.0)
            let shouldExplode = launchProgress >= 1.0
            
            // 状態を更新
            let _ = {
                DispatchQueue.main.async {
                    if phase == .launching && shouldExplode {
                        phase = .exploding
                        explodeStart = now
                    } else if phase == .exploding, let explodeStart = explodeStart, now.timeIntervalSince(explodeStart) > explodeDuration {
                        phase = .finished
                    }
                }
                return 0
            }()
            
            ZStack {
                if phase == .launching {
                    Circle()
                        .fill(firework.color)
                        .frame(width: 12, height: 12)
                        .position(
                            x: firework.launchFrom.x + (firework.explodeTo.x - firework.launchFrom.x) * launchProgress,
                            y: firework.launchFrom.y + (firework.explodeTo.y - firework.launchFrom.y) * launchProgress
                        )
                } else if phase == .exploding, let explodeStart = explodeStart {
                    let elapsed = min(now.timeIntervalSince(explodeStart), explodeDuration)
                    let progress = elapsed / explodeDuration
                    ForEach(0..<firework.particles.count, id: \.self) { i in
                        FireworkParticleView(
                            particle: firework.particles[i],
                            type: firework.type,
                            center: firework.explodeTo,
                            progress: progress,
                            baseRadius: firework.baseRadius
                        )
                    }
                }
            }
        }
    }
}
