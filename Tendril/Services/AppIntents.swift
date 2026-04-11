import AppIntents
import SwiftData
import SwiftUI

// NOTE: `CompleteHabitIntent`, `HabitEntity`, and `HabitEntityQuery` live in
// `CompleteHabitIntent.swift` because they are shared with the widget target.
// This file contains only main-app-only intents and the `AppShortcutsProvider`.

// MARK: - Show Streak Intent

struct ShowStreakIntent: AppIntent {
    static let title: LocalizedStringResource = "Show My Streaks"
    static let description = IntentDescription("See your current habit streaks.")
    static let openAppWhenRun = false

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: Habit.self, HabitCompletion.self, StreakFreeze.self)
        let context = container.mainContext

        let descriptor = FetchDescriptor<Habit>(predicate: #Predicate { !$0.isArchived })
        let habits = try context.fetch(descriptor)

        guard !habits.isEmpty else {
            return .result(dialog: "No habits yet. Open Tendril to create your first one! 🌱")
        }

        let lines = habits.prefix(5).map { habit in
            let completionDates = habit.completions.map(\.date)
            let frozenDates = habit.freezes.map(\.usedDate)
            let streak = StreakCalculator.currentStreak(completionDates: completionDates, frozenDates: frozenDates)
            let done = habit.isCompletedToday ? "✅" : "⬜"
            return "\(done) \(habit.name): \(streak)-day streak"
        }

        let summary = lines.joined(separator: "\n")
        let completedCount = habits.filter(\.isCompletedToday).count
        return .result(dialog: "\(completedCount)/\(habits.count) done today\n\(summary)")
    }
}

// MARK: - App Shortcuts Provider

struct TendrilShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: CompleteHabitIntent(),
            phrases: [
                "Complete \(\.$habit) in \(.applicationName)",
                "Log \(\.$habit) in \(.applicationName)",
                "Mark \(\.$habit) done in \(.applicationName)",
                "Check off \(\.$habit) in \(.applicationName)",
            ],
            shortTitle: "Complete Habit",
            systemImageName: "checkmark.circle.fill"
        )

        AppShortcut(
            intent: ShowStreakIntent(),
            phrases: [
                "Show my streaks in \(.applicationName)",
                "How are my habits in \(.applicationName)",
                "Show my progress in \(.applicationName)",
            ],
            shortTitle: "Show Streaks",
            systemImageName: "flame.fill"
        )
    }

    static let shortcutTileColor: ShortcutTileColor = .lime
}
