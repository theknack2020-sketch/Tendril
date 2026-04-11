import Foundation
import SwiftData
@testable import Tendril
import Testing

/// Unit tests for the ``Habit`` SwiftData model. Uses an in-memory
/// `ModelContainer` so tests are fully deterministic and never touch the
/// app's real store.
@MainActor
struct HabitModelTests {
    private let container: ModelContainer
    private let context: ModelContext

    init() throws {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try ModelContainer(
            for: Habit.self, HabitCompletion.self, StreakFreeze.self,
            configurations: config
        )
        context = ModelContext(container)
    }

    // MARK: - Defaults

    @Test("New habit has the expected default property values")
    func defaultValuesAreCorrect() {
        let habit = Habit(name: "Meditate")
        #expect(habit.name == "Meditate")
        #expect(habit.icon == "circle.fill")
        #expect(habit.color == "sage")
        #expect(habit.isArchived == false)
        #expect(habit.hasDuration == false)
        #expect(habit.targetDuration == 0)
        #expect(habit.timeBlock == "anytime")
        #expect(habit.timeBlockCase == .anytime)
        #expect(habit.freezesRemaining == 0)
        #expect(habit.isHealthKitLinked == false)
    }

    @Test("Duration habit preserves hasDuration + targetDuration")
    func durationHabitRetainsTimerFields() {
        let habit = Habit(
            name: "Read",
            hasDuration: true,
            targetDuration: 600
        )
        #expect(habit.hasDuration)
        #expect(habit.targetDuration == 600)
        #expect(habit.formattedDuration == "10:00")
    }

    // MARK: - timeBlockCase accessor

    @Test("timeBlockCase getter reflects the stored raw string")
    func timeBlockCaseReadsRawString() {
        let habit = Habit(name: "Run")
        habit.timeBlock = "morning"
        #expect(habit.timeBlockCase == .morning)
    }

    @Test("timeBlockCase setter roundtrips through the raw string")
    func timeBlockCaseWriteRoundtrips() {
        let habit = Habit(name: "Stretch")
        habit.timeBlockCase = .evening
        #expect(habit.timeBlock == "evening")
        #expect(habit.timeBlockCase == .evening)
    }

    @Test("timeBlockCase falls back to .anytime when raw string is invalid")
    func timeBlockCaseFallsBackOnInvalidRaw() {
        let habit = Habit(name: "Oddball")
        habit.timeBlock = "lunchtime" // not a valid TimeBlock rawValue
        #expect(habit.timeBlockCase == .anytime)
    }

    // MARK: - Completion helpers

    @Test("isCompletedOn returns false before any completion is inserted")
    func isCompletedOnWithoutCompletion() {
        let habit = Habit(name: "Water")
        context.insert(habit)
        #expect(habit.isCompletedOn(.now) == false)
        #expect(habit.isCompletedToday == false)
    }

    @Test("toggleCompletion adds then removes today's completion")
    func toggleCompletionAddsThenRemoves() throws {
        let habit = Habit(name: "Pushups")
        context.insert(habit)
        try context.save()

        habit.toggleCompletion(for: .now, context: context)
        try context.save()
        #expect(habit.isCompletedToday)

        habit.toggleCompletion(for: .now, context: context)
        try context.save()
        #expect(habit.isCompletedToday == false)
    }

    @Test("isCompletedOn treats a specific past date independently of today")
    func isCompletedOnPastDate() {
        let habit = Habit(name: "Journal")
        context.insert(habit)
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: .now) ?? .now

        habit.toggleCompletion(for: yesterday, context: context)

        #expect(habit.isCompletedOn(yesterday))
        #expect(habit.isCompletedToday == false)
    }

    // MARK: - Freeze

    @Test("useFreeze decrements remaining count and records the freeze")
    func useFreezeDecrementsAndRecords() {
        let habit = Habit(name: "Yoga")
        habit.freezesRemaining = 2
        context.insert(habit)

        let consumed = habit.useFreeze(for: .now, context: context)
        #expect(consumed)
        #expect(habit.freezesRemaining == 1)
    }

    @Test("useFreeze fails when no freezes remain")
    func useFreezeFailsWhenDepleted() {
        let habit = Habit(name: "Yoga")
        habit.freezesRemaining = 0
        context.insert(habit)

        #expect(habit.useFreeze(for: .now, context: context) == false)
        #expect(habit.freezesRemaining == 0)
    }
}
