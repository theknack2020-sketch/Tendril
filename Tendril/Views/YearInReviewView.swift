import SwiftData
import SwiftUI

// MARK: - Year in Review

/// A paginated "Spotify Wrapped"–style recap of the user's year of habits.
/// Surfaces between Dec 20 and Jan 5 from `StatsView` as a full-screen sheet.
///
/// Five slides:
/// 1. Title card with the current year
/// 2. Total habits completed (count-up)
/// 3. Longest streak of the year
/// 4. Highest garden stage reached
/// 5. Most consistent habit + share button
struct YearInReviewView: View {
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.position)
    private var habits: [Habit]

    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    @State private var currentSlide: Int = 0
    @State private var showingShareSheet: Bool = false

    private let year: Int = Calendar.current.component(.year, from: .now)

    // MARK: Stats (computed from @Query)

    /// Completions whose `date` falls inside the current calendar year.
    private var yearCompletions: [HabitCompletion] {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: .now)
        return habits.flatMap(\.completions).filter {
            calendar.component(.year, from: $0.date) == currentYear
        }
    }

    private var totalCompletedThisYear: Int {
        yearCompletions.count
    }

    /// Longest consecutive-day streak observed across every habit at any
    /// point during the calendar year.
    private var longestStreakThisYear: Int {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: .now)
        var maxStreak = 0
        for habit in habits {
            let dates = habit.completions
                .map { calendar.startOfDay(for: $0.date) }
                .filter { calendar.component(.year, from: $0) == currentYear }
                .sorted()
            guard !dates.isEmpty else { continue }
            var current = 1
            var best = 1
            for index in 1 ..< dates.count {
                let previous = dates[index - 1]
                let today = dates[index]
                let next = calendar.date(byAdding: .day, value: 1, to: previous)
                let isConsecutive = next.map { calendar.isDate($0, inSameDayAs: today) } ?? false
                if isConsecutive {
                    current += 1
                    best = max(best, current)
                } else if calendar.isDate(previous, inSameDayAs: today) {
                    // Duplicate day — ignore.
                } else {
                    current = 1
                }
            }
            maxStreak = max(maxStreak, best)
        }
        return maxStreak
    }

    /// Highest garden stage reached this year, measured from the overall
    /// consistency average across currently-tracked habits.
    private var highestGardenStage: GardenStage {
        GardenCalculator.calculateStage(habits: habits)
    }

    /// Habit with the highest completion percentage (relative to the earliest
    /// completion date this year → today), and its completion ratio.
    private var mostConsistentHabit: (habit: Habit, percentage: Double)? {
        let calendar = Calendar.current
        let currentYear = calendar.component(.year, from: .now)
        var best: (Habit, Double)?
        for habit in habits {
            let completionsThisYear = habit.completions.filter {
                calendar.component(.year, from: $0.date) == currentYear
            }
            guard !completionsThisYear.isEmpty else { continue }
            // Use the habit's built-in consistency (0...1) as the metric —
            // this is the same number the rest of the app shows.
            let ratio = habit.consistency
            if best == nil || ratio > (best?.1 ?? 0) {
                best = (habit, ratio)
            }
        }
        return best.map { ($0.0, $0.1) }
    }

    // MARK: Body

    var body: some View {
        NavigationStack {
            ZStack {
                // Full-bleed background for the current slide.
                slideBackground(for: currentSlide)
                    .ignoresSafeArea()
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.6), value: currentSlide)

                TabView(selection: $currentSlide) {
                    titleSlide.tag(0)
                    totalCompletedSlide.tag(1)
                    longestStreakSlide.tag(2)
                    gardenStageSlide.tag(3)
                    mostConsistentSlide.tag(4)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .indexViewStyle(.page(backgroundDisplayMode: .always))
                .onChange(of: currentSlide) { _, _ in
                    FeedbackManager.shared.pageChange()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        FeedbackManager.shared.buttonTap()
                        dismiss()
                    }
                    .accessibilityLabel("Done")
                    .accessibilityHint("Close year in review")
                }
            }
            .sheet(isPresented: $showingShareSheet) {
                ShareSheet(items: [shareText])
            }
        }
    }

    // MARK: Slide 1 — Title

    private var titleSlide: some View {
        YearInReviewSlideContainer(reduceMotion: reduceMotion) {
            VStack(spacing: TendrilSpacing.lg) {
                Text("Your Year in")
                    .font(.title2.weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))

                Text("Tendril")
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 6)

                Text(String(year))
                    .font(.system(size: 88, weight: .heavy, design: .rounded).monospacedDigit())
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.25), radius: 18, x: 0, y: 8)

                Text("A look back at your habits")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                    .padding(.top, TendrilSpacing.sm)
            }
            .multilineTextAlignment(.center)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Your \(year) year in Tendril")
        }
    }

    // MARK: Slide 2 — Total Completed

    private var totalCompletedSlide: some View {
        YearInReviewSlideContainer(reduceMotion: reduceMotion) {
            VStack(spacing: TendrilSpacing.xl) {
                Text("You completed")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.white.opacity(0.85))

                CountUpNumberView(
                    target: totalCompletedThisYear,
                    isActive: currentSlide == 1,
                    reduceMotion: reduceMotion
                )
                .accessibilityHidden(true)

                Text(totalCompletedThisYear == 1 ? "habit check-in" : "habit check-ins")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.95))

                Text("Every small action compounded into this.")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.top, TendrilSpacing.md)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("You completed \(totalCompletedThisYear) habit check-ins this year")
        }
    }

    // MARK: Slide 3 — Longest Streak

    private var longestStreakSlide: some View {
        YearInReviewSlideContainer(reduceMotion: reduceMotion) {
            VStack(spacing: TendrilSpacing.lg) {
                Image(systemName: "flame.fill")
                    .font(.system(size: 84))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.yellow, .orange, .red],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .orange.opacity(0.6), radius: 20, x: 0, y: 8)
                    .symbolEffect(
                        .pulse,
                        options: reduceMotion ? .nonRepeating : .repeating,
                        isActive: currentSlide == 2
                    )
                    .accessibilityHidden(true)

                Text("Longest streak")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.white.opacity(0.9))

                HStack(alignment: .lastTextBaseline, spacing: 6) {
                    Text("\(longestStreakThisYear)")
                        .font(.system(size: 96, weight: .heavy, design: .rounded).monospacedDigit())
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.25), radius: 18, x: 0, y: 8)
                    Text("days")
                        .font(.title.weight(.semibold))
                        .foregroundStyle(.white.opacity(0.9))
                }

                Text("Consistency is the real superpower.")
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.8))
                    .multilineTextAlignment(.center)
                    .padding(.top, TendrilSpacing.md)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Your longest streak this year was \(longestStreakThisYear) days")
        }
    }

    // MARK: Slide 4 — Garden Stage

    private var gardenStageSlide: some View {
        YearInReviewSlideContainer(reduceMotion: reduceMotion) {
            VStack(spacing: TendrilSpacing.lg) {
                Text("Your garden grew to")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.white.opacity(0.9))

                // Stylized garden badge — reuses the GardenStage palette.
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [.white.opacity(0.25), .clear],
                                center: .center,
                                startRadius: 10,
                                endRadius: 130
                            )
                        )
                        .frame(width: 240, height: 240)
                        .blur(radius: 12)

                    Image(systemName: gardenStageIcon(highestGardenStage))
                        .font(.system(size: 110))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color(red: 0.75, green: 0.95, blue: 0.78)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .shadow(color: .green.opacity(0.5), radius: 24, x: 0, y: 10)
                        .symbolEffect(
                            .bounce,
                            options: reduceMotion ? .nonRepeating : .nonRepeating,
                            value: currentSlide == 3
                        )
                }
                .accessibilityHidden(true)

                Text(highestGardenStage.title)
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 4)

                Text(highestGardenStage.subtitle)
                    .font(.footnote)
                    .foregroundStyle(.white.opacity(0.85))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, TendrilSpacing.lg)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Your garden grew to \(highestGardenStage.title). \(highestGardenStage.subtitle)")
        }
    }

    // MARK: Slide 5 — Most Consistent Habit + Share

    private var mostConsistentSlide: some View {
        YearInReviewSlideContainer(reduceMotion: reduceMotion) {
            VStack(spacing: TendrilSpacing.lg) {
                Image(systemName: "heart.fill")
                    .font(.system(size: 72))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.pink, .red],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .shadow(color: .pink.opacity(0.5), radius: 18, x: 0, y: 8)
                    .symbolEffect(
                        .pulse,
                        options: reduceMotion ? .nonRepeating : .repeating,
                        isActive: currentSlide == 4
                    )
                    .accessibilityHidden(true)

                Text("Most consistent habit")
                    .font(.title3.weight(.medium))
                    .foregroundStyle(.white.opacity(0.9))

                if let best = mostConsistentHabit {
                    VStack(spacing: TendrilSpacing.sm) {
                        Text(best.habit.name)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 4)

                        Text("\(Int((best.percentage * 100).rounded()))% consistent")
                            .font(.title2.weight(.semibold).monospacedDigit())
                            .foregroundStyle(.white.opacity(0.95))
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(mostConsistentAccessibilityLabel(for: best))
                } else {
                    Text("Start a habit next year and watch it grow.")
                        .font(.title3.weight(.medium))
                        .foregroundStyle(.white.opacity(0.9))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, TendrilSpacing.lg)
                }

                Spacer().frame(height: TendrilSpacing.md)

                Button {
                    FeedbackManager.shared.buttonTap()
                    showingShareSheet = true
                } label: {
                    HStack(spacing: TendrilSpacing.sm) {
                        Image(systemName: "square.and.arrow.up")
                        Text("Share my year")
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, TendrilSpacing.xxl)
                    .padding(.vertical, TendrilSpacing.md)
                    .background(
                        Capsule()
                            .fill(.white.opacity(0.22))
                            .overlay(
                                Capsule()
                                    .strokeBorder(.white.opacity(0.4), lineWidth: 1)
                            )
                    )
                }
                .buttonStyle(PrimaryCTAButtonStyle())
                .accessibilityLabel("Share my year")
                .accessibilityHint("Opens the share sheet with a summary of your \(year) in Tendril")
            }
        }
    }

    private func mostConsistentAccessibilityLabel(for best: (habit: Habit, percentage: Double)) -> String {
        let percent = Int((best.percentage * 100).rounded())
        return "Your most consistent habit was \(best.habit.name) at \(percent) percent"
    }

    // MARK: Slide background

    @ViewBuilder
    private func slideBackground(for index: Int) -> some View {
        switch index {
        case 0:
            titleBackground
        case 1:
            totalBackground
        case 2:
            streakBackground
        case 3:
            gardenBackground
        default:
            shareBackground
        }
    }

    private var titleBackground: some View {
        LinearGradient(
            colors: [
                Color(red: 0.95, green: 0.55, blue: 0.35),
                Color(red: 0.80, green: 0.35, blue: 0.55),
                Color(red: 0.35, green: 0.25, blue: 0.55),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(ParticleMotionOverlay(reduceMotion: reduceMotion, tint: .white))
    }

    private var totalBackground: some View {
        LinearGradient(
            colors: [
                Color(red: 0.22, green: 0.55, blue: 0.32),
                Color(red: 0.12, green: 0.35, blue: 0.25),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var streakBackground: some View {
        LinearGradient(
            colors: [
                Color(red: 0.95, green: 0.60, blue: 0.20),
                Color(red: 0.75, green: 0.25, blue: 0.15),
                Color(red: 0.35, green: 0.10, blue: 0.20),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var gardenBackground: some View {
        LinearGradient(
            colors: [
                Color(red: 0.30, green: 0.62, blue: 0.38),
                Color(red: 0.12, green: 0.40, blue: 0.25),
                Color(red: 0.05, green: 0.22, blue: 0.18),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var shareBackground: some View {
        LinearGradient(
            colors: [
                Color(red: 0.90, green: 0.40, blue: 0.55),
                Color(red: 0.55, green: 0.20, blue: 0.45),
                Color(red: 0.20, green: 0.10, blue: 0.30),
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private func gardenStageIcon(_ stage: GardenStage) -> String {
        switch stage {
        case .barren: "leaf"
        case .sprouting: "leaf.fill"
        case .growing: "camera.macro"
        case .flourishing: "tree.fill"
        }
    }

    // MARK: Share text

    private var shareText: String {
        var lines: [String] = []
        lines.append("My \(year) in Tendril 🌱")
        lines.append("")
        lines.append("• \(totalCompletedThisYear) habit check-ins")
        lines.append("• \(longestStreakThisYear)-day longest streak")
        lines.append("• Garden: \(highestGardenStage.title)")
        if let best = mostConsistentHabit {
            lines.append("• Most consistent: \(best.habit.name) (\(Int((best.percentage * 100).rounded()))%)")
        }
        lines.append("")
        lines.append("Grow your own year with Tendril:")
        lines.append("https://apps.apple.com/app/tendril-habits")
        return lines.joined(separator: "\n")
    }
}

// MARK: - Slide Container

/// Wraps a slide's content with a staggered fade + slide-up entry animation.
private struct YearInReviewSlideContainer<Content: View>: View {
    let reduceMotion: Bool
    @ViewBuilder let content: () -> Content

    @State private var appeared: Bool = false

    var body: some View {
        VStack {
            Spacer(minLength: TendrilSpacing.xxl)
            content()
                .padding(.horizontal, TendrilSpacing.xl)
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : (reduceMotion ? 0 : 20))
                .blur(radius: appeared ? 0 : (reduceMotion ? 0 : 6))
            Spacer(minLength: TendrilSpacing.xxl * 2)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onAppear {
            if reduceMotion {
                appeared = true
            } else {
                withAnimation(.easeOut(duration: 0.7).delay(0.1)) {
                    appeared = true
                }
            }
        }
    }
}

// MARK: - Count-up Number

/// Large monospaced number that animates from 0 to `target` when activated.
private struct CountUpNumberView: View {
    let target: Int
    let isActive: Bool
    let reduceMotion: Bool

    @State private var displayed: Int = 0

    var body: some View {
        Text("\(displayed)")
            .font(.system(size: 120, weight: .heavy, design: .rounded).monospacedDigit())
            .foregroundStyle(.white)
            .shadow(color: .black.opacity(0.25), radius: 18, x: 0, y: 8)
            .contentTransition(.numericText())
            .onAppear(perform: animateIfNeeded)
            .onChange(of: isActive) { _, newValue in
                if newValue { animateIfNeeded() }
            }
    }

    private func animateIfNeeded() {
        guard isActive else { return }
        if reduceMotion || target <= 0 {
            displayed = target
            return
        }
        displayed = 0
        Task { @MainActor in
            // ~1.2s total count-up, ease toward the end.
            let steps = min(40, max(10, target))
            for step in 1 ... steps {
                let progress = Double(step) / Double(steps)
                let eased = 1 - pow(1 - progress, 3) // easeOutCubic
                let next = Int((Double(target) * eased).rounded())
                withAnimation(.easeOut(duration: 0.03)) {
                    displayed = next
                }
                try? await Task.sleep(for: .milliseconds(30))
            }
            withAnimation(.easeOut(duration: 0.12)) {
                displayed = target
            }
        }
    }
}

// MARK: - Particle Motion Overlay

/// Decorative drifting particles behind the title slide.
/// Hidden from assistive tech and disabled under Reduce Motion.
private struct ParticleMotionOverlay: View {
    let reduceMotion: Bool
    let tint: Color

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(0 ..< 16, id: \.self) { index in
                    ParticleDot(
                        index: index,
                        size: geo.size,
                        tint: tint,
                        reduceMotion: reduceMotion
                    )
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct ParticleDot: View {
    let index: Int
    let size: CGSize
    let tint: Color
    let reduceMotion: Bool

    @State private var drift: CGFloat = 0

    private var baseX: CGFloat {
        // Deterministic scatter across the width.
        let seed = CGFloat((index * 53) % 100) / 100
        return size.width * seed
    }

    private var baseY: CGFloat {
        let seed = CGFloat((index * 97) % 100) / 100
        return size.height * seed
    }

    private var dotSize: CGFloat {
        4 + CGFloat(index % 5) * 1.5
    }

    var body: some View {
        Circle()
            .fill(tint.opacity(0.18))
            .frame(width: dotSize, height: dotSize)
            .blur(radius: 1)
            .position(x: baseX, y: baseY + drift)
            .onAppear {
                guard !reduceMotion else { return }
                let duration = 4.0 + Double(index % 5) * 0.8
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                    drift = -20 - CGFloat(index % 3) * 6
                }
            }
    }
}

#Preview {
    YearInReviewView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
