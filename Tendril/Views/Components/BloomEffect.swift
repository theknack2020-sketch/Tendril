import SwiftUI

/// A celebratory particle bloom that emits from an anchor point for ~2 seconds.
///
/// Rendered purely with SwiftUI `Canvas` + `TimelineView(.animation)` — no Metal,
/// no third-party libs. Gracefully degrades for Reduce Motion users.
struct BloomEffect: View {
    @Binding var isActive: Bool
    var anchorPoint: UnitPoint
    var tint: Color

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var startDate: Date?

    /// Total lifetime of the bloom animation, in seconds.
    private let duration: TimeInterval = 2.0

    /// Static ring duration used when Reduce Motion is enabled.
    private let staticRingDuration: TimeInterval = 1.5

    /// Deterministic particle descriptors. Generated once and reused on every frame.
    private let particles: [BloomBurstParticle] = BloomBurstParticle.generate(count: 30)

    init(
        isActive: Binding<Bool>,
        anchorPoint: UnitPoint = .center,
        tint: Color = .tendrilGreen
    ) {
        _isActive = isActive
        self.anchorPoint = anchorPoint
        self.tint = tint
    }

    var body: some View {
        Group {
            if reduceMotion {
                staticFallback
            } else {
                animatedCanvas
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .opacity(isActive ? 1 : 0)
        .accessibilityHidden(true)
        .onChange(of: isActive) { _, newValue in
            handleActiveChange(newValue)
        }
    }

    // MARK: - Animated Canvas

    private var animatedCanvas: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: !isActive)) { timeline in
            Canvas { context, size in
                guard let startDate else { return }
                let elapsed = timeline.date.timeIntervalSince(startDate)
                guard elapsed >= 0, elapsed <= duration else { return }

                drawParticles(
                    context: context,
                    size: size,
                    elapsed: elapsed
                )
            }
        }
    }

    private func drawParticles(
        context: GraphicsContext,
        size: CGSize,
        elapsed: TimeInterval
    ) {
        let anchorX = size.width * anchorPoint.x
        let anchorY = size.height * anchorPoint.y

        // Travel radius scales with screen diagonal so the effect looks right on SE + Pro Max.
        let diagonal = sqrt(size.width * size.width + size.height * size.height)
        let maxTravel = diagonal * 0.45

        for particle in particles {
            // Normalized lifetime [0,1] including a per-particle phase offset.
            let phased = (elapsed / duration) + particle.phaseOffset
            guard phased >= 0, phased <= 1 else { continue }

            let eased = particle.easeOut(phased)

            // Outward displacement.
            let travel = maxTravel * particle.reach * eased
            let offsetX = cos(particle.angle) * travel
            var offsetY = sin(particle.angle) * travel

            // Gentle buoyancy — upward drift dominates downward by 35%.
            offsetY -= CGFloat(eased * eased) * particle.buoyancy

            let posX = anchorX + offsetX
            let posY = anchorY + offsetY

            // Fade in over first 200ms, full alpha, fade out over last 600ms of the element's life.
            let alpha = alphaForProgress(phased) * particle.baseAlpha

            // Glow + core — two concentric fills for a soft halo.
            let radius = particle.radius
            let glowRect = CGRect(
                x: posX - radius * 2.4,
                y: posY - radius * 2.4,
                width: radius * 4.8,
                height: radius * 4.8
            )
            let coreRect = CGRect(
                x: posX - radius,
                y: posY - radius,
                width: radius * 2,
                height: radius * 2
            )

            let colorChoice = particle.useTint ? tint : BloomEffect.gold

            var glowContext = context
            glowContext.opacity = alpha * 0.35
            glowContext.addFilter(.blur(radius: radius * 1.6))
            glowContext.fill(Path(ellipseIn: glowRect), with: .color(colorChoice))

            var coreContext = context
            coreContext.opacity = alpha
            coreContext.fill(Path(ellipseIn: coreRect), with: .color(colorChoice.opacity(0.95)))
        }
    }

    /// Envelope: fast fade-in (0 -> 200ms), hold, slow fade-out (last 600ms).
    private func alphaForProgress(_ progress: Double) -> Double {
        let fadeIn = 0.10 // 200ms of 2000ms = 0.10
        let fadeOut = 0.30 // 600ms of 2000ms = 0.30

        if progress < fadeIn {
            return progress / fadeIn
        }
        if progress > (1 - fadeOut) {
            return max(0, (1 - progress) / fadeOut)
        }
        return 1
    }

    // MARK: - Reduce Motion Fallback

    private var staticFallback: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let radius = min(size.width, size.height) * 0.18

            ZStack {
                Circle()
                    .stroke(tint.opacity(0.35), lineWidth: 2)
                    .frame(width: radius * 2, height: radius * 2)

                ForEach(0 ..< 8, id: \.self) { index in
                    Circle()
                        .fill(index.isMultiple(of: 2) ? tint : BloomEffect.gold)
                        .frame(width: 6, height: 6)
                        .offset(
                            x: cos(Double(index) / 8 * 2 * .pi) * Double(radius),
                            y: sin(Double(index) / 8 * 2 * .pi) * Double(radius)
                        )
                }
            }
            .position(
                x: size.width * anchorPoint.x,
                y: size.height * anchorPoint.y
            )
        }
    }

    // MARK: - Lifecycle

    private func handleActiveChange(_ newValue: Bool) {
        guard newValue else {
            startDate = nil
            return
        }

        startDate = .now
        let dismissDelay = reduceMotion ? staticRingDuration : duration

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(dismissDelay))
            isActive = false
            startDate = nil
        }
    }

    // MARK: - Palette

    /// Warm gold complement used alongside the tint for a celebratory mix.
    fileprivate static let gold = Color(red: 0.97, green: 0.82, blue: 0.38)
}

// MARK: - Particle Descriptor

private struct BloomBurstParticle {
    let angle: Double
    let reach: Double
    let radius: CGFloat
    let phaseOffset: Double
    let buoyancy: Double
    let baseAlpha: Double
    let useTint: Bool
    let easePower: Double

    /// Cubic ease-out with a configurable power for variety across particles.
    func easeOut(_ progress: Double) -> Double {
        let clamped = min(max(progress, 0), 1)
        return 1 - pow(1 - clamped, easePower)
    }

    /// Build a deterministic, reproducible particle set using a lightweight hash-based PRNG.
    static func generate(count: Int) -> [BloomBurstParticle] {
        var result: [BloomBurstParticle] = []
        result.reserveCapacity(count)

        for index in 0 ..< count {
            let seed = Double(index) * 73.93 + 11.1

            // Angle distribution: wider upward (-135° → -45°), narrower downward.
            // Biased by placing 70% of particles in the upper hemisphere.
            let fracAngle = pseudo(seed: seed, salt: 1)
            let angle: Double = if pseudo(seed: seed, salt: 2) < 0.7 {
                // Upper hemisphere: -π to 0 (remember SwiftUI y+ is down)
                -Double.pi + fracAngle * Double.pi
            } else {
                // Lower hemisphere: 0 to π, compressed to ±45° around straight down.
                (Double.pi / 2) + (fracAngle - 0.5) * (Double.pi / 2)
            }

            let reach = 0.65 + pseudo(seed: seed, salt: 3) * 0.35 // 0.65 - 1.00
            let radius = CGFloat(3 + pseudo(seed: seed, salt: 4) * 3) // 3 - 6 pt
            let phaseOffset = -pseudo(seed: seed, salt: 5) * 0.15 // 0 - -0.15
            let buoyancy = 40 + pseudo(seed: seed, salt: 6) * 50 // 40 - 90 pt
            let baseAlpha = 0.75 + pseudo(seed: seed, salt: 7) * 0.25 // 0.75 - 1.00
            let useTint = pseudo(seed: seed, salt: 8) > 0.5
            let easePower = 1.8 + pseudo(seed: seed, salt: 9) * 0.8 // 1.8 - 2.6

            result.append(
                BloomBurstParticle(
                    angle: angle,
                    reach: reach,
                    radius: radius,
                    phaseOffset: phaseOffset,
                    buoyancy: buoyancy,
                    baseAlpha: baseAlpha,
                    useTint: useTint,
                    easePower: easePower
                )
            )
        }

        return result
    }

    /// Simple deterministic pseudo-random in [0, 1).
    private static func pseudo(seed: Double, salt: Double) -> Double {
        let value = sin(seed * 12.9898 + salt * 78.233) * 43758.5453
        return value - floor(value)
    }
}

#Preview {
    struct PreviewHost: View {
        @State private var active = false

        var body: some View {
            ZStack {
                Color.tendrilCream.ignoresSafeArea()

                VStack(spacing: 24) {
                    Text("Bloom Preview")
                        .font(.title.weight(.bold))

                    Button("Trigger") {
                        active = true
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.tendrilGreen)
                }
            }
            .overlay {
                BloomEffect(isActive: $active)
            }
        }
    }

    return PreviewHost()
}
