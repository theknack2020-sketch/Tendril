import AppIntents
import OSLog
import SwiftData
import SwiftUI
import WidgetKit

// MARK: - Complete Habit Intent

//
// Shared between the main app (for Siri / Shortcuts) and the widget extension
// (for in-place home-screen habit completion via `Button(intent:)`).
//
// Used by:
// 1. Siri / Shortcuts — resolved via the ``HabitEntity`` parameter
// 2. Widgets (iOS 17+) — constructed with ``init(habitID:)`` convenience init
//    from `TendrilWidget`, passing the String UUID directly so the widget
//    extension doesn't need to materialize a full `AppEntity`
//
// Both paths land in ``perform()``, which prefers `habitIDString` when present
// (widget path) and falls back to `habit.id` (Shortcuts path).

private let completeHabitIntentLogger = Logger(
    subsystem: "com.ufuk.tendril",
    category: "appintent.complete"
)

struct CompleteHabitIntent: AppIntent {
    static let title: LocalizedStringResource = "Complete Habit"
    static let description = IntentDescription("Mark a habit as completed for today.")
    static let openAppWhenRun = false

    @Parameter(title: "Habit")
    var habit: HabitEntity?

    /// Raw UUID string used by the widget path. Widgets call
    /// `CompleteHabitIntent(habitID: habit.id.uuidString)` so they don't need
    /// to build a full `HabitEntity` inside the extension process.
    @Parameter(title: "Habit ID")
    var habitIDString: String?

    init() {}

    /// Widget-friendly initializer. Constructs an intent that carries only the
    /// raw habit UUID string; `perform()` resolves it against the shared App
    /// Group SwiftData container.
    init(habitID: String) {
        habitIDString = habitID
    }

    static var parameterSummary: some ParameterSummary {
        Summary("Complete \(\.$habit)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        // Resolve the target habit ID. Widget path populates `habitIDString`;
        // Shortcuts / Siri path populates `habit`.
        let targetID: UUID? = {
            if let habitIDString, let parsed = UUID(uuidString: habitIDString) {
                return parsed
            }
            return habit?.id
        }()

        guard let targetID else {
            completeHabitIntentLogger.warning("CompleteHabitIntent invoked with no habit reference")
            return .result(dialog: "No habit specified.")
        }

        // Use the shared App Group container so the widget extension and the
        // main app see the same SwiftData store.
        let container = try Self.makeSharedContainer()
        let context = ModelContext(container)

        let descriptor = FetchDescriptor<Habit>(predicate: #Predicate { $0.id == targetID })

        guard let foundHabit = try context.fetch(descriptor).first else {
            let idString = targetID.uuidString
            completeHabitIntentLogger.warning("CompleteHabitIntent: habit not found id=\(idString, privacy: .public)")
            return .result(dialog: "Couldn't find that habit.")
        }

        if foundHabit.isCompletedToday {
            // Still refresh widgets — the user may have tapped from a stale
            // snapshot and we want the visible checkmark to catch up.
            WidgetCenter.shared.reloadAllTimelines()
            return .result(dialog: "\(foundHabit.name) is already done today. Great job! 🌱")
        }

        foundHabit.toggleCompletion(for: .now, context: context)
        if context.hasChanges {
            try context.save()
        }

        // Kick the widget timeline so the home-screen checkmark reflects the
        // new state without waiting for the next periodic reload.
        WidgetCenter.shared.reloadAllTimelines()

        let completionDates = foundHabit.completions.map(\.date)
        let frozenDates = foundHabit.freezes.map(\.usedDate)
        let streak = StreakCalculator.currentStreak(
            completionDates: completionDates,
            frozenDates: frozenDates
        )
        return .result(dialog: "\(foundHabit.name) completed! \(streak)-day streak 🔥")
    }

    /// Builds a `ModelContainer` pointing at the shared App Group SQLite store
    /// so both the main app and the widget extension read/write the same data.
    /// Falls back to the default container if the App Group is unavailable
    /// (e.g. in simulator previews or when entitlements are missing).
    @MainActor
    private static func makeSharedContainer() throws -> ModelContainer {
        let schema = Schema([Habit.self, HabitCompletion.self, StreakFreeze.self])

        if let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.ufuk.tendril"
        ) {
            let dbURL = groupURL.appendingPathComponent("Tendril.sqlite")
            let config = ModelConfiguration(
                "Tendril",
                schema: schema,
                url: dbURL,
                allowsSave: true
            )
            return try ModelContainer(for: schema, configurations: [config])
        }

        return try ModelContainer(for: Habit.self, HabitCompletion.self, StreakFreeze.self)
    }
}

// MARK: - Habit Entity (shared by widget + app)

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
