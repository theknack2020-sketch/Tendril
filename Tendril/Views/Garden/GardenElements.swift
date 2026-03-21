import SwiftUI

// MARK: - Ground Layer

struct GroundLayer: View {
    let stage: GardenStage

    var body: some View {
        ZStack(alignment: .bottom) {
            // Sky gradient
            LinearGradient(
                colors: skyColors,
                startPoint: .top,
                endPoint: .bottom
            )

            // Ground
            Ellipse()
                .fill(groundGradient)
                .frame(height: 120)
                .offset(y: 40)
        }
    }

    private var skyColors: [Color] {
        switch stage {
        case .barren: [Color(red: 0.85, green: 0.82, blue: 0.78), Color(red: 0.92, green: 0.89, blue: 0.85)]
        case .sprouting: [Color(red: 0.75, green: 0.85, blue: 0.92), Color(red: 0.88, green: 0.93, blue: 0.95)]
        case .growing: [Color(red: 0.60, green: 0.80, blue: 0.92), Color(red: 0.82, green: 0.91, blue: 0.95)]
        case .flourishing: [Color(red: 0.50, green: 0.75, blue: 0.90), Color(red: 0.78, green: 0.90, blue: 0.95)]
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
        Ellipse()
            .fill(
                LinearGradient(
                    colors: [Color(red: 0.65, green: 0.62, blue: 0.58), Color(red: 0.55, green: 0.52, blue: 0.48)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: width, height: height)
            .shadow(color: .black.opacity(0.15), radius: 2, y: 2)
    }
}

// MARK: - Plant

struct GardenPlant: View {
    let stage: GardenStage
    let variety: Int // 0-2 for different looks

    var body: some View {
        ZStack {
            switch stage {
            case .barren:
                // Just a tiny dot/seed
                Circle()
                    .fill(Color(red: 0.50, green: 0.42, blue: 0.32))
                    .frame(width: 4, height: 4)

            case .sprouting:
                // Small sprout
                VStack(spacing: 0) {
                    Leaf(angle: variety == 0 ? -20 : 20)
                        .fill(Color(red: 0.55, green: 0.72, blue: 0.45))
                        .frame(width: 10, height: 14)
                    Rectangle()
                        .fill(Color(red: 0.45, green: 0.60, blue: 0.35))
                        .frame(width: 2, height: 12)
                }

            case .growing:
                // Medium plant with multiple leaves
                VStack(spacing: 0) {
                    HStack(spacing: -4) {
                        Leaf(angle: -30)
                            .fill(Color(red: 0.45, green: 0.65, blue: 0.38))
                            .frame(width: 14, height: 18)
                        Leaf(angle: 30)
                            .fill(Color(red: 0.50, green: 0.70, blue: 0.42))
                            .frame(width: 14, height: 18)
                    }
                    Rectangle()
                        .fill(Color(red: 0.40, green: 0.55, blue: 0.30))
                        .frame(width: 3, height: 20)
                }

            case .flourishing:
                // Full plant with flower or fruit
                VStack(spacing: 0) {
                    // Flower/bloom
                    ZStack {
                        ForEach(0..<5, id: \.self) { i in
                            Ellipse()
                                .fill(petalColor(variety: variety))
                                .frame(width: 8, height: 12)
                                .rotationEffect(.degrees(Double(i) * 72))
                        }
                        Circle()
                            .fill(.yellow)
                            .frame(width: 6, height: 6)
                    }
                    .frame(width: 24, height: 24)

                    HStack(spacing: -6) {
                        Leaf(angle: -35)
                            .fill(Color(red: 0.40, green: 0.62, blue: 0.35))
                            .frame(width: 16, height: 22)
                        Leaf(angle: 35)
                            .fill(Color(red: 0.45, green: 0.67, blue: 0.40))
                            .frame(width: 16, height: 22)
                    }
                    Rectangle()
                        .fill(Color(red: 0.35, green: 0.50, blue: 0.28))
                        .frame(width: 3, height: 22)
                }
            }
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
            // Trunk
            Rectangle()
                .fill(Color(red: 0.45, green: 0.35, blue: 0.25))
                .frame(width: 8, height: 40)
                .offset(y: 18)

            // Canopy
            Ellipse()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.45, green: 0.65, blue: 0.35), Color(red: 0.35, green: 0.52, blue: 0.28)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 30
                    )
                )
                .frame(width: 55, height: 45)
                .offset(y: -8)
        }
    }
}

// MARK: - Bloom Particle

struct BloomParticle: View {
    @State private var offset: CGSize = .zero
    @State private var opacity: Double = 1
    @State private var scale: Double = 0.5

    let color: Color

    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 6, height: 6)
            .scaleEffect(scale)
            .opacity(opacity)
            .offset(offset)
            .onAppear {
                withAnimation(.easeOut(duration: 1.2)) {
                    offset = CGSize(
                        width: CGFloat.random(in: -40...40),
                        height: CGFloat.random(in: -50...(-10))
                    )
                    opacity = 0
                    scale = 1.5
                }
            }
    }
}
