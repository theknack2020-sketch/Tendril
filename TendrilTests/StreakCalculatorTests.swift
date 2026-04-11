import Foundation
@testable import Tendril
import Testing

/// Unit tests for ``StreakCalculator`` covering current-streak, longest-streak,
/// and consistency calculations. Dates are constructed relative to
/// `Calendar.current.startOfDay(for: .now)` so the suite remains stable across
/// time zones and daylight-savings boundaries.
struct StreakCalculatorTests {
    private let calendar = Calendar.current
    private let today: Date

    init() {
        today = Calendar.current.startOfDay(for: .now)
    }

    // MARK: - Helpers

    /// Returns a date `offset` days away from today, normalized to the start
    /// of day. Negative offsets walk backwards in time.
    private func day(_ offset: Int) -> Date {
        calendar.date(byAdding: .day, value: offset, to: today) ?? today
    }

    // MARK: - currentStreak

    @Test("Empty completion list yields streak 0")
    func emptyCompletionsReturnsZero() {
        #expect(StreakCalculator.currentStreak(completionDates: []) == 0)
    }

    @Test("Single completion today yields streak 1")
    func singleCompletionTodayReturnsOne() {
        #expect(StreakCalculator.currentStreak(completionDates: [today]) == 1)
    }

    @Test("Seven consecutive daily completions yield streak 7")
    func sevenConsecutiveDaysReturnsSeven() {
        let dates = (0 ..< 7).map { day(-$0) }
        #expect(StreakCalculator.currentStreak(completionDates: dates) == 7)
    }

    @Test("Streak starting yesterday still counts")
    func streakEndingYesterdayIsValid() {
        // today missing, yesterday + day before present -> streak 2
        let dates = [day(-1), day(-2)]
        #expect(StreakCalculator.currentStreak(completionDates: dates) == 2)
    }

    @Test("Gap older than one day does not break the fresh streak")
    func gapOlderThanRecentStreakIsIgnored() {
        // Completions: today, yesterday — plus an isolated completion 10 days ago.
        // Current streak should be 2 (gap breaks traversal at sorted[2]).
        let dates = [today, day(-1), day(-10)]
        #expect(StreakCalculator.currentStreak(completionDates: dates) == 2)
    }

    @Test("Frozen day mid-streak keeps the streak continuous")
    func frozenDayBridgesStreak() {
        // Completions today + two days ago, freeze yesterday -> streak 3
        let completions = [today, day(-2)]
        let freezes = [day(-1)]
        let streak = StreakCalculator.currentStreak(
            completionDates: completions,
            frozenDates: freezes
        )
        #expect(streak == 3)
    }

    @Test("Completion older than yesterday starts from zero")
    func staleCompletionsReturnZero() {
        // Latest completion is 2 days ago -> daysDiff > 1 -> 0.
        let dates = [day(-2), day(-3), day(-4)]
        #expect(StreakCalculator.currentStreak(completionDates: dates) == 0)
    }

    // MARK: - longestStreak

    @Test("Longest streak across full history ignores current gap")
    func longestStreakFindsHistoricalBest() {
        // 5-day run ending 20 days ago, 2-day run ending today.
        var dates: [Date] = []
        for offset in 18 ... 22 {
            dates.append(day(-offset))
        }
        dates.append(contentsOf: [today, day(-1)])
        #expect(StreakCalculator.longestStreak(completionDates: dates) == 5)
    }

    @Test("Longest streak with duplicates deduplicates correctly")
    func longestStreakDeduplicates() {
        // Three completions all on the same day -> longest streak 1.
        let dates = [today, today, today]
        #expect(StreakCalculator.longestStreak(completionDates: dates) == 1)
    }

    @Test("Longest streak returns 0 for empty input")
    func longestStreakEmptyReturnsZero() {
        #expect(StreakCalculator.longestStreak(completionDates: []) == 0)
    }

    // MARK: - consistency

    @Test("Consistency equals 1.0 when every day since createdAt is completed")
    func consistencyAllDaysCompleted() {
        let dates = [today, day(-1), day(-2)]
        let created = day(-2)
        let value = StreakCalculator.consistency(completionDates: dates, since: created)
        #expect(value == 1.0)
    }

    @Test("Consistency equals 0.5 when half of the days are completed")
    func consistencyHalfDaysCompleted() {
        // 4 days since creation, 2 unique completions -> 0.5
        let dates = [today, day(-2)]
        let created = day(-3)
        let value = StreakCalculator.consistency(completionDates: dates, since: created)
        #expect(value == 0.5)
    }

    @Test("Consistency is never zero for same-day creation with one completion")
    func consistencySameDayCreation() {
        let value = StreakCalculator.consistency(
            completionDates: [today],
            since: today
        )
        #expect(value == 1.0)
    }
}
