import SwiftData
import SwiftUI

struct WeeklyReviewView: View {
    let habits: [Habit]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.colorScheme) private var colorScheme
    @ScaledMetric(relativeTo: .largeTitle) private var reviewHeroSize: CGFloat = 64
    @ScaledMetric(relativeTo: .title) private var lockedIconSize: CGFloat = 32
    @State private var showingPaywall = false
    private let subscriptions = SubscriptionManager.shared

    private var calendar: Calendar {
        Calendar.current
    }

    private var weekStart: Date {
        let today = calendar.startOfDay(for: .now)
        return calendar.date(byAdding: .day, value: -6, to: today) ?? today
    }

    private var weekDays: [Date] {
        (0 ..< 7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekStart) }
    }

    private var weeklyConsistency: Double {
        guard !habits.isEmpty else { return 0 }
        let total = habits.count * 7
        var completed = 0
        for day in weekDays {
            for habit in habits {
                if habit.isCompletedOn(day) { completed += 1 }
            }
        }
        return Double(completed) / Double(total)
    }

    private var bestDay: (date: Date, count: Int)? {
        weekDays.map { day in
            (day, habits.count(where: { $0.isCompletedOn(day) }))
        }.max(by: { $0.count < $1.count })
    }

    private var bestHabit: Habit? {
        habits.max { a, b in
            weekCompletions(for: a) < weekCompletions(for: b)
        }
    }

    private var longestStreakHabit: Habit? {
        habits.max { a, b in
            a.currentStreak < b.currentStreak
        }
    }

    private func weekCompletions(for habit: Habit) -> Int {
        weekDays.count(where: { habit.isCompletedOn($0) })
    }

    var body: some View {
        NavigationStack {
            Group {
                if subscriptions.isPremium {
                    weeklyReviewContent
                } else {
                    lockedWeeklyReview
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        FeedbackManager.shared.buttonTap()
                        ReviewManager.shared.recordPositiveAction(.weeklyReviewCompleted)
                        dismiss()
                    }
                    .accessibilityLabel("Done")
                    .accessibilityHint("Closes the weekly review")
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .onChange(of: showingPaywall) { _, showing in
                if showing { FeedbackManager.shared.sheetPresent() }
            }
            .onAppear {
                // Invalidates WeeklyReviewTip so it never reappears after
                // the user has opened the review screen at least once. The
                // tip's eligibility parameter stays off for future runs.
                WeeklyReviewTip.weeklyReviewEligible = false
                WeeklyReviewTip().invalidate(reason: .actionPerformed)
            }
        }
    }

    // MARK: - Locked State

    private var lockedWeeklyReview: some View {
        VStack(spacing: TendrilSpacing.xl) {
            Spacer()

            ZStack {
                Circle()
                    .fill(.orange.opacity(0.1))
                    .frame(width: 80, height: 80)

                Image(systemName: "lock.fill")
                    .font(.system(size: lockedIconSize))
                    .foregroundStyle(.orange)
                    .shadow(color: .orange.opacity(0.3), radius: 12, x: 0, y: 4)
                    .symbolEffect(.pulse, options: .repeating)
                    .accessibilityHidden(true)
            }

            Text("Weekly Review is a Premium Feature")
                .font(TendrilFont.title(.bold))
                .multilineTextAlignment(.center)

            Text("Get detailed weekly insights, consistency breakdown, and personalized encouragement.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, TendrilSpacing.xl)

            Button {
                FeedbackManager.shared.cardPress()
                showingPaywall = true
            } label: {
                Text("Unlock Premium")
                    .font(TendrilFont.headline())
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(TendrilGradient.ctaButton)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: Color.tendrilGreen.opacity(0.3), radius: 10, x: 0, y: 4)
            }
            .buttonStyle(PrimaryCTAButtonStyle())
            .padding(.horizontal, TendrilSpacing.xl)
            .accessibilityLabel("Unlock Premium to access Weekly Review")

            Spacer()
        }
        .padding()
        .animatedAppear()
    }

    // MARK: - Full Content

    private var weeklyReviewContent: some View {
        ScrollView {
            if sizeClass == .regular {
                weeklyReviewRegular
            } else {
                weeklyReviewCompact
            }
        }
    }

    // MARK: - Regular Width (iPad 2-column)

    private var weeklyReviewRegular: some View {
        VStack(spacing: TendrilSpacing.xl) {
            weeklyReviewHeader
                .animatedAppear(delay: 0)
            weeklyReviewBigNumber
                .animatedAppear(delay: 0.1)

            // Highlight cards row
            highlightCards
                .animatedAppear(delay: 0.12)

            HStack(alignment: .top, spacing: TendrilSpacing.xl) {
                VStack(spacing: TendrilSpacing.xl) {
                    dailyBreakdownSection
                        .animatedAppear(delay: 0.15)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: TendrilSpacing.xl) {
                    highlightsSection
                        .animatedAppear(delay: 0.15)
                }
                .frame(maxWidth: .infinity)
            }

            progressSummarySection
                .animatedAppear(delay: 0.2)

            encouragementCard
                .animatedAppear(delay: 0.25)
        }
        .padding()
    }

    // MARK: - Compact Width (iPhone)

    private var weeklyReviewCompact: some View {
        VStack(spacing: TendrilSpacing.xl) {
            weeklyReviewHeader
                .animatedAppear(delay: 0)
            weeklyReviewBigNumber
                .animatedAppear(delay: 0.1)
            highlightCards
                .animatedAppear(delay: 0.12)
            dailyBreakdownSection
                .animatedAppear(delay: 0.15)
            progressSummarySection
                .animatedAppear(delay: 0.2)
            highlightsSection
                .animatedAppear(delay: 0.25)
            moodTrendSection
                .animatedAppear(delay: 0.28)
            encouragementCard
                .animatedAppear(delay: 0.3)
        }
        .padding()
    }

    // MARK: - Shared Sections

    private var weeklyReviewHeader: some View {
        VStack(spacing: TendrilSpacing.sm) {
            Image(systemName: "sparkles")
                .font(.largeTitle)
                .foregroundStyle(
                    LinearGradient(
                        colors: [.yellow, .orange],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .yellow.opacity(0.3), radius: 12, x: 0, y: 4)
                .symbolEffect(.pulse, options: .repeating)
                .accessibilityHidden(true)

            Text("Your Week")
                .font(TendrilFont.title(.bold))

            Text(weekDateRange)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .padding(.top, TendrilSpacing.xl)
    }

    private var weeklyReviewBigNumber: some View {
        VStack(spacing: 4) {
            Text("\(Int(weeklyConsistency * 100))%")
                .font(.system(size: reviewHeroSize, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(consistencyColor)
                .contentTransition(.numericText())
                .shadow(color: consistencyColor.opacity(0.2), radius: 8, x: 0, y: 4)

            Text("Weekly Consistency")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Weekly consistency: \(Int(weeklyConsistency * 100)) percent")
    }

    // MARK: - Highlight Cards (Best Habit + Longest Streak)

    private var highlightCards: some View {
        HStack(spacing: TendrilSpacing.md) {
            if let habit = bestHabit {
                reviewHighlightCard(
                    icon: "trophy.fill",
                    iconColor: .orange,
                    title: "Best Habit",
                    value: habit.name,
                    detail: "\(weekCompletions(for: habit))/7 days"
                )
            }

            if let streakHabit = longestStreakHabit, streakHabit.currentStreak > 0 {
                reviewHighlightCard(
                    icon: "flame.fill",
                    iconColor: .red,
                    title: "Longest Streak",
                    value: "\(streakHabit.currentStreak) days",
                    detail: streakHabit.name
                )
            }
        }
    }

    private func reviewHighlightCard(icon: String, iconColor: Color, title: String, value: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.sm) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.callout)
                    .foregroundStyle(iconColor)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            Text(value)
                .font(.body.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Text(detail)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(TendrilSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: iconColor.opacity(0.1), radius: 8, x: 0, y: 3)
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.2 : 0.04), radius: 4, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(iconColor.opacity(0.12), lineWidth: 0.5)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value), \(detail)")
    }

    // MARK: - Daily Breakdown

    private var dailyBreakdownSection: some View {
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
                    .frame(width: 3, height: 14)

                Text("Daily Breakdown")
                    .font(TendrilFont.headline())
                    .accessibilityAddTraits(.isHeader)
            }

            HStack(spacing: 6) {
                ForEach(weekDays, id: \.self) { day in
                    let count = habits.count(where: { $0.isCompletedOn(day) })
                    let ratio = habits.isEmpty ? 0.0 : Double(count) / Double(habits.count)
                    VStack(spacing: 4) {
                        dailyBar(ratio: ratio)
                            .frame(height: 44)
                            .shadow(color: ratio > 0.5 ? .green.opacity(0.15) : .clear, radius: 3, x: 0, y: 2)
                            .overlay {
                                if ratio > 0 {
                                    Text("\(Int(ratio * 100))%")
                                        .font(.caption2.weight(.bold))
                                        .foregroundStyle(.white.opacity(0.8))
                                }
                            }

                        Text(day.formatted(.dateTime.weekday(.narrow)))
                            .font(.caption2.weight(.medium))
                            .foregroundStyle(.secondary)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("\(day.formatted(.dateTime.weekday(.wide))): \(count) of \(habits.count) habits completed")
                }
            }
        }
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

    // MARK: - Progress Summary (Animated Bars)

    private var progressSummarySection: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.md) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(
                        LinearGradient(
                            colors: [.blue, .blue.opacity(0.5)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 3, height: 14)

                Text("Progress Summary")
                    .font(TendrilFont.headline())
                    .accessibilityAddTraits(.isHeader)
            }

            ForEach(habits.prefix(5)) { habit in
                let ratio = Double(weekCompletions(for: habit)) / 7.0
                HStack(spacing: TendrilSpacing.md) {
                    Image(systemName: habit.icon)
                        .font(.callout)
                        .foregroundStyle(HabitColor.from(habit.color).color)
                        .frame(width: 20)
                        .accessibilityHidden(true)

                    Text(habit.name)
                        .font(.footnote.weight(.medium))
                        .lineLimit(1)
                        .frame(width: 80, alignment: .leading)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color(.systemGray5))

                            RoundedRectangle(cornerRadius: 4)
                                .fill(
                                    LinearGradient(
                                        colors: [HabitColor.from(habit.color).color, HabitColor.from(habit.color).color.opacity(0.7)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geo.size.width * ratio)
                                .animation(reduceMotion ? .none : TendrilSpring.gentle, value: ratio)
                        }
                    }
                    .frame(height: 8)

                    Text("\(weekCompletions(for: habit))/7")
                        .font(.footnote.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.secondary)
                        .frame(width: 28, alignment: .trailing)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(habit.name): \(weekCompletions(for: habit)) of 7 days completed")
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.25 : 0.06), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.blue.opacity(0.08), lineWidth: 0.5)
        )
    }

    // MARK: - Highlights

    private var highlightsSection: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.md) {
            HStack(spacing: 8) {
                RoundedRectangle(cornerRadius: 1.5)
                    .fill(
                        LinearGradient(
                            colors: [.yellow, .orange.opacity(0.5)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 3, height: 14)

                Text("Highlights")
                    .font(TendrilFont.headline())
                    .accessibilityAddTraits(.isHeader)
            }

            if let best = bestDay {
                HighlightRow(
                    icon: "star.fill",
                    color: .yellow,
                    title: "Best Day",
                    detail: "\(best.date.formatted(.dateTime.weekday(.wide))) — \(best.count)/\(habits.count) habits"
                )
            }

            if let habit = bestHabit {
                HighlightRow(
                    icon: "trophy.fill",
                    color: .orange,
                    title: "Most Consistent",
                    detail: "\(habit.name) — \(weekCompletions(for: habit))/7 days"
                )
            }

            HighlightRow(
                icon: "checkmark.circle.fill",
                color: .green,
                title: "Total Check-ins",
                detail: "\(weekDays.reduce(0) { sum, day in sum + habits.count(where: { $0.isCompletedOn(day) }) }) this week"
            )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.25 : 0.06), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(TendrilGradient.weeklyReviewHero)
                .allowsHitTesting(false)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(.yellow.opacity(0.1), lineWidth: 0.5)
        )
    }

    // MARK: - Encouragement Card

    private var encouragementCard: some View {
        HStack(spacing: TendrilSpacing.md) {
            Text(encouragementEmoji)
                .font(.title2)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(encouragementTitle)
                    .font(.subheadline.weight(.semibold))
                Text(encouragement)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 6, x: 0, y: 3)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(consistencyColor.opacity(0.1), lineWidth: 0.5)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(encouragementTitle). \(encouragement)")
    }

    // MARK: - Mood Trend

    private var moodTrendSection: some View {
        let moodData = weeklyMoodData
        let hasMoodData = !moodData.isEmpty

        return VStack(alignment: .leading, spacing: TendrilSpacing.md) {
            HStack(spacing: 8) {
                Image(systemName: "face.smiling")
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(Color.tendrilGreen)
                    .accessibilityHidden(true)
                Text("Mood Trend")
                    .font(.subheadline.weight(.bold))
            }

            if hasMoodData {
                // Daily mood dots
                HStack(spacing: 8) {
                    ForEach(weekDays, id: \.self) { day in
                        VStack(spacing: 6) {
                            if let avgMood = averageMood(for: day) {
                                Text(avgMood.emoji)
                                    .font(.title3)
                            } else {
                                Circle()
                                    .fill(Color(.quaternarySystemFill))
                                    .frame(width: 20, height: 20)
                            }
                            Text(dayLabel(day))
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityLabel("\(dayLabel(day)): \(averageMood(for: day)?.label ?? "no mood")")
                    }
                }

                // Average mood
                if let avg = weeklyAverageMood {
                    HStack(spacing: 8) {
                        Text(avg.emoji)
                            .font(.title3)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(String(localized: "Weekly average: \(avg.label)"))
                                .font(.footnote.weight(.semibold))
                            Text(String(localized: "\(moodData.count) mood entries this week"))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.top, 4)
                }
            } else {
                HStack(spacing: 8) {
                    Image(systemName: "face.dashed")
                        .font(.title2)
                        .foregroundStyle(.secondary.opacity(0.5))
                        .accessibilityHidden(true)
                    Text(String(localized: "Complete habits and log your mood to see trends here"))
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(.vertical, 8)
            }
        }
        .padding(TendrilSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(colorScheme == .dark ? 0.2 : 0.04), radius: 4, x: 0, y: 2)
        )
    }

    /// All completions with mood data from this week
    private var weeklyMoodData: [(date: Date, mood: Mood)] {
        habits.flatMap(\.completions)
            .filter { completion in
                guard let moodStr = completion.mood,
                      Mood(rawValue: moodStr) != nil else { return false }
                return weekDays.contains { calendar.isDate($0, inSameDayAs: completion.date) }
            }
            .compactMap { completion in
                guard let mood = Mood(rawValue: completion.mood ?? "") else { return nil }
                return (date: completion.date, mood: mood)
            }
    }

    /// Average mood for a specific day
    private func averageMood(for day: Date) -> Mood? {
        let dayMoods = weeklyMoodData.filter { calendar.isDate($0.date, inSameDayAs: day) }
        guard !dayMoods.isEmpty else { return nil }
        let avgScore = dayMoods.map(\.mood.score).reduce(0, +) / Double(dayMoods.count)
        return Mood.fromScore(avgScore)
    }

    /// Overall weekly average mood
    private var weeklyAverageMood: Mood? {
        let data = weeklyMoodData
        guard !data.isEmpty else { return nil }
        let avgScore = data.map(\.mood.score).reduce(0, +) / Double(data.count)
        return Mood.fromScore(avgScore)
    }

    private func dayLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE"
        return formatter.string(from: date).prefix(2).uppercased()
    }

    // MARK: - Helpers

    @ViewBuilder
    private func dailyBar(ratio: Double) -> some View {
        if ratio == 0 {
            RoundedRectangle(cornerRadius: 5)
                .fill(Color(.systemGray5))
        } else {
            RoundedRectangle(cornerRadius: 5)
                .fill(
                    LinearGradient(
                        colors: [.green.opacity(0.4 + ratio * 0.6), Color.tendrilGreen.opacity(0.3 + ratio * 0.5)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        }
    }

    private var consistencyColor: Color {
        weeklyConsistency >= 0.75 ? .green : weeklyConsistency >= 0.5 ? .orange : .red
    }

    private var weekDateRange: String {
        let start = weekDays.first ?? .now
        let end = weekDays.last ?? .now
        return "\(start.formatted(.dateTime.month().day())) — \(end.formatted(.dateTime.month().day()))"
    }

    private var encouragementEmoji: String {
        switch weeklyConsistency {
        case 0 ..< 0.25: "🌱"
        case 0.25 ..< 0.50: "🌿"
        case 0.50 ..< 0.75: "🌳"
        case 0.75 ..< 1.0: "🌲"
        default: "🏆"
        }
    }

    private var encouragementTitle: String {
        switch weeklyConsistency {
        case 0 ..< 0.25: "Getting Started"
        case 0.25 ..< 0.50: "Building Momentum"
        case 0.50 ..< 0.75: "Strong Week!"
        case 0.75 ..< 1.0: "Outstanding!"
        default: "Perfect Week!"
        }
    }

    private var encouragement: String {
        switch weeklyConsistency {
        case 0 ..< 0.25: "Every journey starts with a single step. Keep showing up."
        case 0.25 ..< 0.50: "You're building momentum. Stay consistent."
        case 0.50 ..< 0.75: "Solid week! Your habits are taking root."
        case 0.75 ..< 1.0: "Outstanding consistency! Your garden is thriving."
        default: "Perfect week! You're unstoppable. 🌿"
        }
    }
}

// MARK: - Highlight Row

struct HighlightRow: View {
    let icon: String
    let color: Color
    let title: String
    let detail: String
    @State private var appeared = false

    var body: some View {
        HStack(spacing: TendrilSpacing.md) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
                .shadow(color: color.opacity(0.2), radius: 4, x: 0, y: 2)
                .symbolEffect(.bounce, value: appeared)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .onAppear { appeared = true }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(detail)")
    }
}

#Preview {
    WeeklyReviewView(habits: [])
}
