import ActivityKit
import Foundation

/// Attributes for the daily habit progress Live Activity
struct HabitProgressAttributes: ActivityAttributes {
    /// Static data — set once when activity starts
    let totalHabits: Int
    let habitNames: [String]

    /// Dynamic state — updated as habits are completed
    struct ContentState: Codable, Hashable {
        let completedCount: Int
        let lastCompletedHabit: String?
        let currentStreak: Int
    }
}
