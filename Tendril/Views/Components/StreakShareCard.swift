import SwiftUI

struct StreakShareCard: View {
    let habitName: String
    let habitIcon: String
    let streak: Int
    let habitColor: Color

    var body: some View {
        VStack(spacing: 16) {
            // Top: App branding
            HStack {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(.white.opacity(0.8))
                Text("Tendril")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
            }

            Spacer()

            // Center: Streak number
            VStack(spacing: 8) {
                Image(systemName: habitIcon)
                    .font(.system(size: 36))
                    .foregroundStyle(.white)

                Text("\(streak)")
                    .font(.system(size: 72, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)

                Text(String(localized: "day_streak"))
                    .font(.system(size: 18, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.9))

                Text(habitName)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
            }

            Spacer()

            // Bottom: Footer
            Text(String(localized: "tracked_with_tendril"))
                .font(.system(size: 12, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(24)
        .frame(width: 300, height: 400)
        .background(
            LinearGradient(
                colors: [habitColor, habitColor.opacity(0.7)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: 24))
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
