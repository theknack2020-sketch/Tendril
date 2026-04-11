import Foundation
import SwiftData

@Model
final class Habit {
    var id: UUID
    var name: String
    var icon: String
    var color: String
    var position: Int
    var isArchived: Bool
    var createdAt: Date

    @Relationship(deleteRule: .cascade, inverse: \HabitCompletion.habit)
    var completions: [HabitCompletion] = []

    @Relationship(deleteRule: .cascade, inverse: \StreakFreeze.habit)
    var freezes: [StreakFreeze] = []

    var freezesRemaining: Int = 0

    // MARK: - Timer Properties

    /// Whether this habit has a timed duration (meditation, reading, exercise)
    var hasDuration: Bool = false

    /// Target duration in seconds
    var targetDuration: TimeInterval = 0

    /// Display unit for the duration ("minutes" or "seconds")
    var durationType: String = "minutes"

    // MARK: - Time Block

    /// Persisted time-of-day grouping as the raw string form of ``TimeBlock``.
    /// Reads and writes should prefer ``timeBlockCase`` for type safety;
    /// this field remains a ``String`` so that existing SwiftData stores
    /// roundtrip without a schema migration.
    var timeBlock: String = "anytime"

    /// Type-safe accessor over the persisted ``timeBlock`` string.
    /// Invalid stored values silently fall back to ``TimeBlock/anytime``.
    var timeBlockCase: TimeBlock {
        get { TimeBlock(rawValue: timeBlock) ?? .anytime }
        set { timeBlock = newValue.rawValue }
    }

    // MARK: - HealthKit Properties

    /// The HealthKit metric key (e.g. "stepCount", "dietaryWater"). Nil means manual habit.
    var healthKitType: String?

    /// The goal value for auto-completion (e.g. 10000 steps, 2000 mL water).
    var healthKitGoal: Double = 0

    /// Whether this habit auto-completes via HealthKit data.
    var isHealthKitLinked: Bool {
        healthKitType != nil
    }

    init(
        name: String,
        icon: String = "circle.fill",
        color: String = "sage",
        position: Int = 0,
        hasDuration: Bool = false,
        targetDuration: TimeInterval = 0,
        healthKitType: String? = nil,
        healthKitGoal: Double = 0
    ) {
        id = UUID()
        self.name = name
        self.icon = icon
        self.color = color
        self.position = position
        isArchived = false
        createdAt = Date()
        self.hasDuration = hasDuration
        self.targetDuration = targetDuration
        durationType = "minutes"
        self.healthKitType = healthKitType
        self.healthKitGoal = healthKitGoal
    }

    // MARK: - Completion Helpers

    func isCompletedOn(_ date: Date) -> Bool {
        let calendar = Calendar.current
        return completions.contains { calendar.isDate($0.date, inSameDayAs: date) }
    }

    var isCompletedToday: Bool {
        isCompletedOn(Date())
    }

    func toggleCompletion(for date: Date, context: ModelContext) {
        let calendar = Calendar.current
        if let existing = completions.first(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
            context.delete(existing)
        } else {
            let completion = HabitCompletion(habit: self, date: date)
            context.insert(completion)
        }
    }

    // MARK: - Streak Helpers

    private var completionDates: [Date] {
        completions.map(\.date)
    }

    var currentStreak: Int {
        let frozenDates = freezes.map(\.usedDate)
        return StreakCalculator.currentStreak(completionDates: completionDates, frozenDates: frozenDates)
    }

    func useFreeze(for date: Date, context: ModelContext) -> Bool {
        guard freezesRemaining > 0 else { return false }
        let freeze = StreakFreeze(habit: self, date: date)
        context.insert(freeze)
        freezesRemaining -= 1
        return true
    }

    var longestStreak: Int {
        StreakCalculator.longestStreak(completionDates: completionDates)
    }

    var consistency: Double {
        StreakCalculator.consistency(completionDates: completionDates, since: createdAt)
    }

    // MARK: - Duration Helpers

    /// Formatted duration string for display (e.g. "5:00")
    var formattedDuration: String {
        let minutes = Int(targetDuration) / 60
        let seconds = Int(targetDuration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
