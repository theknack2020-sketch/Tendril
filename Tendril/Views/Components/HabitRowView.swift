import SwiftData
import SwiftUI
import TipKit

struct HabitRowView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let habit: Habit

    @State private var isCompleted: Bool = false
    @State private var editingHabit: Habit?
    @State private var showingShareSheet = false
    @State private var showingTimer = false
    @State private var showingMoodPicker = false
    private let streakFreezeTip = StreakFreezeTip()

    var body: some View {
        Button {
            toggleCompletion()
        } label: {
            cardContent
        }
        .buttonStyle(HabitRowButtonStyle())
        .popoverTip(streakFreezeTip)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                FeedbackManager.shared.deleteWarning()
                SoundManager.shared.playDelete()
                modelContext.delete(habit)
            } label: {
                Label(String(localized: "delete"), systemImage: "trash")
            }

            Button {
                FeedbackManager.shared.buttonTap()
                editingHabit = habit
            } label: {
                Label(String(localized: "edit"), systemImage: "pencil")
            }
            .tint(.orange)
        }
        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            if habit.currentStreak >= 2 {
                Button {
                    FeedbackManager.shared.buttonTap()
                    showingShareSheet = true
                } label: {
                    Label(String(localized: "share_streak"), systemImage: "square.and.arrow.up")
                }
                .tint(Color.tendrilGreen)
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            let card = StreakShareCard(
                habitName: habit.name,
                habitIcon: habit.icon,
                streak: habit.currentStreak,
                habitColor: habitColor
            )
            let image = card.renderImage()
            ShareSheet(items: [image])
                .presentationDetents([.medium])
        }
        .sheet(item: $editingHabit) { habit in
            AddHabitView(editingHabit: habit)
        }
        .sheet(isPresented: $showingTimer) {
            TimerView(habit: habit)
        }
        .popover(isPresented: $showingMoodPicker) {
            MoodPickerView(
                habitName: habit.name,
                onSelect: { mood in
                    // Save mood to today's completion
                    let calendar = Calendar.current
                    if let completion = habit.completions.first(where: {
                        calendar.isDate($0.date, inSameDayAs: Date())
                    }) {
                        completion.mood = mood.rawValue
                    }
                    showingMoodPicker = false
                },
                onSkip: {
                    showingMoodPicker = false
                }
            )
            .presentationCompactAdaptation(.popover)
        }
        .onAppear {
            isCompleted = habit.isCompletedToday
            // Gate the streak-freeze tip behind a genuine 7-day streak so we
            // only teach the feature to users who have something to protect.
            if habit.currentStreak >= 7 {
                StreakFreezeTip.streakUnlocked = true
            }
        }
        .onChange(of: habit.completions.count) {
            isCompleted = habit.isCompletedToday
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(habitAccessibilityLabel)
        .accessibilityHint(isCompleted ? "Double tap to mark as incomplete" : "Double tap to mark as complete")
        .accessibilityAddTraits(.isButton)
    }

    // MARK: - Card Content

    private var cardContent: some View {
        HStack(spacing: 0) {
            // Left accent bar
            RoundedRectangle(cornerRadius: 2, style: .continuous)
                .fill(habitColor)
                .frame(width: 3, height: 44)
                .padding(.trailing, 12)

            // Completion circle
            CompletionCircle(isCompleted: isCompleted, color: habitColor)
                .accessibilityHidden(true)
                .padding(.trailing, 14)

            // Center content
            VStack(alignment: .leading, spacing: 4) {
                Text(habit.name)
                    .font(.callout.weight(.semibold))
                    .foregroundStyle(isCompleted ? .secondary : .primary)
                    .strikethrough(isCompleted, color: .secondary)
                    .lineLimit(1)

                HStack(spacing: 8) {
                    // HealthKit progress
                    if habit.isHealthKitLinked,
                       let key = habit.healthKitType,
                       let value = HealthKitManager.shared.todayValues[key],
                       habit.healthKitGoal > 0
                    {
                        healthProgressView(current: value, goal: habit.healthKitGoal, key: key)
                    }

                    // Streak badge inline
                    if habit.currentStreak >= 2 {
                        HStack(spacing: 2) {
                            Text("\(habit.currentStreak) days")
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.orange)
                            Image(systemName: "flame.fill")
                                .font(.caption2)
                                .foregroundStyle(.orange)
                                .symbolEffect(.bounce, value: habit.currentStreak)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }

            Spacer(minLength: 8)

            // Right side badges & info
            HStack(spacing: 8) {
                // HealthKit indicator
                if habit.isHealthKitLinked {
                    Image(systemName: "heart.fill")
                        .font(.caption2)
                        .foregroundStyle(.pink.opacity(0.8))
                        .accessibilityLabel("Linked to Apple Health")
                }

                // Timer badge
                if habit.hasDuration, !isCompleted {
                    timerBadge
                }

                // Completed duration badge
                if habit.hasDuration, isCompleted {
                    durationBadge
                }

                // Streak count — big number
                if habit.currentStreak >= 2 {
                    Text("\(habit.currentStreak)")
                        .font(.title3.weight(.bold).monospacedDigit())
                        .foregroundStyle(isCompleted ? .secondary : habitColor)
                        .contentTransition(.numericText())
                }

                // Chevron
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.quaternary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(cardBackground)
        .opacity(isCompleted ? 0.7 : 1)
    }

    // MARK: - Card Background (Double-Bezel)

    private var cardBackground: some View {
        ZStack {
            // Outer shell
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(colorScheme == .dark
                    ? Color.white.opacity(0.03)
                    : Color.black.opacity(0.02))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            colorScheme == .dark
                                ? Color.white.opacity(0.06)
                                : Color.black.opacity(0.04),
                            lineWidth: 0.5
                        )
                )

            // Inner core
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.tendrilCard(colorScheme))
                .padding(2)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
        }
    }

    // MARK: - Streak Badge (Right-aligned large)

    // MARK: - Timer Badge

    private var timerBadge: some View {
        Button {
            FeedbackManager.shared.buttonTap()
            showingTimer = true
        } label: {
            HStack(spacing: 3) {
                Image(systemName: "timer")
                    .font(.caption2)
                    .foregroundStyle(habitColor)
                    .accessibilityHidden(true)
                Text(habit.formattedDuration)
                    .font(.caption2.monospacedDigit().weight(.semibold))
                    .foregroundStyle(habitColor)
            }
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(habitColor.opacity(0.1), in: Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Start \(habit.formattedDuration) minute timer")
        .accessibilityHint("Opens a timer to track this timed habit")
    }

    // MARK: - Duration Badge (completed)

    private var durationBadge: some View {
        HStack(spacing: 3) {
            Image(systemName: "checkmark.circle.fill")
                .font(.caption2)
                .foregroundStyle(.green)
                .accessibilityHidden(true)
            Text(habit.formattedDuration)
                .font(.caption2.monospacedDigit().weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(.green.opacity(0.08), in: Capsule())
        .accessibilityLabel("Completed \(habit.formattedDuration) minute session")
    }

    // MARK: - Health Progress

    @ViewBuilder
    private func healthProgressView(current: Double, goal: Double, key: String) -> some View {
        let progress = min(current / goal, 1.0)
        let metric = HealthKitManager.metric(for: key)
        let unitLabel = metric?.unit ?? ""
        let currentInt = Int(current)
        let goalInt = Int(goal)

        HStack(spacing: 4) {
            // Mini progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color(.systemFill))
                    Capsule()
                        .fill(progress >= 1.0 ? Color.green : Color.pink)
                        .frame(width: geo.size.width * progress)
                }
            }
            .frame(width: 40, height: 4)

            Text("\(currentInt)/\(goalInt) \(unitLabel)")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .accessibilityLabel("\(currentInt) of \(goalInt) \(unitLabel), \(Int(progress * 100)) percent")
    }

    // MARK: - Accessibility

    private var habitAccessibilityLabel: String {
        var label = habit.name
        if isCompleted {
            label += ", completed"
        } else {
            label += ", not completed"
        }
        if habit.hasDuration {
            label += ", timed habit \(habit.formattedDuration)"
        }
        if habit.currentStreak >= 2 {
            label += ", \(habit.currentStreak) day streak"
        }
        return label
    }

    // MARK: - Helpers

    private var habitColor: Color {
        HabitColor.from(habit.color).color
    }

    private func toggleCompletion() {
        // Timed habits: open timer instead of direct toggle (unless already completed)
        if habit.hasDuration, !isCompleted {
            FeedbackManager.shared.buttonTap()
            showingTimer = true
            return
        }

        let wasCompleted = isCompleted

        withAnimation(reduceMotion ? .none : TendrilSpring.bouncy) {
            habit.toggleCompletion(for: .now, context: modelContext)
            isCompleted = habit.isCompletedToday
        }

        if !wasCompleted {
            FeedbackManager.shared.completionHaptic()
            SoundManager.shared.playComplete()

            // Show mood picker after completion
            showingMoodPicker = true

            if habit.currentStreak > 0, habit.currentStreak % 7 == 0 {
                Task {
                    try? await Task.sleep(for: .milliseconds(300))
                    FeedbackManager.shared.streakMilestoneHaptic()
                    SoundManager.shared.playCelebration()
                }
            }
        } else {
            FeedbackManager.shared.uncompleteHaptic()
        }
    }
}

// MARK: - Custom Button Style with Press Animation

struct HabitRowButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? (reduceMotion ? 1 : 0.97) : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(reduceMotion ? .none : TendrilSpring.press, value: configuration.isPressed)
    }
}
