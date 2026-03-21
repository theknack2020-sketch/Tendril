import SwiftUI
import SwiftData

@main
struct TendrilApp: App {
    let modelContainer: ModelContainer

    init() {
        let schema = Schema([Habit.self, HabitCompletion.self])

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
                allowsSave: true
            )
        } else {
            modelConfiguration = ModelConfiguration(schema: schema)
        }

        do {
            modelContainer = try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Failed to initialize ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    SubscriptionManager.shared.start()
                }
        }
        .modelContainer(modelContainer)
    }
}
