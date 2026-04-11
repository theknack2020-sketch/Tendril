import SwiftData
import SwiftUI

struct TimerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase

    let habit: Habit

    @ScaledMetric(relativeTo: .title2) private var timerIconSize: CGFloat = 32
    @ScaledMetric(relativeTo: .largeTitle) private var largeTimerSize: CGFloat = 56
    @ScaledMetric(relativeTo: .largeTitle) private var heroTimerSize: CGFloat = 64

    @State private var remainingSeconds: TimeInterval = 0
    @State private var isRunning = false
    @State private var isPaused = false
    @State private var isCompleted = false
    @State private var timer: Timer?
    @State private var backgroundDate: Date?
    @State private var minuteTick = 0

    private var totalDuration: TimeInterval {
        habit.targetDuration
    }

    private var progress: Double {
        guard totalDuration > 0 else { return 0 }
        return 1.0 - (remainingSeconds / totalDuration)
    }

    private var displayMinutes: Int {
        Int(remainingSeconds) / 60
    }

    private var displaySeconds: Int {
        Int(remainingSeconds) % 60
    }

    private var habitColor: Color {
        HabitColor.from(habit.color).color
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Ambient background glow
                ambientBackground

                VStack(spacing: TendrilSpacing.xxl) {
                    Spacer()

                    // Habit info
                    habitHeader

                    // Circular progress ring — large
                    timerRing

                    // Time display
                    timeLabel

                    // Controls
                    controlButtons

                    Spacer()
                    Spacer()
                }
                .padding(.horizontal, TendrilSpacing.xl)
            }
            .navigationTitle(habit.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        stopTimer()
                        dismiss()
                    }
                    .accessibilityLabel("Close timer")
                }
            }
            .onAppear {
                remainingSeconds = totalDuration
            }
            .onChange(of: scenePhase) { oldPhase, newPhase in
                handleScenePhaseChange(from: oldPhase, to: newPhase)
            }
            .onDisappear {
                timer?.invalidate()
                timer = nil
            }
        }
    }

    // MARK: - Ambient Background

    private var ambientBackground: some View {
        ZStack {
            Color(.systemBackground)
                .ignoresSafeArea()

            // Ambient glow behind ring
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            habitColor.opacity(isRunning ? 0.12 : 0.06),
                            habitColor.opacity(0.02),
                            .clear,
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: ringSize * 0.8
                    )
                )
                .frame(width: ringSize * 1.6, height: ringSize * 1.6)
                .offset(y: -20)
                .animation(.easeInOut(duration: 1.0), value: isRunning)
        }
        .accessibilityHidden(true)
    }

    // MARK: - Habit Header

    private var habitHeader: some View {
        VStack(spacing: TendrilSpacing.sm) {
            Image(systemName: habit.icon)
                .font(.system(size: timerIconSize))
                .foregroundStyle(habitColor)
                .shadow(color: habitColor.opacity(0.3), radius: 8, x: 0, y: 4)
                .accessibilityHidden(true)

            Text(habit.name)
                .font(TendrilFont.headline())
                .foregroundStyle(.secondary)
        }
        .animatedAppear(delay: 0)
    }

    // MARK: - Timer Ring

    private var timerRing: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(habitColor.opacity(0.10), lineWidth: 16)

            // Gradient progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [habitColor.opacity(0.5), habitColor, habitColor.opacity(0.8)],
                        center: .center,
                        startAngle: .degrees(0),
                        endAngle: .degrees(360)
                    ),
                    style: StrokeStyle(lineWidth: 16, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? .none : .easeInOut(duration: 0.3), value: progress)
                .shadow(color: habitColor.opacity(0.3), radius: 8, x: 0, y: 0)

            // Glow at progress tip
            if progress > 0.01, !isCompleted {
                Circle()
                    .fill(habitColor.opacity(0.5))
                    .frame(width: 20, height: 20)
                    .blur(radius: 8)
                    .offset(y: -ringSize / 2)
                    .rotationEffect(.degrees(360 * progress - 90))
                    .animation(reduceMotion ? .none : .easeInOut(duration: 0.3), value: progress)
            }

            // Tick marks
            ForEach(0 ..< 12, id: \.self) { i in
                Rectangle()
                    .fill(.primary.opacity(0.08))
                    .frame(width: 1, height: 8)
                    .offset(y: -(ringSize / 2 - 4))
                    .rotationEffect(.degrees(Double(i) * 30))
            }

            // Completion state
            if isCompleted {
                completionOverlay
            }
        }
        .frame(width: ringSize, height: ringSize)
        .animatedAppear(delay: 0.1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Timer progress: \(Int(progress * 100)) percent")
    }

    private var ringSize: CGFloat {
        UIScreen.main.bounds.width * 0.55
    }

    // MARK: - Completion Overlay

    private var completionOverlay: some View {
        VStack(spacing: TendrilSpacing.sm) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: largeTimerSize, weight: .light))
                .foregroundStyle(habitColor)
                .shadow(color: habitColor.opacity(0.3), radius: 8, x: 0, y: 4)
                .symbolEffect(.bounce, value: isCompleted)
                .accessibilityHidden(true)

            Text("Done!")
                .font(TendrilFont.title(.bold))
                .foregroundStyle(habitColor)
        }
        .transition(.scale(scale: 0.5).combined(with: .opacity))
    }

    // MARK: - Time Label

    private var timeLabel: some View {
        Text(String(format: "%02d:%02d", displayMinutes, displaySeconds))
            .font(.system(size: heroTimerSize, weight: .light, design: .rounded))
            .monospacedDigit()
            .foregroundStyle(isCompleted ? habitColor : .primary)
            .contentTransition(.numericText())
            .animation(reduceMotion ? .none : .easeInOut(duration: 0.15), value: remainingSeconds)
            .shadow(color: habitColor.opacity(0.1), radius: 4, x: 0, y: 2)
            .animatedAppear(delay: 0.15)
            .accessibilityLabel(timerAccessibilityLabel)
    }

    private var timerAccessibilityLabel: String {
        if isCompleted {
            return "Timer complete"
        }
        return "\(displayMinutes) minutes \(displaySeconds) seconds remaining"
    }

    // MARK: - Control Buttons

    private var controlButtons: some View {
        HStack(spacing: TendrilSpacing.xl) {
            // Reset
            Button {
                resetTimer()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .frame(width: 56, height: 56)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
                    )
            }
            .opacity(isRunning || isPaused || isCompleted ? 1 : 0.4)
            .disabled(!isRunning && !isPaused && !isCompleted)
            .accessibilityLabel("Reset timer")
            .accessibilityHint("Resets the timer to the original duration")

            // Start / Pause / Done
            if isCompleted {
                Button {
                    FeedbackManager.shared.buttonTap()
                    dismiss()
                } label: {
                    Text("Close")
                        .font(TendrilFont.headline())
                        .foregroundStyle(.white)
                        .frame(width: 140, height: 56)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [habitColor, habitColor.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: habitColor.opacity(0.35), radius: 12, x: 0, y: 6)
                        )
                }
                .accessibilityLabel("Close timer")
            } else {
                Button {
                    if isRunning {
                        pauseTimer()
                    } else {
                        startTimer()
                    }
                } label: {
                    Image(systemName: isRunning ? "pause.fill" : "play.fill")
                        .font(.title2)
                        .foregroundStyle(.white)
                        .frame(width: 72, height: 72)
                        .background(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [habitColor, habitColor.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .shadow(color: habitColor.opacity(0.35), radius: 12, x: 0, y: 6)
                        )
                }
                .buttonStyle(PrimaryCTAButtonStyle())
                .accessibilityLabel(isRunning ? "Pause timer" : "Start timer")
            }

            // Skip (complete early)
            Button {
                completeTimer()
            } label: {
                Image(systemName: "forward.end.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .frame(width: 56, height: 56)
                    .background(
                        Circle()
                            .fill(.ultraThinMaterial)
                            .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
                    )
            }
            .opacity(isCompleted ? 0 : (isRunning || isPaused ? 1 : 0.4))
            .disabled(!isRunning && !isPaused)
            .accessibilityLabel("Complete early")
            .accessibilityHint("Marks the habit as complete without finishing the timer")
        }
        .animatedAppear(delay: 0.2)
    }

    // MARK: - Timer Logic

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
    }

    private func startTimer() {
        FeedbackManager.shared.buttonTap()
        isRunning = true
        isPaused = false

        let currentMinute = displayMinutes

        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            Task { @MainActor in
                guard remainingSeconds > 0 else {
                    completeTimer()
                    return
                }

                remainingSeconds -= 1

                // Minute tick haptic
                let newMinute = Int(remainingSeconds) / 60
                if newMinute != currentMinute, newMinute != Int(totalDuration) / 60 {
                    minuteTick += 1
                    FeedbackManager.shared.light()
                }

                if remainingSeconds <= 0 {
                    completeTimer()
                }
            }
        }
    }

    private func pauseTimer() {
        FeedbackManager.shared.buttonTap()
        isRunning = false
        isPaused = true
        timer?.invalidate()
        timer = nil
    }

    private func resetTimer() {
        FeedbackManager.shared.buttonTap()
        isRunning = false
        isPaused = false
        isCompleted = false
        timer?.invalidate()
        timer = nil
        withAnimation(reduceMotion ? .none : TendrilSpring.bouncy) {
            remainingSeconds = totalDuration
        }
    }

    private func completeTimer() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        isPaused = false

        withAnimation(reduceMotion ? .none : TendrilSpring.bouncy) {
            remainingSeconds = 0
            isCompleted = true
        }

        // Auto-complete the habit
        if !habit.isCompletedToday {
            habit.toggleCompletion(for: .now, context: modelContext)
        }

        // Celebrate
        FeedbackManager.shared.celebrate()
        SoundManager.shared.playCelebration()
    }

    // MARK: - Background Support

    private func handleScenePhaseChange(from _: ScenePhase, to newPhase: ScenePhase) {
        switch newPhase {
        case .background:
            if isRunning {
                backgroundDate = Date()
            }
        case .active:
            if isRunning, let bgDate = backgroundDate {
                let elapsed = Date().timeIntervalSince(bgDate)
                remainingSeconds = max(0, remainingSeconds - elapsed)
                backgroundDate = nil

                if remainingSeconds <= 0 {
                    completeTimer()
                }
            }
        default:
            break
        }
    }
}

#Preview {
    let config = ModelConfiguration(isStoredInMemoryOnly: true)
    let container = try! ModelContainer(for: Habit.self, HabitCompletion.self, StreakFreeze.self, configurations: config)
    let habit = Habit(name: "Meditate", icon: "brain.head.profile", color: "lavender", hasDuration: true, targetDuration: 300)
    container.mainContext.insert(habit)

    return TimerView(habit: habit)
        .modelContainer(container)
}
