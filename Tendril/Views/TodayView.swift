import SwiftData
import SwiftUI

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.position)
    private var habits: [Habit]

    @ScaledMetric(relativeTo: .largeTitle) private var heroSize: CGFloat = 42

    @State private var showingAddHabit = false
    @State private var showingPaywall = false
    @State private var showAllDoneCelebration = false
    private let subscriptions = SubscriptionManager.shared
    private let healthKit = HealthKitManager.shared
    private let freeHabitLimit = 3

    /// HealthKit-linked habits in the current query.
    private var healthKitHabits: [Habit] {
        habits.filter(\.isHealthKitLinked)
    }

    private var completedCount: Int {
        habits.filter(\.isCompletedToday).count
    }

    private var allDone: Bool {
        !habits.isEmpty && completedCount == habits.count
    }

    private var todayProgress: Double {
        guard !habits.isEmpty else { return 0 }
        return Double(completedCount) / Double(habits.count)
    }

    private var isRegularWidth: Bool {
        sizeClass == .regular
    }

    private var gardenStage: GardenStage {
        GardenCalculator.calculateStage(habits: habits)
    }

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    emptyState
                } else {
                    mainContent
                }
            }
            .overlay {
                BloomEffect(isActive: $showAllDoneCelebration)
                    .zIndex(1000)
            }
            .navigationTitle(String(localized: "today"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        FeedbackManager.shared.buttonTap()
                        if !subscriptions.isPremium, habits.count >= freeHabitLimit {
                            showingPaywall = true
                        } else {
                            showingAddHabit = true
                        }
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                    .accessibilityLabel("Add new habit")
                    .accessibilityHint("Opens form to create a new habit")
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .onChange(of: showingAddHabit) { _, showing in
                if showing {
                    FeedbackManager.shared.sheetPresent()
                } else {
                    Task { await refreshHealthKitAndAutoComplete() }
                }
            }
            .onChange(of: showingPaywall) { _, showing in
                if showing { FeedbackManager.shared.sheetPresent() }
            }
            .onChange(of: completedCount) { oldCount, newCount in
                if newCount == habits.count, !habits.isEmpty, oldCount < newCount {
                    showAllDoneCelebration = true
                    FeedbackManager.shared.allDoneHaptic()
                    SoundManager.shared.playCelebration()
                    ReviewManager.shared.recordPositiveAction(.allHabitsDone)
                    // BloomEffect owns dismissal timing (2.0s animated, 1.5s Reduce Motion).
                }
            }
            .task {
                await refreshHealthKitAndAutoComplete()
            }
            .onAppear {
                startHealthKitObservers()
            }
        }
    }

    // MARK: - Main Content (Scrollable)

    private var mainContent: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Hero banner
                heroBanner
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 20)

                // Section header
                habitSectionHeader
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)

                // Habit list
                if isRegularWidth {
                    habitGrid
                } else {
                    habitStack
                }

                // Bottom CTA when few habits
                if habits.count < 5 {
                    addHabitCTA
                        .padding(.top, 24)
                        .padding(.bottom, 32)
                }
            }
            .padding(.bottom, 16)
        }
    }

    // MARK: - Hero Banner

    private var heroBanner: some View {
        VStack(spacing: 14) {
            // Garden preview
            GardenView(habits: habits, compact: true)
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Garden status: \(gardenStage.title). Today's progress: \(Int(todayProgress * 100)) percent")

            // Progress section
            VStack(spacing: 8) {
                // Status text
                HStack(spacing: 6) {
                    Image(systemName: gardenStage == .flourishing ? "sparkles" : "leaf.fill")
                        .font(.caption)
                        .foregroundStyle(Color.tendrilGreen)
                        .symbolEffect(.bounce, value: showAllDoneCelebration)
                        .accessibilityHidden(true)

                    Text("\(gardenStage.title) • \(completedCount)/\(habits.count) complete")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                }

                // Progress bar
                progressBar
            }
        }
        .padding(16)
        .background(heroBannerBackground)
        .animatedAppear()
    }

    // MARK: - Hero Banner Background

    private var heroBannerBackground: some View {
        ZStack {
            // Outer bezel
            if colorScheme == .dark {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(Color.white.opacity(0.03))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.06), lineWidth: 0.5)
                    )
            } else {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.tendrilGreen.opacity(0.06),
                                Color.tendrilCream.opacity(0.3),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(Color.tendrilGreen.opacity(0.1), lineWidth: 0.5)
                    )
            }

            // Inner core
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.tendrilCard(colorScheme))
                .padding(2)
        }
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
    }

    // MARK: - Progress Bar

    private var progressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Track
                Capsule()
                    .fill(Color(.systemFill))

                // Fill
                Capsule()
                    .fill(
                        allDone
                            ? LinearGradient(
                                colors: [Color.tendrilGreen, Color.green],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                            : LinearGradient(
                                colors: [Color.tendrilGreen.opacity(0.8), Color.tendrilGreen],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                    )
                    .frame(width: max(geo.size.width * todayProgress, todayProgress > 0 ? 8 : 0))
                    .animation(reduceMotion ? .none : TendrilSpring.bouncy, value: todayProgress)
            }
        }
        .frame(height: 6)
        .clipShape(Capsule())
        .accessibilityLabel("Today's progress: \(Int(todayProgress * 100)) percent")
    }

    // MARK: - Section Header

    private var habitSectionHeader: some View {
        HStack(spacing: 8) {
            // Accent bar
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(Color.tendrilGreen)
                .frame(width: 3, height: 18)

            Text("Today's Habits")
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)

            Spacer()

            if allDone {
                HStack(spacing: 4) {
                    Image(systemName: "sparkles")
                        .symbolEffect(.bounce, value: showAllDoneCelebration)
                        .accessibilityHidden(true)
                    Text("all_done")
                }
                .font(.caption.weight(.semibold))
                .foregroundStyle(.green)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(TendrilSpring.bouncy, value: allDone)
        .accessibilityLabel("\(completedCount) of \(habits.count) habits completed today")
    }

    // MARK: - Habit Stack (Compact Width)

    private var habitStack: some View {
        LazyVStack(spacing: 16) {
            // Group habits by time block
            let grouped = groupedHabits
            let blockOrder: [TimeBlock] = [.morning, .afternoon, .evening, .anytime]

            ForEach(blockOrder) { block in
                if let blockHabits = grouped[block], !blockHabits.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        // Time block header
                        if grouped.keys.count > 1 || block != .anytime {
                            HStack(spacing: 6) {
                                Image(systemName: block.icon)
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(block.color)
                                    .accessibilityHidden(true)
                                Text(block.displayName)
                                    .font(.footnote.weight(.bold))
                                    .foregroundStyle(block.color)

                                if block.isCurrentBlock, block != .anytime {
                                    Text("NOW")
                                        .font(.caption2.weight(.heavy))
                                        .foregroundStyle(.white)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(Capsule().fill(block.color))
                                }

                                Spacer()

                                let doneCount = blockHabits.filter(\.isCompletedToday).count
                                Text("\(doneCount)/\(blockHabits.count)")
                                    .font(.footnote.weight(.medium).monospacedDigit())
                                    .foregroundStyle(.secondary)
                                    .contentTransition(.numericText())
                            }
                            .padding(.horizontal, 4)
                            .accessibilityLabel("\(block.displayName) habits: \(blockHabits.filter(\.isCompletedToday).count) of \(blockHabits.count) done")
                        }

                        ForEach(Array(blockHabits.enumerated()), id: \.element.id) { index, habit in
                            HabitRowView(habit: habit)
                                .animatedAppear(delay: Double(index) * 0.05)
                        }
                    }
                }
            }
        }
        .padding(.horizontal, 16)
    }

    /// Group habits by their time block
    private var groupedHabits: [TimeBlock: [Habit]] {
        var groups: [TimeBlock: [Habit]] = [:]
        for habit in habits {
            let block = TimeBlock(rawValue: habit.timeBlock) ?? .anytime
            groups[block, default: []].append(habit)
        }
        return groups
    }

    // MARK: - Habit Grid (iPad Regular Width)

    private var habitGrid: some View {
        LazyVGrid(
            columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)],
            spacing: 12
        ) {
            ForEach(Array(habits.enumerated()), id: \.element.id) { index, habit in
                HabitRowView(habit: habit)
                    .animatedAppear(delay: Double(index) * 0.05)
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Add Habit CTA

    private var addHabitCTA: some View {
        Button {
            FeedbackManager.shared.buttonTap()
            if !subscriptions.isPremium, habits.count >= freeHabitLimit {
                showingPaywall = true
            } else {
                showingAddHabit = true
            }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "plus.circle.fill")
                    .font(.headline.weight(.semibold))
                    .accessibilityHidden(true)
                Text("Add Habit")
                    .font(.subheadline.weight(.semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(
                TendrilGradient.ctaButton,
                in: RoundedRectangle(cornerRadius: 14, style: .continuous)
            )
            .shadow(color: Color.tendrilGreen.opacity(0.25), radius: 10, x: 0, y: 4)
        }
        .buttonStyle(PrimaryCTAButtonStyle())
        .padding(.horizontal, 16)
        .accessibilityLabel("Add a new habit")
        .animatedAppear(delay: 0.3)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer()

            // Illustration
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Color.tendrilGreen.opacity(0.08))
                        .frame(width: 100, height: 100)

                    Image(systemName: "leaf.fill")
                        .font(.system(size: heroSize))
                        .foregroundStyle(Color.tendrilGreen)
                        .symbolEffect(.pulse, options: .repeating, value: true)
                        .accessibilityHidden(true)
                }

                Text("Start Your Garden")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(.primary)

                Text("Add your first habit and watch your garden grow with every day of consistency.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 280)
            }

            // CTA Button
            Button {
                FeedbackManager.shared.buttonTap()
                showingAddHabit = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                        .font(.headline.weight(.semibold))
                        .accessibilityHidden(true)
                    Text("add_your_first_habit")
                        .font(.callout.weight(.semibold))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 32)
                .padding(.vertical, 14)
                .background(
                    TendrilGradient.ctaButton,
                    in: RoundedRectangle(cornerRadius: 14, style: .continuous)
                )
                .shadow(color: Color.tendrilGreen.opacity(0.25), radius: 10, x: 0, y: 4)
            }
            .buttonStyle(PrimaryCTAButtonStyle())
            .accessibilityHint("Opens form to create your first habit")

            Spacer()
        }
        .padding(.horizontal, 24)
        .animatedAppear()
    }

    // MARK: - HealthKit Auto-Completion

    /// Fetches today's HealthKit values and auto-completes habits that reached their goal.
    private func refreshHealthKitAndAutoComplete() async {
        let hkHabits = healthKitHabits
        guard !hkHabits.isEmpty else { return }

        let keys = Array(Set(hkHabits.compactMap(\.healthKitType)))
        await healthKit.refreshTodayValues(for: keys)

        for habit in hkHabits {
            guard let key = habit.healthKitType,
                  let value = healthKit.todayValues[key],
                  habit.healthKitGoal > 0,
                  value >= habit.healthKitGoal,
                  !habit.isCompletedToday else { continue }

            // Auto-complete
            let completion = HabitCompletion(habit: habit, date: .now)
            modelContext.insert(completion)
            FeedbackManager.shared.completionHaptic()
        }
    }

    /// Starts observer queries so HealthKit data changes trigger auto-refresh.
    private func startHealthKitObservers() {
        let keys = Array(Set(healthKitHabits.compactMap(\.healthKitType)))
        guard !keys.isEmpty else { return }

        healthKit.observeChanges(for: keys) {
            Task { @MainActor [weak healthKit] in
                guard healthKit != nil else { return }
                await refreshHealthKitAndAutoComplete()
            }
        }
    }

    // MARK: - Actions

    private func deleteHabits(at offsets: IndexSet) {
        FeedbackManager.shared.deleteWarning()
        for index in offsets {
            modelContext.delete(habits[index])
        }
    }

    private func moveHabits(from source: IndexSet, to destination: Int) {
        FeedbackManager.shared.selection()
        var mutableHabits = habits
        mutableHabits.move(fromOffsets: source, toOffset: destination)
        for (index, habit) in mutableHabits.enumerated() {
            habit.position = index
        }
    }
}

#Preview {
    TodayView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
