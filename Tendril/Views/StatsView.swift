import Charts
import SwiftData
import SwiftUI
import TipKit

struct StatsView: View {
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.position)
    private var habits: [Habit]

    @State private var showingWeeklyReview = false
    @State private var showingPaywall = false
    @State private var showingYearInReview = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    private let subscriptions = SubscriptionManager.shared
    private let weeklyReviewTip = WeeklyReviewTip()

    // Dynamic Type-aware sizes for per-habit progress ring and locked-chart badge
    @ScaledMetric(relativeTo: .title3) private var perHabitRingSize: CGFloat = 32
    @ScaledMetric(relativeTo: .title2) private var lockedIconCircleSize: CGFloat = 56

    /// True once the user has a week of habit completion history — the
    /// threshold at which the Weekly Review summary becomes meaningful.
    private var hasEnoughHistoryForWeeklyReview: Bool {
        guard let earliest = habits
            .flatMap(\.completions)
            .map(\.date)
            .min()
        else { return false }
        return Date().timeIntervalSince(earliest) >= 7 * 86400
    }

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

    /// The Year-in-Review card is only surfaced in a ~2-week window at the
    /// end of December and the very start of January — mirroring the
    /// "Wrapped"-style annual recap convention.
    private var isYearInReviewWindow: Bool {
        let now = Date()
        let calendar = Calendar.current
        let components = calendar.dateComponents([.month, .day], from: now)
        guard let month = components.month, let day = components.day else { return false }
        if month == 12, day >= 20 { return true }
        if month == 1, day <= 5 { return true }
        return false
    }

    private var yearInReviewYear: Int {
        Calendar.current.component(.year, from: .now)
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
                    .accessibilityLabel("No stats available yet")
                    .accessibilityHint("Add and track habits to see statistics here")
                } else {
                    ScrollView {
                        VStack(spacing: 20) {
                            if isYearInReviewWindow {
                                yearInReviewButton
                                    .animatedAppear(delay: 0)
                            }
                            overallStatsSection
                                .animatedAppear(delay: isYearInReviewWindow ? 0.05 : 0)
                            weeklyReviewButton
                                .animatedAppear(delay: 0.1)
                            chartsSection
                                .animatedAppear(delay: 0.15)
                            heatmapSection
                                .animatedAppear(delay: 0.2)
                            achievementsSection
                                .animatedAppear(delay: 0.25)
                            perHabitSection
                                .animatedAppear(delay: 0.3)
                        }
                        .padding()
                    }
                    .fullScreenCover(isPresented: $showingWeeklyReview) {
                        WeeklyReviewView(habits: habits)
                    }
                    .fullScreenCover(isPresented: $showingPaywall) {
                        PaywallView()
                    }
                    .fullScreenCover(isPresented: $showingYearInReview) {
                        YearInReviewView()
                            .presentationDragIndicator(.hidden)
                    }
                    .onChange(of: showingWeeklyReview) { _, showing in
                        if showing { FeedbackManager.shared.sheetPresent() }
                    }
                    .onChange(of: showingPaywall) { _, showing in
                        if showing { FeedbackManager.shared.sheetPresent() }
                    }
                    .onChange(of: showingYearInReview) { _, showing in
                        if showing { FeedbackManager.shared.sheetPresent() }
                    }
                    .onAppear {
                        // Unlock the Weekly Review tip only after the user has
                        // accumulated at least a week of completion history.
                        if hasEnoughHistoryForWeeklyReview {
                            WeeklyReviewTip.weeklyReviewEligible = true
                        }
                    }
                }
            }
            .navigationTitle(String(localized: "stats"))
        }
    }

    // MARK: - Overall Stats

    private var overallStatsSection: some View {
        // On iPad regular width, lay the 4 stat cards out in a single row so
        // wide windows don't waste horizontal space. On iPhone stay 2x2.
        let columnCount = horizontalSizeClass == .regular ? 4 : 2
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: 12),
            count: columnCount
        )
        return LazyVGrid(columns: columns, spacing: 12) {
            PremiumStatCard(
                title: "Consistency",
                value: "\(Int(overallConsistency * 100))%",
                icon: "chart.line.uptrend.xyaxis",
                color: .green
            )
            PremiumStatCard(
                title: "Current Best",
                value: "\(bestCurrentStreak)d",
                icon: "flame.fill",
                color: .orange
            )
            PremiumStatCard(
                title: "Longest Ever",
                value: "\(bestLongestStreak)d",
                icon: "trophy.fill",
                color: .yellow
            )
            PremiumStatCard(
                title: "Total Check-ins",
                value: "\(totalCompletions)",
                icon: "checkmark.circle.fill",
                color: .blue
            )
        }
    }

    // MARK: - Year in Review Button

    /// Seasonal entry point for the Year-in-Review recap. Only rendered
    /// during `isYearInReviewWindow` and sits above the weekly review card
    /// to draw attention to the once-a-year experience.
    private var yearInReviewButton: some View {
        Button {
            FeedbackManager.shared.cardPress()
            showingYearInReview = true
        } label: {
            HStack(spacing: TendrilSpacing.md) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.pink.opacity(0.9), .orange.opacity(0.9)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 44, height: 44)
                    Image(systemName: "sparkles")
                        .font(.title3.weight(.bold))
                        .foregroundStyle(.white)
                        .symbolEffect(.pulse, options: reduceMotion ? .nonRepeating : .repeating)
                        .accessibilityHidden(true)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Your \(yearInReviewYear) in Tendril")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("See your year of habits")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.85))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white.opacity(0.9))
                    .accessibilityHidden(true)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.90, green: 0.40, blue: 0.55),
                                Color(red: 0.55, green: 0.25, blue: 0.75),
                                Color(red: 0.25, green: 0.35, blue: 0.75),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .purple.opacity(0.25), radius: 12, x: 0, y: 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(.white.opacity(0.18), lineWidth: 0.5)
            )
        }
        .buttonStyle(CardPressButtonStyle())
        .accessibilityLabel("Your \(yearInReviewYear) in Tendril")
        .accessibilityHint("Opens your year in review, a recap of your habits this year")
    }

    // MARK: - Weekly Review Button

    private var weeklyReviewButton: some View {
        Button {
            FeedbackManager.shared.cardPress()
            if subscriptions.isPremium {
                showingWeeklyReview = true
            } else {
                showingPaywall = true
            }
        } label: {
            HStack {
                Image(systemName: "sparkles")
                    .font(.title2)
                    .foregroundStyle(.yellow)
                    .symbolEffect(.pulse, options: .repeating)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Weekly Review")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text("See how your week went")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if !subscriptions.isPremium {
                    Image(systemName: "lock.fill")
                        .font(.caption)
                        .foregroundStyle(.orange)
                        .accessibilityLabel("Premium feature")
                } else {
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
            }
            .tendrilCard()
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(TendrilGradient.weeklyReviewHero)
                    .allowsHitTesting(false)
            )
        }
        .buttonStyle(CardPressButtonStyle())
        .popoverTip(weeklyReviewTip)
        .accessibilityLabel(subscriptions.isPremium ? "Weekly Review" : "Weekly Review — Premium feature")
        .accessibilityHint(subscriptions.isPremium ? "Opens a summary of your weekly progress" : "Tap to unlock with Premium")
    }

    // MARK: - Charts Section (Pro-Only)

    private var chartsSection: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.md) {
            // Section header with accent bar
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(
                        LinearGradient(
                            colors: [.green, Color.tendrilGreen.opacity(0.5)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 3, height: 16)

                Image(systemName: "chart.xyaxis.line")
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)
                Text("Charts & Insights")
                    .font(TendrilFont.headline())
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                if !subscriptions.isPremium {
                    proLabel
                }
            }

            if subscriptions.isPremium {
                completionBarChart
                    .padding(.top, TendrilSpacing.sm)
                streakTimelineChart
                    .padding(.top, TendrilSpacing.lg)
            } else {
                lockedChartsOverlay
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.3 : 0.08), radius: 10, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.green.opacity(0.1), lineWidth: 0.5)
        )
    }

    // MARK: - Completion Bar Chart

    private var completionBarChart: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.sm) {
            Text("7-Day Completion")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)

            Chart(last7DaysData, id: \.date) { entry in
                BarMark(
                    x: .value("Day", entry.date, unit: .day),
                    y: .value("Rate", entry.rate)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.tendrilGreen, Color.tendrilGreen.opacity(0.4)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(5)
                .annotation(position: .top, spacing: 2) {
                    if entry.rate > 0 {
                        Text("\(Int(entry.rate * 100))%")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .day)) { _ in
                    AxisValueLabel(format: .dateTime.weekday(.narrow))
                        .font(.caption2)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: [0, 0.5, 1.0]) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                        .foregroundStyle(Color(.systemGray4))
                    AxisValueLabel {
                        if let v = value.as(Double.self) {
                            Text("\(Int(v * 100))%")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .chartYScale(domain: 0 ... 1)
            .frame(height: 160)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(.ultraThinMaterial)
            )
            .accessibilityLabel("7-day completion rate chart")
        }
    }

    // MARK: - Streak Timeline Chart

    private var streakTimelineChart: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.sm) {
            Text("Streak Timeline")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .accessibilityAddTraits(.isHeader)

            if streakTimelineData.isEmpty {
                Text("Complete habits to see your streak timeline.")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, TendrilSpacing.xl)
            } else {
                Chart(streakTimelineData, id: \.date) { entry in
                    LineMark(
                        x: .value("Day", entry.date, unit: .day),
                        y: .value("Streak", entry.streak)
                    )
                    .foregroundStyle(Color.orange.gradient)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    .interpolationMethod(.catmullRom)

                    AreaMark(
                        x: .value("Day", entry.date, unit: .day),
                        y: .value("Streak", entry.streak)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.orange.opacity(0.25), Color.orange.opacity(0.02)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 2)) { _ in
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                            .font(.caption2)
                    }
                }
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                            .foregroundStyle(Color(.systemGray4))
                        AxisValueLabel {
                            if let v = value.as(Int.self) {
                                Text("\(v)d")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .frame(height: 140)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(.ultraThinMaterial)
                )
                .accessibilityLabel("Streak timeline chart showing your best habit's streak over the last 14 days")
            }
        }
    }

    // MARK: - Locked Charts Overlay

    private var lockedChartsOverlay: some View {
        Button {
            FeedbackManager.shared.cardPress()
            showingPaywall = true
        } label: {
            ZStack {
                // Placeholder chart preview (blurred)
                VStack(spacing: TendrilSpacing.md) {
                    placeholderBarChart
                    placeholderLineChart
                }
                .blur(radius: 8)
                .allowsHitTesting(false)

                // Lock overlay
                VStack(spacing: TendrilSpacing.sm) {
                    ZStack {
                        Circle()
                            .fill(.orange.opacity(0.12))
                            .frame(width: lockedIconCircleSize, height: lockedIconCircleSize)

                        Image(systemName: "lock.fill")
                            .font(.title2)
                            .foregroundStyle(.orange)
                            .shadow(color: .orange.opacity(0.3), radius: 8, x: 0, y: 4)
                            .accessibilityHidden(true)
                    }

                    Text("Unlock Advanced Charts")
                        .font(.subheadline.weight(.semibold))

                    Text("Detailed insights with Premium")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, TendrilSpacing.xl)
                .padding(.horizontal, TendrilSpacing.xxl)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
                )
            }
        }
        .buttonStyle(CardPressButtonStyle())
        .accessibilityLabel("Advanced Charts — Premium feature. Tap to unlock.")
    }

    private var placeholderBarChart: some View {
        HStack(alignment: .bottom, spacing: 6) {
            ForEach(0 ..< 7, id: \.self) { i in
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.tendrilGreen.opacity(0.4))
                    .frame(height: CGFloat([35, 50, 28, 60, 45, 55, 40][i]))
            }
        }
        .frame(height: 70)
        .padding(.horizontal, TendrilSpacing.sm)
    }

    private var placeholderLineChart: some View {
        GeometryReader { geo in
            let points: [CGFloat] = [0.3, 0.5, 0.4, 0.7, 0.6, 0.8, 0.75]
            Path { path in
                for (i, p) in points.enumerated() {
                    let x = geo.size.width * CGFloat(i) / CGFloat(points.count - 1)
                    let y = geo.size.height * (1 - p)
                    if i == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(Color.orange.opacity(0.5), lineWidth: 2)
        }
        .frame(height: 50)
        .padding(.horizontal, TendrilSpacing.sm)
    }

    // MARK: - Pro Label

    private var proLabel: some View {
        Text("PRO")
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                LinearGradient(
                    colors: [.orange, .yellow],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundStyle(.white)
            .clipShape(Capsule())
            .accessibilityLabel("Premium feature")
    }

    // MARK: - Achievements

    private var achievementsSection: some View {
        AchievementsSection(habits: habits)
            .tendrilCard()
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Achievements section")
    }

    // MARK: - Heatmap

    private var heatmapSection: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.sm) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(
                        LinearGradient(
                            colors: [.green, Color.tendrilGreen.opacity(0.5)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 3, height: 16)

                Text("Activity")
                    .font(TendrilFont.headline())
                    .accessibilityAddTraits(.isHeader)
            }

            CalendarHeatmapView(habits: habits)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(colorScheme == .dark ? 0.25 : 0.06), radius: 8, x: 0, y: 4)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(.green.opacity(0.08), lineWidth: 0.5)
                )
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Activity heatmap")
    }

    // MARK: - Per-Habit Stats

    private var perHabitSection: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.sm) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.5)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 3, height: 16)

                Text("Per Habit")
                    .font(TendrilFont.headline())
                    .accessibilityAddTraits(.isHeader)
            }

            ForEach(Array(habits.enumerated()), id: \.element.id) { index, habit in
                HStack(spacing: 12) {
                    Image(systemName: habit.icon)
                        .font(.title3)
                        .foregroundStyle(HabitColor.from(habit.color).color)
                        .frame(minWidth: 28, alignment: .center)
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(habit.name)
                            .font(.subheadline.weight(.medium))
                        HStack(spacing: 4) {
                            Text("\(Int(habit.consistency * 100))%")
                                .font(.footnote.weight(.semibold).monospacedDigit())
                                .contentTransition(.numericText())
                            Text("·")
                            Text("🔥")
                            Text("\(habit.currentStreak)d streak")
                                .font(.footnote.monospacedDigit())
                                .contentTransition(.numericText())
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }

                    Spacer()

                    ZStack {
                        Circle()
                            .strokeBorder(Color(.systemGray5), lineWidth: 3)
                        Circle()
                            .trim(from: 0, to: habit.consistency)
                            .stroke(HabitColor.from(habit.color).color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }
                    .frame(width: perHabitRingSize, height: perHabitRingSize)
                    .accessibilityHidden(true)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .shadow(color: HabitColor.from(habit.color).color.opacity(0.1), radius: 6, x: 0, y: 3)
                        .shadow(color: .black.opacity(colorScheme == .dark ? 0.2 : 0.04), radius: 4, x: 0, y: 2)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(TendrilGradient.cardOverlay(HabitColor.from(habit.color).color))
                        .allowsHitTesting(false)
                )
                .animatedAppear(delay: 0.35 + Double(index) * 0.05)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(habit.name), \(Int(habit.consistency * 100)) percent consistency, \(habit.currentStreak) day streak")
            }
        }
    }

    // MARK: - Chart Data

    private var last7DaysData: [DayCompletionEntry] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return (0 ..< 7).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let completed = habits.count(where: { $0.isCompletedOn(day) })
            let rate = habits.isEmpty ? 0.0 : Double(completed) / Double(habits.count)
            return DayCompletionEntry(date: day, rate: rate)
        }
    }

    private var streakTimelineData: [StreakEntry] {
        guard let bestHabit = habits.max(by: { $0.currentStreak < $1.currentStreak }) else { return [] }
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        return (0 ..< 14).reversed().compactMap { offset in
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let streakAtDay = computeStreakUpTo(day, for: bestHabit)
            return StreakEntry(date: day, streak: streakAtDay)
        }
    }

    private func computeStreakUpTo(_ date: Date, for habit: Habit) -> Int {
        let calendar = Calendar.current
        var streak = 0
        var current = calendar.startOfDay(for: date)
        while habit.isCompletedOn(current) {
            streak += 1
            guard let prev = calendar.date(byAdding: .day, value: -1, to: current) else { break }
            current = prev
        }
        return streak
    }
}

// MARK: - Chart Data Models

struct DayCompletionEntry {
    let date: Date
    let rate: Double
}

struct StreakEntry {
    let date: Date
    let streak: Int
}

// MARK: - Premium Stat Card

struct PremiumStatCard: View {
    @Environment(\.colorScheme) var colorScheme
    let title: String
    let value: String
    let icon: String
    let color: Color
    @State private var appeared = false
    @ScaledMetric(relativeTo: .title) private var statsSize: CGFloat = 30

    var body: some View {
        VStack(spacing: TendrilSpacing.sm) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .symbolEffect(.bounce, value: appeared)
                .accessibilityHidden(true)

            Text(value)
                .font(.system(size: statsSize, weight: .bold, design: .rounded).monospacedDigit())
                .contentTransition(.numericText())

            Text(title)
                .font(TendrilFont.caption(.medium))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, TendrilSpacing.lg)
        .padding(.horizontal, TendrilSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: color.opacity(0.15), radius: 10, x: 0, y: 4)
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 4, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(TendrilGradient.cardOverlay(color))
                .allowsHitTesting(false)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(color.opacity(0.1), lineWidth: 0.5)
        )
        .onAppear { appeared = true }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
}

// MARK: - Card Press Button Style

struct CardPressButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? (reduceMotion ? 1 : 0.97) : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(reduceMotion ? .none : TendrilSpring.press, value: configuration.isPressed)
    }
}

#Preview {
    StatsView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
