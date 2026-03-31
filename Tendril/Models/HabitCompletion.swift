import Foundation
import SwiftData

@Model
final class HabitCompletion {
    var id: UUID
    var date: Date
    var completedAt: Date

    /// Mood after completing the habit: "great", "good", "okay", "low", or nil (not recorded)
    var mood: String?

    var habit: Habit?

    init(habit: Habit, date: Date = .now) {
        self.id = UUID()
        self.date = Calendar.current.startOfDay(for: date)
        self.completedAt = Date()
        self.habit = habit
    }
}
