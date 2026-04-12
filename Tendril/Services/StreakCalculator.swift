import Foundation

enum StreakCalculator {
    /// Calculate the current streak for a habit ending today or yesterday.
    /// Frozen dates count as "completed" for streak continuity.
    static func currentStreak(completionDates: [Date], frozenDates: [Date] = []) -> Int {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        // Combine completions and freezes
        let allDates = completionDates + frozenDates
        guard !allDates.isEmpty else { return 0 }

        // Normalize, deduplicate, sort descending
        let sorted = Set(allDates.map { calendar.startOfDay(for: $0) }).sorted(by: >)

        // Must start from today or yesterday
        guard let first = sorted.first else { return 0 }
        let daysDiff = calendar.dateComponents([.day], from: first, to: today).day ?? 0
        guard daysDiff <= 1 else { return 0 }

        var streak = 1
        for i in 1 ..< sorted.count {
            let diff = calendar.dateComponents([.day], from: sorted[i], to: sorted[i - 1]).day ?? 0
            if diff == 1 {
                streak += 1
            } else {
                break
            }
        }

        return streak
    }

    /// Calculate the longest streak ever for a habit.
    static func longestStreak(completionDates: [Date]) -> Int {
        guard !completionDates.isEmpty else { return 0 }

        let calendar = Calendar.current

        let sorted = completionDates
            .map { calendar.startOfDay(for: $0) }
            .sorted()

        // Remove duplicates
        var unique: [Date] = []
        for date in sorted {
            if unique.last != date { unique.append(date) }
        }

        var longest = 1
        var current = 1

        for i in 1 ..< unique.count {
            let diff = calendar.dateComponents([.day], from: unique[i - 1], to: unique[i]).day ?? 0
            if diff == 1 {
                current += 1
                longest = max(longest, current)
            } else {
                current = 1
            }
        }

        return longest
    }

    /// Calculate consistency percentage (completions / days since creation).
    /// Clamped to 0…1 so backdated completions (iCloud sync, demo data,
    /// or timezone edge cases) never produce values above 100%.
    static func consistency(completionDates: [Date], since createdAt: Date) -> Double {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: createdAt)
        let today = calendar.startOfDay(for: .now)

        let totalDays = max(1, (calendar.dateComponents([.day], from: start, to: today).day ?? 0) + 1)

        let uniqueDays = Set(completionDates.map { calendar.startOfDay(for: $0) }).count

        return min(Double(uniqueDays) / Double(totalDays), 1.0)
    }
}
