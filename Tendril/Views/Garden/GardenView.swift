import SwiftData
import SwiftUI
import TipKit

struct GardenView: View {
    let habits: [Habit]
    var compact: Bool = true
    @State private var showBloom = false
    @State private var bloomID = UUID()
    @State private var showingPaywall = false
    @State private var showFullscreenGarden = false
    @State private var previousStage: GardenStage = .barren
    @State private var hasInitializedStage = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let subscriptions = SubscriptionManager.shared
    private let gardenStageTip = GardenStageTip()
    @Environment(\.horizontalSizeClass) private var sizeClass

    // Dynamic Type-aware progress ring sizes
    @ScaledMetric(relativeTo: .caption) private var compactRingSize: CGFloat = 32
    @ScaledMetric(relativeTo: .caption) private var wideRingSize: CGFloat = 36
    @ScaledMetric(relativeTo: .callout) private var fullRingSize: CGFloat = 56

    private var stage: GardenStage {
        GardenCalculator.calculateStage(habits: habits)
    }

    private var todayProgress: Double {
        GardenCalculator.todayProgress(habits: habits)
    }

    private var isRegularWidth: Bool {
        sizeClass == .regular
    }

    private var currentStreak: Int {
        habits.isEmpty ? 0 : habits.map(\.currentStreak).max() ?? 0
    }

    var body: some View {
        Group {
            if compact {
                if isRegularWidth {
                    compactGardenWide
                } else {
                    compactGarden
                }
            } else {
                if subscriptions.isPremium {
                    if isRegularWidth {
                        fullGardenWide
                    } else {
                        fullGarden
                    }
                } else {
                    lockedFullGarden
                }
            }
        }
        .popoverTip(gardenStageTip, arrowEdge: .top)
        .onChange(of: stage) { _, newStage in
            // Skip the very first render so the initial stage read does not
            // count as an upgrade. After that, any forward transition feeds
            // the review gate and unlocks the garden-stage tip.
            if hasInitializedStage, newStage.rawValue > previousStage.rawValue {
                ReviewManager.shared.recordPositiveAction(.gardenStageUnlocked)
                GardenStageTip.stageUpgraded = true
            }
            previousStage = newStage
            hasInitializedStage = true
        }
        .task {
            if !hasInitializedStage {
                previousStage = stage
                hasInitializedStage = true
            }
        }
    }

    // MARK: - Locked Full Garden (Pro Gate)

    private var lockedFullGarden: some View {
        Button {
            FeedbackManager.shared.cardPress()
            showingPaywall = true
        } label: {
            ZStack {
                // Blurred preview
                ZStack {
                    AmbientSkyBackground(stage: stage)
                    GroundLayer(stage: stage)
                    gardenContent
                }
                .frame(height: gardenHeight)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .blur(radius: 4)
                .allowsHitTesting(false)

                // Lock overlay
                VStack(spacing: TendrilSpacing.sm) {
                    Image(systemName: "lock.fill")
                        .font(.title)
                        .foregroundStyle(.orange)
                        .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 4)
                        .accessibilityHidden(true)

                    Text("Full Garden View")
                        .font(.subheadline.weight(.semibold))

                    Text("Unlock with Premium")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(TendrilSpacing.lg)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
                )
            }
        }
        .buttonStyle(CardPressButtonStyle())
        .frame(height: gardenHeight)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 12, x: 0, y: 6)
        .sheet(isPresented: $showingPaywall) {
            PaywallView()
        }
        .accessibilityLabel("Full Garden View — Premium feature. Tap to unlock.")
    }

    // MARK: - Compact Wide (iPad Today tab header)

    private var compactGardenWide: some View {
        let parallaxEnabled = !reduceMotion
        return HStack(spacing: 0) {
            ZStack {
                AmbientSkyBackground(stage: stage)
                    .visualEffect { content, proxy in
                        content.offset(y: parallaxEnabled ? ParallaxMath.sky(proxy: proxy) : 0)
                    }
                GroundLayer(stage: stage)
                    .visualEffect { content, proxy in
                        content.offset(y: parallaxEnabled ? ParallaxMath.ground(proxy: proxy) : 0)
                    }

                if stage == .flourishing {
                    FlourishingGlowLayer(reduceMotion: reduceMotion)
                }

                gardenContent
                    .scaleEffect(0.7)
                    .offset(y: 8)

                if !reduceMotion {
                    FloatingPetalLayer(stage: stage)
                }
            }
            .frame(maxWidth: .infinity)

            VStack(alignment: .leading, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(stage.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                    Text(stage.subtitle)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                        .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                }

                ZStack {
                    Circle()
                        .strokeBorder(.white.opacity(0.3), lineWidth: 2)
                    Circle()
                        .trim(from: 0, to: todayProgress)
                        .stroke(.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .shadow(color: .white.opacity(0.3), radius: 2, x: 0, y: 0)
                    Text("\(Int(todayProgress * 100))%")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                }
                .frame(width: wideRingSize, height: wideRingSize)
                .accessibilityHidden(true)
            }
            .padding(.trailing, TendrilSpacing.lg)
            .frame(minWidth: 140, idealWidth: 160, maxWidth: 200)
        }
        .frame(minHeight: 120, idealHeight: 140, maxHeight: 180)
        .background(
            ZStack {
                AmbientSkyBackground(stage: stage)
                GroundLayer(stage: stage)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Garden: \(stage.title). \(stage.subtitle). Today's progress: \(Int(todayProgress * 100)) percent")
    }

    // MARK: - Compact (Today tab header)

    private var compactGarden: some View {
        // Capture locally so the Sendable `.visualEffect` closure never
        // touches main-actor state.
        let parallaxEnabled = !reduceMotion
        return ZStack {
            // Sky background — moves slower than foreground when the parent
            // ScrollView scrolls (parallax). `visualEffect` reads the nearest
            // vertical scroll view's bounds and offsets on the GPU, so there
            // is no layout cost. No-op when not inside a scroll view.
            AmbientSkyBackground(stage: stage)
                .visualEffect { content, proxy in
                    content.offset(y: parallaxEnabled ? ParallaxMath.sky(proxy: proxy) : 0)
                }
            GroundLayer(stage: stage)
                .visualEffect { content, proxy in
                    content.offset(y: parallaxEnabled ? ParallaxMath.ground(proxy: proxy) : 0)
                }

            // Flourishing halo — pulses when fully bloomed.
            if stage == .flourishing {
                FlourishingGlowLayer(reduceMotion: reduceMotion)
            }

            gardenContent
                .scaleEffect(0.6)
                .offset(y: 10)

            // Floating particles (existing ambient sparkles)
            if !reduceMotion {
                GardenParticleCanvas(stage: stage)
            }

            // Occasional drifting petal / firefly (single particle at a time)
            if !reduceMotion {
                FloatingPetalLayer(stage: stage)
            }

            // Status overlay
            VStack {
                Spacer()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stage.title)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.3), radius: 2, x: 0, y: 1)
                        Text(stage.subtitle)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.8))
                            .shadow(color: .black.opacity(0.2), radius: 2, x: 0, y: 1)
                    }
                    Spacer()
                    // Today's progress ring
                    ZStack {
                        Circle()
                            .strokeBorder(.white.opacity(0.3), lineWidth: 2)
                        Circle()
                            .trim(from: 0, to: todayProgress)
                            .stroke(.white, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                            .shadow(color: .white.opacity(0.3), radius: 2, x: 0, y: 0)
                        Text("\(Int(todayProgress * 100))%")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.white)
                            .contentTransition(.numericText())
                    }
                    .frame(width: compactRingSize, height: compactRingSize)
                    .accessibilityHidden(true)
                }
                .padding(.horizontal, TendrilSpacing.lg)
                .padding(.bottom, TendrilSpacing.sm)
            }
        }
        .frame(minHeight: 120, idealHeight: 140, maxHeight: 180)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Garden: \(stage.title). \(stage.subtitle). Today's progress: \(Int(todayProgress * 100)) percent")
    }

    // MARK: - Full Garden

    private var fullGarden: some View {
        Button {
            FeedbackManager.shared.cardPress()
            showFullscreenGarden = true
        } label: {
            ZStack {
                AmbientSkyBackground(stage: stage)
                GroundLayer(stage: stage)

                // Flourishing halo — pulses when fully bloomed.
                if stage == .flourishing {
                    FlourishingGlowLayer(reduceMotion: reduceMotion)
                }

                // Floating particles
                if !reduceMotion {
                    GardenParticleCanvas(stage: stage)
                }

                // Occasional drifting petal / firefly
                if !reduceMotion {
                    FloatingPetalLayer(stage: stage)
                }

                gardenContent

                // Growth stage label
                VStack {
                    HStack {
                        Spacer()
                        GardenStageLabel(stage: stage)
                            .padding(TendrilSpacing.md)
                    }
                    Spacer()
                }

                // Stats overlay at bottom
                VStack {
                    Spacer()
                    gardenStatsOverlay
                }
            }
            .frame(height: gardenHeight)
        }
        .buttonStyle(CardPressButtonStyle())
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 16, x: 0, y: 8)
        .fullScreenCover(isPresented: $showFullscreenGarden) {
            FullscreenGardenView(
                habits: habits,
                stage: stage,
                todayProgress: todayProgress,
                currentStreak: currentStreak
            )
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Garden view: \(stage.title). \(stage.subtitle). Tap for details.")
        .accessibilityHint("Opens fullscreen garden view")
    }

    private var gardenHeight: CGFloat {
        // Adaptive height: scales with size class rather than UIScreen.main
        // so iPad Split View and Stage Manager report the correct window size.
        sizeClass == .regular ? 420 : 340
    }

    // MARK: - Stats Overlay (glass badge)

    private var gardenStatsOverlay: some View {
        HStack(spacing: TendrilSpacing.lg) {
            // Streak badge
            HStack(spacing: 6) {
                Image(systemName: "flame.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .accessibilityHidden(true)
                Text("\(currentStreak)")
                    .font(.callout.weight(.bold))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
            }

            // Divider
            Capsule()
                .fill(.white.opacity(0.3))
                .frame(width: 1, height: 16)

            // Completion badge
            HStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)
                Text("\(Int(todayProgress * 100))%")
                    .font(.callout.weight(.bold))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
            }
        }
        .padding(.horizontal, TendrilSpacing.lg)
        .padding(.vertical, TendrilSpacing.sm)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
        )
        .padding(.bottom, TendrilSpacing.lg)
    }

    // MARK: - Full Garden Wide (iPad)

    private var fullGardenWide: some View {
        HStack(spacing: 0) {
            ZStack {
                AmbientSkyBackground(stage: stage)
                GroundLayer(stage: stage)
                if stage == .flourishing {
                    FlourishingGlowLayer(reduceMotion: reduceMotion)
                }
                if !reduceMotion {
                    GardenParticleCanvas(stage: stage)
                }
                if !reduceMotion {
                    FloatingPetalLayer(stage: stage)
                }
                gardenContent
            }
            .frame(maxWidth: .infinity)

            VStack(spacing: 16) {
                GardenStageLabel(stage: stage)

                VStack(spacing: 4) {
                    Text(stage.title)
                        .font(TendrilFont.headline())
                        .foregroundStyle(.white)
                    Text(stage.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.8))
                }

                ZStack {
                    Circle()
                        .strokeBorder(.white.opacity(0.3), lineWidth: 3)
                    Circle()
                        .trim(from: 0, to: todayProgress)
                        .stroke(.white, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .shadow(color: .white.opacity(0.3), radius: 2, x: 0, y: 0)
                    Text("\(Int(todayProgress * 100))%")
                        .font(.callout.weight(.bold))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())
                }
                .frame(width: fullRingSize, height: fullRingSize)
                .accessibilityHidden(true)
            }
            .padding()
            .frame(minWidth: 180, idealWidth: 220, maxWidth: 280)
            .background(.ultraThinMaterial)
        }
        .frame(minHeight: 300, idealHeight: 340, maxHeight: 420)
        .background(
            ZStack {
                AmbientSkyBackground(stage: stage)
                GroundLayer(stage: stage)
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.12), radius: 16, x: 0, y: 8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Garden view: \(stage.title). \(stage.subtitle). Progress: \(Int(todayProgress * 100)) percent")
    }

    // MARK: - Garden Content

    private var gardenContent: some View {
        ZStack {
            // Stones (always present) — static, no sway
            GardenStone(width: 25, height: 15)
                .offset(x: -50, y: 20)
            GardenStone(width: 18, height: 10)
                .offset(x: 60, y: 30)

            if stage.rawValue >= GardenStage.sprouting.rawValue {
                GardenStone(width: 30, height: 18)
                    .offset(x: 10, y: 35)
            }

            // Living plants — driven by TimelineView for ambient wind sway
            SwayingPlants(stage: stage, reduceMotion: reduceMotion)

            // Bloom particles
            if showBloom {
                ForEach(0 ..< 6, id: \.self) { i in
                    BloomParticle(color: [.green, .yellow, .orange, .pink, .mint, .cyan][i])
                        .id(bloomID)
                }
            }
        }
        .animation(reduceMotion ? .none : TendrilSpring.gentle, value: stage)
    }

    // MARK: - Bloom Trigger

    func triggerBloom() -> GardenView {
        var view = self
        view._showBloom = State(initialValue: true)
        view._bloomID = State(initialValue: UUID())
        return view
    }
}

// MARK: - Ambient Sky Background (Day/Night Cycle)

struct AmbientSkyBackground: View {
    let stage: GardenStage

    private var hour: Int {
        Calendar.current.component(.hour, from: Date())
    }

    private var isDaytime: Bool {
        hour >= 6 && hour < 19
    }

    private var isSunrise: Bool {
        hour >= 5 && hour < 8
    }

    private var isSunset: Bool {
        hour >= 17 && hour < 20
    }

    private var skyGradientColors: [Color] {
        if isSunrise {
            [
                Color(red: 0.95, green: 0.70, blue: 0.50),
                Color(red: 0.80, green: 0.85, blue: 0.92),
                Color(red: 0.65, green: 0.78, blue: 0.90),
            ]
        } else if isSunset {
            [
                Color(red: 0.90, green: 0.55, blue: 0.40),
                Color(red: 0.85, green: 0.65, blue: 0.55),
                Color(red: 0.50, green: 0.55, blue: 0.70),
            ]
        } else if isDaytime {
            switch stage {
            case .barren:
                [Color(red: 0.75, green: 0.82, blue: 0.92), Color(red: 0.88, green: 0.92, blue: 0.96)]
            case .sprouting:
                [Color(red: 0.60, green: 0.78, blue: 0.92), Color(red: 0.82, green: 0.91, blue: 0.96)]
            case .growing:
                [Color(red: 0.48, green: 0.72, blue: 0.92), Color(red: 0.75, green: 0.88, blue: 0.96)]
            case .flourishing:
                [Color(red: 0.40, green: 0.68, blue: 0.92), Color(red: 0.70, green: 0.85, blue: 0.96)]
            }
        } else {
            // Night
            [
                Color(red: 0.08, green: 0.10, blue: 0.20),
                Color(red: 0.12, green: 0.15, blue: 0.28),
                Color(red: 0.18, green: 0.22, blue: 0.35),
            ]
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: skyGradientColors,
                startPoint: .top,
                endPoint: .bottom
            )

            // Subtle ambient orb — warm sun-like glow during day, cool moonlight at night
            if isDaytime {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.white.opacity(0.15), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 120
                        )
                    )
                    .frame(width: 240, height: 240)
                    .offset(x: 60, y: -50)
            } else {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(red: 0.6, green: 0.7, blue: 0.9).opacity(0.12), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)
                    .offset(x: 50, y: -40)
            }
        }
        .accessibilityHidden(true)
    }
}

// MARK: - Garden Particle Canvas (Floating Leaves & Light)

struct GardenParticleCanvas: View {
    let stage: GardenStage

    @State private var phase: Double = 0

    private var particleCount: Int {
        switch stage {
        case .barren: 3
        case .sprouting: 5
        case .growing: 8
        case .flourishing: 12
        }
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: false)) { timeline in
            Canvas { context, size in
                let time = timeline.date.timeIntervalSinceReferenceDate

                for i in 0 ..< particleCount {
                    let seed = Double(i) * 137.508 // Golden angle
                    let speed = 0.3 + (seed.truncatingRemainder(dividingBy: 0.5))
                    let t = (time * speed + seed).truncatingRemainder(dividingBy: 20.0) / 20.0

                    let x = size.width * (0.1 + 0.8 * CGFloat((seed / 10.0).truncatingRemainder(dividingBy: 1.0)))
                        + CGFloat(sin(time * 0.5 + seed)) * 12
                    let y = size.height * CGFloat(1.0 - t)

                    let opacity = min(1.0, t * 4) * max(0.0, 1.0 - (t - 0.7) / 0.3) * 0.6
                    let particleSize: CGFloat = (i % 3 == 0) ? 4 : 2.5

                    let color: Color = (i % 3 == 0)
                        ? .white
                        : (i % 3 == 1)
                        ? Color(red: 0.6, green: 0.85, blue: 0.5)
                        : Color(red: 0.95, green: 0.90, blue: 0.55)

                    context.opacity = opacity
                    let rect = CGRect(
                        x: x - particleSize / 2,
                        y: y - particleSize / 2,
                        width: particleSize,
                        height: particleSize
                    )
                    context.fill(
                        Path(ellipseIn: rect),
                        with: .color(color)
                    )
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

// MARK: - Garden Stage Label

struct GardenStageLabel: View {
    let stage: GardenStage

    private var stageProgressText: String {
        switch stage {
        case .barren: "Seed"
        case .sprouting: "Sprout"
        case .growing: "Sapling"
        case .flourishing: "Flourishing"
        }
    }

    private var stageEmoji: String {
        switch stage {
        case .barren: "🌱"
        case .sprouting: "🌿"
        case .growing: "🌳"
        case .flourishing: "🌸"
        }
    }

    var body: some View {
        HStack(spacing: 4) {
            Text(stageEmoji)
                .font(.caption2)
            Text(stageProgressText)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        )
        .accessibilityLabel("Growth stage: \(stageProgressText)")
    }
}

// MARK: - Fullscreen Garden View

struct FullscreenGardenView: View {
    let habits: [Habit]
    let stage: GardenStage
    let todayProgress: Double
    let currentStreak: Int
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scrollOffset: CGFloat = 0

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ZStack {
                    // Full background
                    AmbientSkyBackground(stage: stage)
                        .ignoresSafeArea()

                    VStack(spacing: 0) {
                        // Garden takes majority of screen (50% of available height)
                        ZStack {
                            GroundLayer(stage: stage)

                            if !reduceMotion {
                                GardenParticleCanvas(stage: stage)
                            }

                            // Plants with subtle parallax
                            gardenContentFullscreen
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: proxy.size.height * 0.50)

                        // Details section
                        VStack(spacing: TendrilSpacing.xl) {
                            // Stage progress
                            VStack(spacing: TendrilSpacing.sm) {
                                Text(stage.title)
                                    .font(TendrilFont.title(.bold))
                                    .foregroundStyle(.white)
                                Text(stage.subtitle)
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.7))
                            }
                            .animatedAppear(delay: 0.1)

                            // Growth stages timeline
                            growthTimeline
                                .animatedAppear(delay: 0.15)

                            // Stats row — adapts to VStack under accessibility Dynamic Type
                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: TendrilSpacing.xl) { statPills }
                                VStack(spacing: TendrilSpacing.md) { statPills }
                            }
                            .animatedAppear(delay: 0.2)
                        }
                        .padding(.top, TendrilSpacing.xl)
                        .padding(.horizontal, TendrilSpacing.xl)

                        Spacer()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        FeedbackManager.shared.buttonTap()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .symbolRenderingMode(.hierarchical)
                            .foregroundStyle(.white.opacity(0.7))
                    }
                    .accessibilityLabel("Close garden view")
                }
            }
        }
    }

    private var gardenContentFullscreen: some View {
        ZStack {
            GardenStone(width: 30, height: 18)
                .offset(x: -60, y: 25)
            GardenStone(width: 22, height: 12)
                .offset(x: 70, y: 35)
            GardenStone(width: 35, height: 20)
                .offset(x: 10, y: 40)

            switch stage {
            case .barren:
                GardenPlant(stage: .barren, variety: 0)
                    .offset(x: -25, y: 15)
                GardenPlant(stage: .barren, variety: 1)
                    .offset(x: 35, y: 20)

            case .sprouting:
                GardenPlant(stage: .sprouting, variety: 0)
                    .scaleEffect(1.2)
                    .offset(x: -35, y: 5)
                GardenPlant(stage: .sprouting, variety: 1)
                    .scaleEffect(1.2)
                    .offset(x: 25, y: 10)
                GardenPlant(stage: .barren, variety: 2)
                    .offset(x: 55, y: 22)

            case .growing:
                GardenPlant(stage: .growing, variety: 0)
                    .scaleEffect(1.3)
                    .offset(x: -50, y: 0)
                GardenPlant(stage: .growing, variety: 1)
                    .scaleEffect(1.3)
                    .offset(x: 30, y: 5)
                GardenPlant(stage: .sprouting, variety: 2)
                    .scaleEffect(1.1)
                    .offset(x: -10, y: 18)
                GardenPlant(stage: .sprouting, variety: 0)
                    .offset(x: 65, y: 14)

            case .flourishing:
                GardenTree()
                    .scaleEffect(1.3)
                    .offset(x: 0, y: -20)
                GardenPlant(stage: .flourishing, variety: 0)
                    .scaleEffect(1.2)
                    .offset(x: -55, y: 5)
                GardenPlant(stage: .flourishing, variety: 1)
                    .scaleEffect(1.2)
                    .offset(x: 50, y: 2)
                GardenPlant(stage: .growing, variety: 2)
                    .offset(x: -25, y: 22)
                GardenPlant(stage: .growing, variety: 0)
                    .offset(x: 70, y: 18)
            }
        }
    }

    private var growthTimeline: some View {
        HStack(spacing: 0) {
            ForEach(GardenStage.allCases, id: \.rawValue) { s in
                let isCurrent = s == stage
                let isPast = s.rawValue < stage.rawValue

                VStack(spacing: 4) {
                    Circle()
                        .fill(isPast || isCurrent ? .white : .white.opacity(0.3))
                        .frame(width: isCurrent ? 12 : 8, height: isCurrent ? 12 : 8)
                        .shadow(color: isCurrent ? .white.opacity(0.5) : .clear, radius: 4, x: 0, y: 0)

                    Text(stageName(s))
                        .font(.caption2.weight(isCurrent ? .bold : .regular))
                        .foregroundStyle(isCurrent ? .white : .white.opacity(0.5))
                }
                .frame(maxWidth: .infinity)

                if s != GardenStage.allCases.last {
                    Rectangle()
                        .fill(isPast ? .white : .white.opacity(0.2))
                        .frame(height: 2)
                        .frame(maxWidth: .infinity)
                        .offset(y: -10)
                }
            }
        }
    }

    private func stageName(_ s: GardenStage) -> String {
        switch s {
        case .barren: "Seed"
        case .sprouting: "Sprout"
        case .growing: "Sapling"
        case .flourishing: "Tree"
        }
    }

    @ViewBuilder
    private var statPills: some View {
        let progressPercent = Int(todayProgress * 100)
        statPill(icon: "flame.fill", value: "\(currentStreak)", label: "Streak", color: .orange)
        statPill(icon: "checkmark.circle.fill", value: "\(progressPercent)%", label: "Today", color: .green)
        statPill(icon: "leaf.fill", value: "\(habits.count)", label: "Habits", color: .mint)
    }

    private func statPill(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
                .accessibilityHidden(true)
            Text(value)
                .font(.headline.weight(.bold))
                .foregroundStyle(.white)
            Text(label)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.white.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, TendrilSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.1), radius: 6, x: 0, y: 3)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }
}

// MARK: - Parallax Math (file-private, nonisolated)

/// Parallax offset calculators used by `.visualEffect` closures.
///
/// Declared as a file-private enum so the callers are nonisolated and do not
/// leak `@MainActor` state into the Sendable closure. `.visualEffect` runs its
/// body in a nonisolated context — accessing instance methods of a `View`
/// from there would trip Swift 6 data-race diagnostics.
private enum ParallaxMath {
    /// Sky layer — drifts at 30% of scroll (slow, distant-hill feel).
    /// Returns 0 when the view is not inside a vertical `ScrollView`.
    static func sky(proxy: GeometryProxy) -> CGFloat {
        offset(proxy: proxy, factor: 0.30)
    }

    /// Ground layer — drifts at 55% of scroll (mid-depth).
    static func ground(proxy: GeometryProxy) -> CGFloat {
        offset(proxy: proxy, factor: 0.55)
    }

    private static func offset(proxy: GeometryProxy, factor: CGFloat) -> CGFloat {
        guard let scrollBounds = proxy.bounds(of: .scrollView(axis: .vertical)) else {
            return 0
        }
        let minY = proxy.frame(in: .scrollView(axis: .vertical)).minY
            - scrollBounds.minY
        return -minY * factor
    }
}

#Preview("Compact") {
    VStack(spacing: 16) {
        GardenView(habits: [], compact: true)
        GardenView(habits: [], compact: true)
    }
    .padding()
}
