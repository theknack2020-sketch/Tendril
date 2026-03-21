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

    init(
        name: String,
        icon: String = "circle.fill",
        color: String = "sage",
        position: Int = 0
    ) {
        self.id = UUID()
        self.name = name
        self.icon = icon
        self.color = color
        self.position = position
        self.isArchived = false
        self.createdAt = Date()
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
}
