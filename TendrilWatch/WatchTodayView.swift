import SwiftData
import SwiftUI

/// Main watch face — shows today's habits with one-tap completion
struct WatchTodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.position)
    private var habits: [Habit]

    @State private var showCelebration = false

    // Digital Crown tracking — explicit binding lets us fire custom click
    // haptic per detent crossing. On watchOS 10+ a focused ScrollView still
    // responds to crown scrolling even when an explicit rotation binding is
    // attached; we disable the system crown haptic here so our per-detent
    // `.click` is the single source of haptic feedback.
    @State private var crownValue: Double = 0
    @State private var lastDetent: Double = 0

    /// Divisor controls how "far" one crown detent must travel before we fire
    /// an extra click haptic. 5 units ≈ one habit-row's worth of scroll —
    /// avoids haptic spam on rapid scrolls while still giving tactile feedback.
    private static let crownDetentStep: Double = 5

    private var completedCount: Int {
        habits.filter(\.isCompletedToday).count
    }

    private var allDone: Bool {
        !habits.isEmpty && completedCount == habits.count
    }

    private var progress: Double {
        guard !habits.isEmpty else { return 0 }
        return Double(completedCount) / Double(habits.count)
    }

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    emptyState
                } else {
                    habitList
                }
            }
            .navigationTitle("Tendril")
            .navigationBarTitleDisplayMode(.inline)
            .overlay {
                if showCelebration {
                    celebrationOverlay
                }
            }
        }
    }

    // MARK: - Habit List

    private var habitList: some View {
        ScrollView {
            VStack(spacing: 4) {
                // Progress ring
                progressRing
                    .padding(.bottom, 8)

                // Habit rows
                ForEach(habits) { habit in
                    WatchHabitRow(habit: habit) {
                        toggleHabit(habit)
                    } onLongPressUndo: {
                        undoHabit(habit)
                    }
                }
            }
        }
        .focusable(true)
        .digitalCrownRotation(
            $crownValue,
            from: 0,
            through: 100,
            by: 1,
            sensitivity: .medium,
            isContinuous: false,
            isHapticFeedbackEnabled: false
        )
        .onChange(of: crownValue) { _, newValue in
            let detent = (newValue / Self.crownDetentStep).rounded(.down)
            guard detent != lastDetent else { return }
            lastDetent = detent
            WKInterfaceDevice.current().play(.click)
        }
    }

    // MARK: - Progress Ring

    private var progressRing: some View {
        ZStack {
            // Track
            Circle()
                .stroke(Color.green.opacity(0.2), lineWidth: 4)
                .frame(width: 60, height: 60)

            // Fill
            Circle()
                .trim(from: 0, to: progress)
                .stroke(Color.green, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                .frame(width: 60, height: 60)
                .rotationEffect(.degrees(-90))
                .animation(.spring(duration: 0.4), value: progress)

            // Center text
            VStack(spacing: 0) {
                Text("\(completedCount)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .contentTransition(.numericText())
                Text("/\(habits.count)")
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityLabel("\(completedCount) of \(habits.count) habits completed")
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "leaf.fill")
                .font(.title)
                .foregroundStyle(.green)

            Text("No habits yet")
                .font(.headline)

            Text("Add habits on your iPhone")
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    // MARK: - Celebration

    private var celebrationOverlay: some View {
        VStack(spacing: 8) {
            Image(systemName: "sparkles")
                .font(.title)
                .foregroundStyle(.green)
                .symbolEffect(.bounce, value: showCelebration)

            Text("All done!")
                .font(.headline)
                .foregroundStyle(.green)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.ultraThinMaterial)
        .transition(.opacity)
    }

    // MARK: - Actions

    private func toggleHabit(_ habit: Habit) {
        let wasCompleted = habit.isCompletedToday

        withAnimation(.spring(duration: 0.3)) {
            habit.toggleCompletion(for: .now, context: modelContext)
        }

        if !wasCompleted {
            WKInterfaceDevice.current().play(.success)

            // Check all done
            if habits.filter(\.isCompletedToday).count == habits.count {
                withAnimation {
                    showCelebration = true
                }
                WKInterfaceDevice.current().play(.notification)
                Task { @MainActor in
                    try? await Task.sleep(for: .seconds(1.5))
                    withAnimation { showCelebration = false }
                }
            }
        }
    }

    /// Long-press undo — uncompletes a completed habit with a success haptic.
    /// No-op if the habit is not yet completed (avoids accidentally marking
    /// incomplete habits as complete via long-press).
    private func undoHabit(_ habit: Habit) {
        guard habit.isCompletedToday else { return }

        withAnimation(.spring(duration: 0.3)) {
            habit.toggleCompletion(for: .now, context: modelContext)
        }
        WKInterfaceDevice.current().play(.success)
    }
}

// MARK: - Watch Habit Row

struct WatchHabitRow: View {
    let habit: Habit
    let onToggle: () -> Void
    let onLongPressUndo: () -> Void

    /// Brief scale-down while the long-press is being recognized — gives the
    /// user a visual hint that their long-press is registering before the
    /// action fires at 0.5 s.
    @State private var isLongPressing = false

    private var isCompleted: Bool {
        habit.isCompletedToday
    }

    private var habitColor: Color {
        HabitColor.from(habit.color).color
    }

    private var streak: Int {
        let frozenDates = habit.freezes.map(\.usedDate)
        return StreakCalculator.currentStreak(
            completionDates: habit.completions.map(\.date),
            frozenDates: frozenDates
        )
    }

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 10) {
                // Completion circle
                ZStack {
                    Circle()
                        .stroke(isCompleted ? habitColor : habitColor.opacity(0.3), lineWidth: 2)
                        .frame(width: 28, height: 28)

                    if isCompleted {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(habitColor)
                            .transition(.scale.combined(with: .opacity))
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(isCompleted ? .secondary : .primary)
                        .strikethrough(isCompleted)

                    if streak > 0 {
                        Text("\(streak)d 🔥")
                            .font(.system(size: 10, design: .rounded))
                            .foregroundStyle(.orange)
                    }
                }

                Spacer()
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 10)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isCompleted ? habitColor.opacity(0.08) : Color(.darkGray).opacity(0.3))
            )
        }
        .buttonStyle(.plain)
        .scaleEffect(isLongPressing ? 0.94 : 1.0)
        .animation(.spring(duration: 0.25), value: isLongPressing)
        // `simultaneousGesture` lets the long-press recognize alongside the
        // underlying Button's tap — quick taps still toggle, and a 0.5 s
        // press on a completed row fires the undo without consuming the tap.
        .simultaneousGesture(
            LongPressGesture(minimumDuration: 0.5)
                .onChanged { _ in
                    if isCompleted { isLongPressing = true }
                }
                .onEnded { _ in
                    isLongPressing = false
                    onLongPressUndo()
                }
        )
        .onChange(of: isCompleted) { _, _ in
            // Reset press state if completion flips (e.g. via external update).
            isLongPressing = false
        }
        .accessibilityLabel("\(habit.name), \(isCompleted ? "completed" : "not completed")")
        .accessibilityHint(
            isCompleted
                ? "Double tap to unmark, or long press to undo"
                : "Double tap to complete"
        )
    }
}

#Preview {
    WatchTodayView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
