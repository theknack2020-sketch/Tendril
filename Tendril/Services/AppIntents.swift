import AppIntents
import SwiftData
import SwiftUI

// MARK: - Complete Habit Intent

struct CompleteHabitIntent: AppIntent {
    static let title: LocalizedStringResource = "Complete Habit"
    static let description = IntentDescription("Mark a habit as completed for today.")
    static let openAppWhenRun = false

    @Parameter(title: "Habit")
    var habit: HabitEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Complete \(\.$habit)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let container = try ModelContainer(for: Habit.self, HabitCompletion.self, StreakFreeze.self)
        let context = container.mainContext

        let habitID = habit.id
        let descriptor = FetchDescriptor<Habit>(predicate: #Predicate { $0.id == habitID })

        guard let foundHabit = try context.fetch(descriptor).first else {
            return .result(dialog: "Couldn't find that habit.")
        }

        if foundHabit.isCompletedToday {
            return .result(dialog: "\(foundHabit.name) is already done today. Great job! 🌱")
        }

        foundHabit.toggleCompletion(for: .now, context: context)
        try context.save()

        let completionDates = foundHabit.completions.map(\.date)
        let frozenDates = foundHabit.freezes.map(\.usedDate)
        let streak = StreakCalculator.currentStreak(completionDates: completionDates, frozenDates: frozenDates)
        return .result(dialog: "\(foundHabit.name) completed! \(streak)-day streak 🔥")
    }
}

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

// MARK: - Habit Entity

struct HabitEntity: AppEntity {
    static let defaultQuery = HabitEntityQuery()
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Habit"

    var id: UUID
    var name: String
    var icon: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }

    init(from habit: Habit) {
        id = habit.id
        name = habit.name
        icon = habit.icon
    }
}

// MARK: - Habit Entity Query

struct HabitEntityQuery: EntityQuery {
    @MainActor
    func entities(for identifiers: [UUID]) async throws -> [HabitEntity] {
        let container = try ModelContainer(for: Habit.self, HabitCompletion.self, StreakFreeze.self)
        let context = container.mainContext
        let descriptor = FetchDescriptor<Habit>(predicate: #Predicate { !$0.isArchived })
        let habits = try context.fetch(descriptor)
        return habits
            .filter { identifiers.contains($0.id) }
            .map { HabitEntity(from: $0) }
    }

    @MainActor
    func suggestedEntities() async throws -> [HabitEntity] {
        let container = try ModelContainer(for: Habit.self, HabitCompletion.self, StreakFreeze.self)
        let context = container.mainContext
        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate { !$0.isArchived },
            sortBy: [SortDescriptor(\Habit.position)]
        )
        let habits = try context.fetch(descriptor)
        return habits.map { HabitEntity(from: $0) }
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
