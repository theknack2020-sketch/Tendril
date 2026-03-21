import Foundation
import SwiftData

@Model
final class StreakFreeze {
    var id: UUID
    var usedDate: Date
    var habit: Habit?

    init(habit: Habit, date: Date = .now) {
        self.id = UUID()
        self.usedDate = Calendar.current.startOfDay(for: date)
        self.habit = habit
    }
}
