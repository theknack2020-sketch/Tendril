import SwiftData
import Foundation

/// Generates realistic demo data for screenshots and previews.
/// Only used when launched with -DEMO_MODE argument.
enum DemoDataGenerator {

    @MainActor
    static func populate(context: ModelContext) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        // Demo habits with realistic history
        let habits: [(name: String, icon: String, color: String, daysBack: Int, skipDays: Set<Int>)] = [
            ("Meditate", "sun.max", "sage", 28, [5, 12, 19]),
            ("Read 20 min", "book", "ocean", 21, [3, 8, 15]),
            ("Drink Water", "drop", "lavender", 35, [2, 9, 16, 23]),
            ("Exercise", "figure.walk", "terracotta", 14, [4, 11]),
            ("Journal", "pencil.and.outline", "amber", 7, [])
        ]

        for (index, h) in habits.enumerated() {
            let habit = Habit(
                name: h.name,
                icon: h.icon,
                color: h.color,
                position: index
            )
            context.insert(habit)

            // Create completions going back daysBack
            for dayOffset in 0..<h.daysBack {
                if h.skipDays.contains(dayOffset) { continue }
                if let date = calendar.date(byAdding: .day, value: -dayOffset, to: today) {
                    let completion = HabitCompletion(habit: habit, date: date)
                    context.insert(completion)
                }
            }
        }

        try? context.save()
    }
}
