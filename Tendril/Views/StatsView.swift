import SwiftUI
import SwiftData

struct StatsView: View {
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.position)
    private var habits: [Habit]

    @State private var showingWeeklyReview = false

    private var overallConsistency: Double {
        guard !habits.isEmpty else { return 0 }
        return habits.map(\.consistency).reduce(0, +) / Double(habits.count)
    }

    private var bestCurrentStreak: Int {
        habits.map(\.currentStreak).max() ?? 0
    }

    private var bestLongestStreak: Int {
        habits.map(\.longestStreak).max() ?? 0
    }

    private var totalCompletions: Int {
        habits.reduce(0) { $0 + $1.completions.count }
    }

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    ContentUnavailableView(
                        "No Data Yet",
                        systemImage: "chart.bar",
                        description: Text("Start tracking habits to see your stats.")
                    )
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            overallStatsSection
                            weeklyReviewButton
                            heatmapSection
                            achievementsSection
                            perHabitSection
                        }
                        .padding()
                    }
                    .sheet(isPresented: $showingWeeklyReview) {
                        WeeklyReviewView(habits: habits)
                    }
                }
            }
            .navigationTitle(String(localized: "stats"))
        }
    }

    // MARK: - Overall Stats

    private var overallStatsSection: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(
                title: "Consistency",
                value: "\(Int(overallConsistency * 100))%",
                icon: "chart.line.uptrend.xyaxis",
                color: .green
            )
            StatCard(
                title: "Current Best",
                value: "\(bestCurrentStreak)d",
                icon: "flame.fill",
                color: .orange
            )
            StatCard(
                title: "Longest Ever",
                value: "\(bestLongestStreak)d",
                icon: "trophy.fill",
                color: .yellow
            )
            StatCard(
                title: "Total Check-ins",
                value: "\(totalCompletions)",
                icon: "checkmark.circle.fill",
                color: .blue
            )
        }
    }

    // MARK: - Weekly Review Button

    private var weeklyReviewButton: some View {
        Button {
            showingWeeklyReview = true
        } label: {
            HStack {
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundStyle(.yellow)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Weekly Review")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text("See how your week went")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .tendrilCard()
        }
        .buttonStyle(.plain)
    }

    // MARK: - Achievements

    private var achievementsSection: some View {
        AchievementsSection(habits: habits)
            .tendrilCard()
    }

    // MARK: - Heatmap

    private var heatmapSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Activity")
                .font(.headline)

            CalendarHeatmapView(habits: habits)
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Per-Habit Stats

    private var perHabitSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Per Habit")
                .font(.headline)

            ForEach(habits) { habit in
                HStack(spacing: 12) {
                    Image(systemName: habit.icon)
                        .font(.title3)
                        .foregroundStyle(HabitColor.from(habit.color).color)
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(habit.name)
                            .font(.subheadline.weight(.medium))
                        Text("\(Int(habit.consistency * 100))% · 🔥 \(habit.currentStreak)d streak")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }

                    Spacer()

                    // Mini progress ring
                    ZStack {
                        Circle()
                            .strokeBorder(Color(.systemGray5), lineWidth: 3)
                        Circle()
                            .trim(from: 0, to: habit.consistency)
                            .stroke(HabitColor.from(habit.color).color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                    .frame(width: 32, height: 32)
                }
                .padding()
                .background(Color(.secondarySystemGroupedBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

// MARK: - Stat Card

struct StatCard: View {
    @Environment(\.colorScheme) var colorScheme
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(spacing: TendrilSpacing.sm) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)

            Text(value)
                .font(TendrilFont.stat())

            Text(title)
                .font(TendrilFont.caption(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .tendrilCard()
    }
}

#Preview {
    StatsView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
