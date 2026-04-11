import SwiftData
import SwiftUI
import TipKit

@main
struct TendrilApp: App {
    let modelContainer: ModelContainer

    init() {
        // TelemetryDeck — privacy-first analytics & crash reporting
        TelemetryService.initialize()

        // TipKit — feature discovery. Must run before any view with
        // .popoverTip renders, so configure here in App.init.
        try? Tips.configure([
            .displayFrequency(.daily),
            .datastoreLocation(.applicationDefault),
        ])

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

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    private var isDemoMode: Bool {
        CommandLine.arguments.contains("-DEMO_MODE")
    }

    var body: some Scene {
        WindowGroup {
            if isDemoMode || hasCompletedOnboarding {
                ContentView()
                    .environment(\.appTheme, ThemeManager.shared.currentTheme)
                    .onAppear {
                        SubscriptionManager.shared.start()
                        TelemetryService.appLaunched()
                    }
                    .task {
                        if isDemoMode {
                            let context = modelContainer.mainContext
                            let count = (try? context.fetchCount(FetchDescriptor<Habit>())) ?? 0
                            if count == 0 {
                                DemoDataGenerator.populate(context: context)
                            }
                        }
                    }
            } else {
                OnboardingView(isShowing: showOnboardingBinding)
                    .environment(\.appTheme, ThemeManager.shared.currentTheme)
            }
        }
        .modelContainer(modelContainer)
    }

    /// Binding that writes to @AppStorage when onboarding is dismissed
    private var showOnboardingBinding: Binding<Bool> {
        Binding(
            get: { !hasCompletedOnboarding },
            set: { isShowing in
                if !isShowing {
                    hasCompletedOnboarding = true
                }
            }
        )
    }
}
