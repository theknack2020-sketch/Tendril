import SwiftUI

// MARK: - Ground Layer

struct GroundLayer: View {
    let stage: GardenStage

    var body: some View {
        ZStack(alignment: .bottom) {
            // Ground with richer gradient
            Ellipse()
                .fill(groundGradient)
                .frame(height: 120)
                .offset(y: 40)
                .shadow(color: groundShadowColor, radius: 10, x: 0, y: -5)
        }
        .accessibilityHidden(true)
    }

    private var groundShadowColor: Color {
        switch stage {
        case .barren: .black.opacity(0.08)
        case .sprouting: .green.opacity(0.06)
        case .growing: .green.opacity(0.10)
        case .flourishing: .green.opacity(0.15)
        }
    }

    private var groundGradient: LinearGradient {
        let colors: [Color] = switch stage {
        case .barren: [Color(red: 0.60, green: 0.52, blue: 0.42), Color(red: 0.50, green: 0.42, blue: 0.32)]
        case .sprouting: [Color(red: 0.55, green: 0.52, blue: 0.38), Color(red: 0.45, green: 0.42, blue: 0.28)]
        case .growing: [Color(red: 0.45, green: 0.55, blue: 0.35), Color(red: 0.35, green: 0.45, blue: 0.25)]
        case .flourishing: [Color(red: 0.40, green: 0.58, blue: 0.32), Color(red: 0.30, green: 0.48, blue: 0.22)]
        }
        return LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom)
    }
}

// MARK: - Stone

struct GardenStone: View {
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        ZStack {
            // Ambient shadow beneath stone
            Ellipse()
                .fill(Color.black.opacity(0.08))
                .frame(width: width * 1.1, height: height * 0.5)
                .offset(y: height * 0.4)
                .blur(radius: 3)

            Ellipse()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.70, green: 0.67, blue: 0.62), Color(red: 0.52, green: 0.49, blue: 0.44)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: width, height: height)
                .shadow(color: .black.opacity(0.12), radius: 2, y: 2)
                // Subtle highlight on top edge
                .overlay {
                    Ellipse()
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.15), .clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                        .frame(width: width * 0.8, height: height * 0.5)
                        .offset(y: -height * 0.1)
                }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Plant

struct GardenPlant: View {
    let stage: GardenStage
    let variety: Int // 0-2 for different looks

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            // Ambient glow behind plant (brighter for completed/flourishing)
            if stage == .growing || stage == .flourishing {
                Circle()
                    .fill(plantGlowColor)
                    .frame(width: glowSize, height: glowSize)
                    .blur(radius: glowSize * 0.4)
                    .opacity(0.6)
            }

            // Ambient shadow on ground
            Ellipse()
                .fill(Color.black.opacity(0.06))
                .frame(width: plantShadowWidth, height: plantShadowWidth * 0.3)
                .offset(y: plantShadowOffset)
                .blur(radius: 3)

            switch stage {
            case .barren:
                Circle()
                    .fill(Color(red: 0.50, green: 0.42, blue: 0.32))
                    .frame(width: 4, height: 4)

            case .sprouting:
                VStack(spacing: 0) {
                    Leaf(angle: variety == 0 ? -20 : 20)
                        .fill(Color(red: 0.55, green: 0.72, blue: 0.45))
                        .frame(width: 10, height: 14)
                        .shadow(color: .green.opacity(0.2), radius: 3, x: 0, y: 1)
                    Rectangle()
                        .fill(Color(red: 0.45, green: 0.60, blue: 0.35))
                        .frame(width: 2, height: 12)
                }

            case .growing:
                VStack(spacing: 0) {
                    HStack(spacing: -4) {
                        Leaf(angle: -30)
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.50, green: 0.70, blue: 0.42), Color(red: 0.40, green: 0.58, blue: 0.32)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 14, height: 18)
                            .shadow(color: .green.opacity(0.15), radius: 3, x: -1, y: 1)
                        Leaf(angle: 30)
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.55, green: 0.75, blue: 0.46), Color(red: 0.42, green: 0.62, blue: 0.36)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 14, height: 18)
                            .shadow(color: .green.opacity(0.15), radius: 3, x: 1, y: 1)
                    }
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.42, green: 0.58, blue: 0.32), Color(red: 0.35, green: 0.50, blue: 0.25)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 3, height: 20)
                }

            case .flourishing:
                VStack(spacing: 0) {
                    ZStack {
                        // Petal glow
                        Circle()
                            .fill(petalColor(variety: variety).opacity(0.15))
                            .frame(width: 32, height: 32)
                            .blur(radius: 6)

                        ForEach(0 ..< 5, id: \.self) { i in
                            Ellipse()
                                .fill(
                                    LinearGradient(
                                        colors: [petalColor(variety: variety), petalColor(variety: variety).opacity(0.7)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(width: 8, height: 12)
                                .rotationEffect(.degrees(Double(i) * 72))
                                .shadow(color: petalColor(variety: variety).opacity(0.25), radius: 3, x: 0, y: 1)
                        }
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [.yellow, Color(red: 0.95, green: 0.80, blue: 0.20)],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 4
                                )
                            )
                            .frame(width: 7, height: 7)
                            .shadow(color: .yellow.opacity(0.4), radius: 4, x: 0, y: 0)
                    }
                    .frame(width: 28, height: 28)

                    HStack(spacing: -6) {
                        Leaf(angle: -35)
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.45, green: 0.67, blue: 0.38), Color(red: 0.35, green: 0.55, blue: 0.28)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 16, height: 22)
                            .shadow(color: .green.opacity(0.15), radius: 3, x: -1, y: 1)
                        Leaf(angle: 35)
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.50, green: 0.72, blue: 0.42), Color(red: 0.38, green: 0.58, blue: 0.30)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .frame(width: 16, height: 22)
                            .shadow(color: .green.opacity(0.15), radius: 3, x: 1, y: 1)
                    }
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.38, green: 0.52, blue: 0.30), Color(red: 0.30, green: 0.44, blue: 0.22)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 3, height: 22)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private var plantGlowColor: Color {
        switch stage {
        case .barren, .sprouting: .clear
        case .growing: .green.opacity(0.12)
        case .flourishing: petalColor(variety: variety).opacity(0.18)
        }
    }

    private var glowSize: CGFloat {
        switch stage {
        case .barren, .sprouting: 0
        case .growing: 30
        case .flourishing: 40
        }
    }

    private var plantShadowWidth: CGFloat {
        switch stage {
        case .barren: 6
        case .sprouting: 12
        case .growing: 20
        case .flourishing: 28
        }
    }

    private var plantShadowOffset: CGFloat {
        switch stage {
        case .barren: 5
        case .sprouting: 18
        case .growing: 28
        case .flourishing: 36
        }
    }

    private func petalColor(variety: Int) -> Color {
        switch variety % 3 {
        case 0: Color(red: 0.90, green: 0.50, blue: 0.55)
        case 1: Color(red: 0.70, green: 0.55, blue: 0.80)
        default: Color(red: 0.95, green: 0.75, blue: 0.40)
        }
    }
}

// MARK: - Leaf Shape

struct Leaf: Shape {
    let angle: Double

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height

        path.move(to: CGPoint(x: w / 2, y: h))
        path.addQuadCurve(
            to: CGPoint(x: w / 2, y: 0),
            control: CGPoint(x: w * 0.9, y: h * 0.4)
        )
        path.addQuadCurve(
            to: CGPoint(x: w / 2, y: h),
            control: CGPoint(x: w * 0.1, y: h * 0.4)
        )

        let transform = CGAffineTransform(translationX: -w / 2, y: -h / 2)
            .rotated(by: angle * .pi / 180)
            .translatedBy(x: w / 2, y: h / 2)
        return path.applying(transform)
    }
}

// MARK: - Tree (flourishing only)

struct GardenTree: View {
    var body: some View {
        ZStack {
            // Tree glow
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.45, green: 0.65, blue: 0.35).opacity(0.15), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 40
                    )
                )
                .frame(width: 80, height: 65)
                .offset(y: -8)

            // Ground shadow
            Ellipse()
                .fill(Color.black.opacity(0.08))
                .frame(width: 45, height: 12)
                .offset(y: 38)
                .blur(radius: 4)

            // Trunk
            Rectangle()
                .fill(
                    LinearGradient(
                        colors: [Color(red: 0.55, green: 0.42, blue: 0.30), Color(red: 0.40, green: 0.30, blue: 0.20)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 8, height: 40)
                .offset(y: 18)
                .shadow(color: .black.opacity(0.12), radius: 2, x: 1, y: 2)

            // Canopy
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.50, green: 0.70, blue: 0.38), Color(red: 0.35, green: 0.52, blue: 0.28)],
                        center: .init(x: 0.45, y: 0.4),
                        startRadius: 0,
                        endRadius: 30
                    )
                )
                .frame(width: 55, height: 45)
                .offset(y: -8)
                .shadow(color: .green.opacity(0.20), radius: 8, x: 0, y: 3)
                // Highlight on top
                .overlay {
                    Ellipse()
                        .fill(
                            LinearGradient(
                                colors: [.white.opacity(0.10), .clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                        .frame(width: 40, height: 20)
                        .offset(y: -14)
                }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Bloom Particle

struct BloomParticle: View {
    @State private var offset: CGSize = .zero
    @State private var opacity: Double = 1
    @State private var scale: Double = 0.5
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let color: Color

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 6, height: 6)
            .scaleEffect(scale)
            .opacity(opacity)
            .offset(offset)
            .shadow(color: color.opacity(0.4), radius: 4, x: 0, y: 0)
            .onAppear {
                guard !reduceMotion else {
                    opacity = 0
                    return
                }
                withAnimation(.easeOut(duration: 1.2)) {
                    offset = CGSize(
                        width: CGFloat.random(in: -40 ... 40),
                        height: CGFloat.random(in: -50 ... -10)
                    )
                    opacity = 0
                    scale = 1.5
                }
            }
            .accessibilityHidden(true)
    }
}

// MARK: - Swaying Plants (Wind Animation)

/// Drives a single `TimelineView(.animation)` tick for all plants in a stage.
/// Each plant receives a unique phase offset so the scene never sways in unison.
/// Rotation pivots at `.bottom` so the base stays rooted to the ground.
/// Honors Reduce Motion: collapses to a static snapshot (no per-frame ticks).
struct SwayingPlants: View {
    let stage: GardenStage
    let reduceMotion: Bool

    /// Amplitude (degrees) of the wind sway. Kept small so the scene breathes
    /// without looking windswept. Flourishing plants sway slightly more because
    /// they are visually "heavier" and benefit from softer motion.
    private var amplitude: Double {
        switch stage {
        case .barren: 0.8
        case .sprouting: 1.4
        case .growing: 2.0
        case .flourishing: 2.4
        }
    }

    /// Period (seconds) of a full sway cycle. Slow breath, not gusts.
    private let basePeriod: Double = 5.2

    var body: some View {
        if reduceMotion {
            staticPlantLayout
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: false)) { timeline in
                let timeValue = timeline.date.timeIntervalSinceReferenceDate
                animatedPlantLayout(time: timeValue)
            }
        }
    }

    /// Pre-computed per-plant sway angles for a given instant.
    /// Phase offsets (golden-angle-ish) ensure plants never move in unison.
    private func swayAngles(time: Double) -> [Double] {
        let phase0 = time * (2 * .pi / basePeriod)
        return [
            sin(phase0) * amplitude,
            sin(phase0 + 1.37) * amplitude,
            sin(phase0 + 2.74) * amplitude,
            sin(phase0 + 4.11) * amplitude,
            sin(phase0 + 5.48) * amplitude,
        ]
    }

    @ViewBuilder
    private func animatedPlantLayout(time: Double) -> some View {
        let sway = swayAngles(time: time)
        ZStack {
            switch stage {
            case .barren: swayingBarren(sway: sway)
            case .sprouting: swayingSprouting(sway: sway)
            case .growing: swayingGrowing(sway: sway)
            case .flourishing: swayingFlourishing(sway: sway)
            }
        }
    }

    @ViewBuilder
    private func swayingBarren(sway: [Double]) -> some View {
        GardenPlant(stage: .barren, variety: 0)
            .rotationEffect(.degrees(sway[0]), anchor: .bottom)
            .offset(x: -20, y: 15)
        GardenPlant(stage: .barren, variety: 1)
            .rotationEffect(.degrees(sway[1]), anchor: .bottom)
            .offset(x: 30, y: 20)
    }

    @ViewBuilder
    private func swayingSprouting(sway: [Double]) -> some View {
        GardenPlant(stage: .sprouting, variety: 0)
            .rotationEffect(.degrees(sway[0]), anchor: .bottom)
            .offset(x: -30, y: 5)
        GardenPlant(stage: .sprouting, variety: 1)
            .rotationEffect(.degrees(sway[1]), anchor: .bottom)
            .offset(x: 20, y: 10)
        GardenPlant(stage: .barren, variety: 2)
            .rotationEffect(.degrees(sway[2] * 0.6), anchor: .bottom)
            .offset(x: 50, y: 20)
    }

    @ViewBuilder
    private func swayingGrowing(sway: [Double]) -> some View {
        GardenPlant(stage: .growing, variety: 0)
            .rotationEffect(.degrees(sway[0]), anchor: .bottom)
            .offset(x: -40, y: 0)
        GardenPlant(stage: .growing, variety: 1)
            .rotationEffect(.degrees(sway[1]), anchor: .bottom)
            .offset(x: 25, y: 5)
        GardenPlant(stage: .sprouting, variety: 2)
            .rotationEffect(.degrees(sway[2] * 0.8), anchor: .bottom)
            .offset(x: -10, y: 15)
        GardenPlant(stage: .sprouting, variety: 0)
            .rotationEffect(.degrees(sway[3] * 0.8), anchor: .bottom)
            .offset(x: 55, y: 12)
    }

    @ViewBuilder
    private func swayingFlourishing(sway: [Double]) -> some View {
        // Tree gets the gentlest sway — it's the visual anchor.
        GardenTree()
            .rotationEffect(.degrees(sway[0] * 0.5), anchor: .bottom)
            .offset(x: 0, y: -15)
        GardenPlant(stage: .flourishing, variety: 0)
            .rotationEffect(.degrees(sway[1]), anchor: .bottom)
            .offset(x: -45, y: 5)
        GardenPlant(stage: .flourishing, variety: 1)
            .rotationEffect(.degrees(sway[2]), anchor: .bottom)
            .offset(x: 40, y: 2)
        GardenPlant(stage: .growing, variety: 2)
            .rotationEffect(.degrees(sway[3] * 0.8), anchor: .bottom)
            .offset(x: -20, y: 18)
        GardenPlant(stage: .growing, variety: 0)
            .rotationEffect(.degrees(sway[4] * 0.8), anchor: .bottom)
            .offset(x: 60, y: 15)
    }

    /// Static fallback for Reduce Motion — identical placement, no rotation.
    private var staticPlantLayout: some View {
        ZStack {
            switch stage {
            case .barren:
                GardenPlant(stage: .barren, variety: 0)
                    .offset(x: -20, y: 15)
                GardenPlant(stage: .barren, variety: 1)
                    .offset(x: 30, y: 20)

            case .sprouting:
                GardenPlant(stage: .sprouting, variety: 0)
                    .offset(x: -30, y: 5)
                GardenPlant(stage: .sprouting, variety: 1)
                    .offset(x: 20, y: 10)
                GardenPlant(stage: .barren, variety: 2)
                    .offset(x: 50, y: 20)

            case .growing:
                GardenPlant(stage: .growing, variety: 0)
                    .offset(x: -40, y: 0)
                GardenPlant(stage: .growing, variety: 1)
                    .offset(x: 25, y: 5)
                GardenPlant(stage: .sprouting, variety: 2)
                    .offset(x: -10, y: 15)
                GardenPlant(stage: .sprouting, variety: 0)
                    .offset(x: 55, y: 12)

            case .flourishing:
                GardenTree()
                    .offset(x: 0, y: -15)
                GardenPlant(stage: .flourishing, variety: 0)
                    .offset(x: -45, y: 5)
                GardenPlant(stage: .flourishing, variety: 1)
                    .offset(x: 40, y: 2)
                GardenPlant(stage: .growing, variety: 2)
                    .offset(x: -20, y: 18)
                GardenPlant(stage: .growing, variety: 0)
                    .offset(x: 60, y: 15)
            }
        }
    }
}

// MARK: - Floating Petal (single ambient particle)

/// Renders a single petal/firefly drifting diagonally across the garden
/// every ~16 seconds. Uses a `Canvas` (single GPU-friendly draw call per
/// frame) driven by `TimelineView(.animation)`. Only ONE particle is ever
/// active at a time so the effect feels incidental, not busy.
struct FloatingPetalLayer: View {
    let stage: GardenStage

    /// A full cycle = drift from off-screen left to off-screen right + gap.
    /// 16 s feels "rare enough to be a gift" without feeling broken.
    private let cycleDuration: Double = 16.0
    /// Fraction of the cycle during which the petal is actively visible.
    private let visibleFraction: Double = 0.55

    private var petalColor: Color {
        switch stage {
        case .barren: Color(red: 0.85, green: 0.85, blue: 0.78) // pale straw
        case .sprouting: Color(red: 0.78, green: 0.90, blue: 0.72) // soft leaf
        case .growing: Color(red: 0.95, green: 0.92, blue: 0.55) // warm firefly
        case .flourishing: Color(red: 0.98, green: 0.72, blue: 0.80) // pink petal
        }
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: false)) { timeline in
            Canvas { context, size in
                let timeValue = timeline.date.timeIntervalSinceReferenceDate
                let cyclePosition = (timeValue.truncatingRemainder(dividingBy: cycleDuration)) / cycleDuration
                guard cyclePosition < visibleFraction else { return }

                // Normalized progress within the visible window (0...1)
                let progress = cyclePosition / visibleFraction

                // Diagonal drift: left-low to right-high, with a slight horizontal
                // wobble for organic motion.
                let xStart: CGFloat = -20
                let xEnd: CGFloat = size.width + 20
                let posX = xStart + (xEnd - xStart) * CGFloat(progress)
                    + CGFloat(sin(progress * .pi * 2.5)) * 6

                let yStart: CGFloat = size.height * 0.72
                let yEnd: CGFloat = size.height * 0.18
                let posY = yStart + (yEnd - yStart) * CGFloat(progress)

                // Smooth fade in first 20%, fade out last 25%.
                let fadeIn = min(1.0, progress / 0.20)
                let fadeOut = min(1.0, (1.0 - progress) / 0.25)
                let alpha = fadeIn * fadeOut * 0.85

                context.opacity = alpha
                let radius: CGFloat = 3.0
                let rect = CGRect(
                    x: posX - radius,
                    y: posY - radius,
                    width: radius * 2,
                    height: radius * 2
                )
                // Soft glow underlay
                var glowContext = context
                glowContext.opacity = alpha * 0.4
                glowContext.addFilter(.blur(radius: 4))
                glowContext.fill(
                    Path(ellipseIn: rect.insetBy(dx: -3, dy: -3)),
                    with: .color(petalColor)
                )
                // Core petal
                context.fill(
                    Path(ellipseIn: rect),
                    with: .color(petalColor)
                )
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Flourishing Glow Halo (pulses on fully bloomed garden)

/// Soft pulsing halo drawn behind the whole garden when stage is `.flourishing`.
/// Uses a `TimelineView` to drive the glow opacity via a low-frequency sine
/// wave. Rendered as a radial gradient (not a shadow) so it composites cheaply
/// and never triggers layout passes.
struct FlourishingGlowLayer: View {
    let reduceMotion: Bool

    /// 4.8 s pulse period — slow, meditative breathing.
    private let period: Double = 4.8

    var body: some View {
        if reduceMotion {
            // Static soft glow — still beautiful, no pulse.
            glow(intensity: 0.55)
        } else {
            TimelineView(.animation(minimumInterval: 1.0 / 20.0, paused: false)) { timeline in
                let timeValue = timeline.date.timeIntervalSinceReferenceDate
                let phase = timeValue * (2 * .pi / period)
                // 0.45 ... 0.75 intensity range — gentle breathing.
                let intensity = 0.60 + sin(phase) * 0.15
                glow(intensity: intensity)
            }
        }
    }

    private func glow(intensity: Double) -> some View {
        RadialGradient(
            colors: [
                Color(red: 0.65, green: 0.95, blue: 0.70).opacity(intensity * 0.35),
                Color(red: 0.65, green: 0.95, blue: 0.70).opacity(intensity * 0.12),
                .clear,
            ],
            center: .center,
            startRadius: 20,
            endRadius: 220
        )
        .blendMode(.plusLighter)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
