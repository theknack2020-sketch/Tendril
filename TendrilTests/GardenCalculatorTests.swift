import Foundation
import SwiftData
@testable import Tendril
import Testing

/// Unit tests for ``GardenCalculator`` and the stage-mapping logic on
/// ``GardenStage``. Boundaries are especially important since the stage
/// buckets are half-open ranges (`0.25..<0.50`, etc.).
struct GardenCalculatorTests {
    // MARK: - GardenStage.from(consistency:)

    // swiftlint:disable trailing_comma
    @Test(
        "Consistency maps to the expected garden stage",
        arguments: [
            (0.0, GardenStage.barren),
            (0.10, GardenStage.barren),
            (0.2499, GardenStage.barren),
            (0.25, GardenStage.sprouting),
            (0.35, GardenStage.sprouting),
            (0.4999, GardenStage.sprouting),
            (0.50, GardenStage.growing),
            (0.60, GardenStage.growing),
            (0.7499, GardenStage.growing),
            (0.75, GardenStage.flourishing),
            (0.90, GardenStage.flourishing),
            (1.00, GardenStage.flourishing),
        ]
    )
    func stageForConsistency(value: Double, expected: GardenStage) {
        #expect(GardenStage.from(consistency: value) == expected)
    }

    // swiftlint:enable trailing_comma

    // MARK: - GardenCalculator.calculateStage

    @Test("No habits returns .barren stage")
    func noHabitsReturnsBarren() {
        #expect(GardenCalculator.calculateStage(habits: []) == .barren)
    }

    @Test("Single habit with full consistency returns .flourishing")
    func singleFullyCompletedHabitReturnsFlourishing() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let habit = Habit(name: "Read")
        context.insert(habit)

        // One completion on createdAt day -> consistency == 1.0
        let completion = HabitCompletion(habit: habit, date: habit.createdAt)
        context.insert(completion)

        #expect(GardenCalculator.calculateStage(habits: [habit]) == .flourishing)
    }

    @Test("Habits with zero completions collapse to .barren")
    func zeroCompletionHabitsReturnBarren() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let habits = [Habit(name: "A"), Habit(name: "B")]
        for habit in habits {
            context.insert(habit)
        }

        #expect(GardenCalculator.calculateStage(habits: habits) == .barren)
    }

    // MARK: - todayProgress

    @Test("todayProgress is zero when no habits exist")
    func todayProgressEmpty() {
        #expect(GardenCalculator.todayProgress(habits: []) == 0)
    }

    @Test("todayProgress is 1.0 when every habit is completed today")
    func todayProgressFullyCompleted() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let habit = Habit(name: "Meditate")
        context.insert(habit)
        context.insert(HabitCompletion(habit: habit, date: .now))

        #expect(GardenCalculator.todayProgress(habits: [habit]) == 1.0)
    }

    @Test("todayProgress is 0.5 when half of the habits are completed today")
    func todayProgressPartial() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let done = Habit(name: "Done")
        let pending = Habit(name: "Pending")
        context.insert(done)
        context.insert(pending)
        context.insert(HabitCompletion(habit: done, date: .now))

        let progress = GardenCalculator.todayProgress(habits: [done, pending])
        #expect(progress == 0.5)
    }

    // MARK: - Helpers

    private func makeContainer() throws -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try ModelContainer(
            for: Habit.self, HabitCompletion.self, StreakFreeze.self,
            configurations: config
        )
    }
}
