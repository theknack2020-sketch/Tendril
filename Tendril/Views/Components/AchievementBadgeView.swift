import SwiftUI

struct AchievementBadgeView: View {
    let achievement: Achievement
    let isEarned: Bool
    @State private var showDetail = false
    @State private var isPulsing = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    // Dynamic Type-aware badge sizes. Circles scale together with text so
    // the badge remains legible at accessibility sizes without breaking the
    // grid layout on smaller iPhones.
    @ScaledMetric(relativeTo: .title2) private var badgeOuterGlowSize: CGFloat = 64
    @ScaledMetric(relativeTo: .title2) private var badgeRingSize: CGFloat = 56
    @ScaledMetric(relativeTo: .title2) private var badgeFillSize: CGFloat = 51
    @ScaledMetric(relativeTo: .caption2) private var badgeLabelWidth: CGFloat = 80

    var body: some View {
        Button {
            FeedbackManager.shared.selection()
            showDetail = true
        } label: {
            VStack(spacing: 6) {
                ZStack {
                    // Outer glow ring for earned badges
                    if isEarned {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [achievement.color.opacity(0.25), achievement.color.opacity(0.0)],
                                    center: .center,
                                    startRadius: 20,
                                    endRadius: 38
                                )
                            )
                            .frame(width: badgeOuterGlowSize, height: badgeOuterGlowSize)
                    }

                    // Gradient border ring
                    Circle()
                        .stroke(
                            isEarned
                                ? AngularGradient(
                                    colors: [achievement.color, achievement.color.opacity(0.6), achievement.color],
                                    center: .center
                                )
                                : AngularGradient(colors: [Color(.systemGray4), Color(.systemGray5)], center: .center),
                            lineWidth: 2.5
                        )
                        .frame(width: badgeRingSize, height: badgeRingSize)

                    // Inner fill
                    Circle()
                        .fill(isEarned ? achievement.color.opacity(0.12) : Color(.systemGray5))
                        .frame(width: badgeFillSize, height: badgeFillSize)

                    // Inner glow highlight
                    if isEarned {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [.white.opacity(0.15), .clear],
                                    center: .init(x: 0.4, y: 0.35),
                                    startRadius: 0,
                                    endRadius: 22
                                )
                            )
                            .frame(width: badgeFillSize, height: badgeFillSize)
                    }

                    // Icon or lock
                    if isEarned {
                        Image(systemName: achievement.icon)
                            .font(.title2)
                            .foregroundStyle(achievement.color)
                            .shadow(color: achievement.color.opacity(0.3), radius: 4, x: 0, y: 2)
                            .symbolEffect(.bounce, value: isEarned)
                            .accessibilityHidden(true)
                    } else {
                        ZStack {
                            Image(systemName: achievement.icon)
                                .font(.title2)
                                .foregroundStyle(.gray.opacity(0.2))
                                .accessibilityHidden(true)

                            Image(systemName: "lock.fill")
                                .font(.caption)
                                .foregroundStyle(.gray.opacity(0.5))
                                .offset(x: 12, y: 12)
                                .accessibilityHidden(true)
                        }
                    }
                }
                // Subtle pulse animation for earned badges
                .scaleEffect(isPulsing && isEarned ? 1.04 : 1.0)
                .onAppear {
                    guard isEarned, !reduceMotion else { return }
                    withAnimation(
                        .easeInOut(duration: 2.0)
                            .repeatForever(autoreverses: true)
                            .delay(Double.random(in: 0 ... 1))
                    ) {
                        isPulsing = true
                    }
                }

                Text(achievement.title)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(isEarned ? .primary : .secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: badgeLabelWidth)
            .opacity(isEarned ? 1 : 0.5)
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showDetail) {
            AchievementDetailSheet(achievement: achievement, isEarned: isEarned)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(achievement.title), \(isEarned ? "earned" : "locked")")
        .accessibilityHint(isEarned ? "Tap for details" : "Complete the requirement to earn this badge")
    }
}

// MARK: - Achievement Detail Sheet

struct AchievementDetailSheet: View {
    let achievement: Achievement
    let isEarned: Bool
    @Environment(\.dismiss) private var dismiss
    @ScaledMetric(relativeTo: .title) private var badgeDetailIconSize: CGFloat = 36
    @ScaledMetric(relativeTo: .largeTitle) private var detailGlowSize: CGFloat = 140
    @ScaledMetric(relativeTo: .largeTitle) private var detailRingSize: CGFloat = 96
    @ScaledMetric(relativeTo: .largeTitle) private var detailFillSize: CGFloat = 90

    var body: some View {
        NavigationStack {
            VStack(spacing: TendrilSpacing.xl) {
                Spacer()

                // Large badge
                ZStack {
                    // Outer glow
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    isEarned ? achievement.color.opacity(0.2) : Color(.systemGray5).opacity(0.3),
                                    .clear,
                                ],
                                center: .center,
                                startRadius: 30,
                                endRadius: 70
                            )
                        )
                        .frame(width: detailGlowSize, height: detailGlowSize)

                    // Border ring
                    Circle()
                        .stroke(
                            isEarned
                                ? AngularGradient(
                                    colors: [achievement.color, achievement.color.opacity(0.5), achievement.color],
                                    center: .center
                                )
                                : AngularGradient(colors: [Color(.systemGray4)], center: .center),
                            lineWidth: 3
                        )
                        .frame(width: detailRingSize, height: detailRingSize)

                    Circle()
                        .fill(isEarned ? achievement.color.opacity(0.12) : Color(.systemGray5))
                        .frame(width: detailFillSize, height: detailFillSize)

                    if isEarned {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [.white.opacity(0.12), .clear],
                                    center: .init(x: 0.4, y: 0.35),
                                    startRadius: 0,
                                    endRadius: 40
                                )
                            )
                            .frame(width: detailFillSize, height: detailFillSize)
                    }

                    Image(systemName: isEarned ? achievement.icon : "lock.fill")
                        .font(.system(size: badgeDetailIconSize))
                        .foregroundStyle(isEarned ? achievement.color : .gray.opacity(0.4))
                        .shadow(color: isEarned ? achievement.color.opacity(0.3) : .clear, radius: 6, x: 0, y: 3)
                        .accessibilityLabel(isEarned ? "Earned: \(achievement.title)" : "Locked achievement")
                }
                .animatedAppear(delay: 0)

                VStack(spacing: TendrilSpacing.sm) {
                    Text(achievement.title)
                        .font(TendrilFont.title(.bold))
                        .multilineTextAlignment(.center)

                    Text(achievement.description)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, TendrilSpacing.xl)

                    if isEarned {
                        Label("Earned", systemImage: "checkmark.circle.fill")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(.green)
                            .padding(.top, TendrilSpacing.sm)
                    }
                }
                .animatedAppear(delay: 0.1)

                Spacer()
                Spacer()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .accessibilityLabel("Close achievement detail")
                }
            }
        }
    }
}

// MARK: - Achievements Section

struct AchievementsSection: View {
    let habits: [Habit]
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var earnedAchievements: Set<Achievement> {
        Achievement.earned(habits: habits)
    }

    /// Adaptive column count: iPad regular width fits 6 across, iPhone keeps
    /// the original 4-badge grid. Using `.adaptive` lets SwiftUI reflow the
    /// grid when Dynamic Type stretches each badge past its ideal width.
    private var adaptiveColumns: [GridItem] {
        let minBadgeWidth: CGFloat = horizontalSizeClass == .regular ? 96 : 72
        return [GridItem(.adaptive(minimum: minBadgeWidth), spacing: 12)]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.md) {
            HStack {
                Text("Achievements")
                    .font(TendrilFont.headline())
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Text("\(earnedAchievements.count)/\(Achievement.allCases.count)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText())
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Achievements: \(earnedAchievements.count) of \(Achievement.allCases.count) earned")

            LazyVGrid(columns: adaptiveColumns, spacing: 12) {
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
