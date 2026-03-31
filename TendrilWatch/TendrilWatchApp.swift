import SwiftData
import SwiftUI

@main
struct TendrilWatchApp: App {
    let modelContainer: ModelContainer

    init() {
        let schema = Schema([Habit.self, HabitCompletion.self, StreakFreeze.self])

        let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.ufuk.tendril"
        )

        let modelConfiguration: ModelConfiguration
        if let groupURL {
            let dbURL = groupURL.appendingPathComponent("Tendril.sqlite")
            modelConfiguration = ModelConfiguration(
                "Tendril",
                schema: schema,
                url: dbURL,
                allowsSave: true,
                cloudKitDatabase: .automatic
            )
        } else {
            modelConfiguration = ModelConfiguration(
                schema: schema,
                cloudKitDatabase: .automatic
            )
        }

        do {
            modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            WatchTodayView()
        }
        .modelContainer(modelContainer)
    }
}
