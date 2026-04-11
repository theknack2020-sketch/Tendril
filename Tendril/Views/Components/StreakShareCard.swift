import SwiftUI

struct StreakShareCard: View {
    let habitName: String
    let habitIcon: String
    let streak: Int
    let habitColor: Color

    @ScaledMetric(relativeTo: .largeTitle) private var streakHeroSize: CGFloat = 80
    @ScaledMetric(relativeTo: .title) private var iconHeroSize: CGFloat = 32

    var body: some View {
        ZStack {
            // Multi-color gradient background (sage → forest)
            LinearGradient(
                colors: [
                    Color(red: 0.45, green: 0.63, blue: 0.44),
                    Color(red: 0.35, green: 0.52, blue: 0.38),
                    Color(red: 0.25, green: 0.42, blue: 0.28),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Ambient orb glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [habitColor.opacity(0.25), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 120
                    )
                )
                .frame(width: 240, height: 240)
                .offset(x: 40, y: -30)

            // Glass card inner content
            VStack(spacing: 0) {
                // Top: App branding
                HStack {
                    Image(systemName: "leaf.fill")
                        .foregroundStyle(.white.opacity(0.7))
                        .accessibilityHidden(true)
                    Text("Tendril")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.7))
                    Spacer()

                    // Date pill
                    Text(Date.now.formatted(.dateTime.month(.abbreviated).day()))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.5))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(.white.opacity(0.1)))
                }
                .padding(.bottom, TendrilSpacing.xl)

                Spacer()

                // Center: Streak showcase
                VStack(spacing: 12) {
                    // Habit icon with glow
                    ZStack {
                        Circle()
                            .fill(.white.opacity(0.08))
                            .frame(width: 64, height: 64)
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [.white.opacity(0.12), .clear],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 40
                                )
                            )
                            .frame(width: 80, height: 80)
                        Image(systemName: habitIcon)
                            .font(.system(size: iconHeroSize))
                            .foregroundStyle(.white)
                            .shadow(color: .white.opacity(0.4), radius: 10, x: 0, y: 0)
                    }
                    .accessibilityHidden(true)

                    // Big streak number
                    Text("\(streak)")
                        .font(.system(size: streakHeroSize, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)

                    Text(String(localized: "day_streak"))
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.85))
                        .tracking(1)

                    // Habit name in glass pill
                    Text(habitName)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.white.opacity(0.7))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(.white.opacity(0.1))
                                .overlay(
                                    Capsule()
                                        .strokeBorder(.white.opacity(0.12), lineWidth: 0.5)
                                )
                        )
                }

                Spacer()

                // Bottom: Watermark
                HStack {
                    Spacer()
                    Text(String(localized: "tracked_with_tendril"))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.35))
                }
            }
            .padding(24)
        }
        .frame(width: 300, height: 420)
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [.white.opacity(0.2), .white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: .black.opacity(0.25), radius: 20, x: 0, y: 10)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(streak) day streak for \(habitName), tracked with Tendril")
    }

    @MainActor
    func renderImage() -> UIImage {
        let renderer = ImageRenderer(content: self)
        renderer.scale = 3.0
        return renderer.uiImage ?? UIImage()
    }
}

#Preview {
    StreakShareCard(
        habitName: "Meditate",
        habitIcon: "sun.max",
        streak: 21,
        habitColor: .tendrilGreen
    )
}
