import SwiftUI

struct AchievementBadgeView: View {
    let achievement: Achievement
    let isEarned: Bool

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(isEarned ? achievement.color.opacity(0.15) : Color(.systemGray5))
                    .frame(width: 56, height: 56)

                Image(systemName: achievement.icon)
                    .font(.title2)
                    .foregroundStyle(isEarned ? achievement.color : .gray.opacity(0.4))
            }

            Text(achievement.title)
                .font(.caption2.weight(.medium))
                .foregroundStyle(isEarned ? .primary : .secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(width: 80)
        .opacity(isEarned ? 1 : 0.5)
    }
}

struct AchievementsSection: View {
    let habits: [Habit]

    private var earnedAchievements: Set<Achievement> {
        Achievement.earned(habits: habits)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.md) {
            HStack {
                Text("Achievements")
                    .font(TendrilFont.headline())
                Spacer()
                Text("\(earnedAchievements.count)/\(Achievement.allCases.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 12) {
                ForEach(Achievement.allCases) { achievement in
                    AchievementBadgeView(
                        achievement: achievement,
                        isEarned: earnedAchievements.contains(achievement)
                    )
                }
            }
        }
    }
}

#Preview {
    AchievementsSection(habits: [])
        .padding()
}
