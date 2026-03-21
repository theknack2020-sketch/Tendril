import SwiftUI
import SwiftData

struct GardenView: View {
    let habits: [Habit]
    var compact: Bool = true
    @State private var showBloom = false
    @State private var bloomID = UUID()

    private var stage: GardenStage {
        GardenCalculator.calculateStage(habits: habits)
    }

    private var todayProgress: Double {
        GardenCalculator.todayProgress(habits: habits)
    }

    var body: some View {
        if compact {
            compactGarden
        } else {
            fullGarden
        }
    }

    // MARK: - Compact (Today tab header)

    private var compactGarden: some View {
        ZStack {
            GroundLayer(stage: stage)

            gardenContent
                .scaleEffect(0.6)
                .offset(y: 10)

            // Status overlay
            VStack {
                Spacer()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(stage.title)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                        Text(stage.subtitle)
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.8))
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
                        Text("\(Int(todayProgress * 100))%")
                            .font(.system(size: 9, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 32, height: 32)
                }
                .padding(.horizontal, TendrilSpacing.lg)
                .padding(.bottom, TendrilSpacing.sm)
            }
        }
        .frame(height: 140)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Full Garden

    private var fullGarden: some View {
        ZStack {
            GroundLayer(stage: stage)
            gardenContent
        }
        .frame(height: 300)
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(alignment: .bottom) {
            VStack(spacing: 4) {
                Text(stage.title)
                    .font(TendrilFont.headline())
                    .foregroundStyle(.white)
                Text(stage.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding()
            .frame(maxWidth: .infinity)
            .background(.ultraThinMaterial)
        }
    }

    // MARK: - Garden Content

    @ViewBuilder
    private var gardenContent: some View {
        ZStack {
            // Stones (always present)
            GardenStone(width: 25, height: 15)
                .offset(x: -50, y: 20)
            GardenStone(width: 18, height: 10)
                .offset(x: 60, y: 30)

            if stage.rawValue >= GardenStage.sprouting.rawValue {
                GardenStone(width: 30, height: 18)
                    .offset(x: 10, y: 35)
            }

            // Plants based on stage
            switch stage {
            case .barren:
                // Just seeds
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

            // Bloom particles
            if showBloom {
                ForEach(0..<6, id: \.self) { i in
                    BloomParticle(color: [.green, .yellow, .orange, .pink, .mint, .cyan][i])
                        .id(bloomID)
                }
            }
        }
        .animation(.easeInOut(duration: 0.8), value: stage)
    }

    // MARK: - Bloom Trigger

    func triggerBloom() -> GardenView {
        var view = self
        view._showBloom = State(initialValue: true)
        view._bloomID = State(initialValue: UUID())
        return view
    }
}

#Preview("Compact") {
    VStack(spacing: 16) {
        GardenView(habits: [], compact: true)
        GardenView(habits: [], compact: true)
    }
    .padding()
}
