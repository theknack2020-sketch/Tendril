import OSLog
import SwiftData
import SwiftUI
import TipKit

// MARK: - Deep Link Routing

/// Notification.Name used to broadcast deep-link routing requests from the
/// `.onOpenURL` handler to `ContentView`, which owns the tab selection state.
/// Widget taps and `tendril://` URLs post this notification; the view observes
/// it and updates `selectedTab` accordingly.
extension Notification.Name {
    static let tendrilDeepLink = Notification.Name("TendrilDeepLinkNotification")
}

/// Key used inside `Notification.userInfo` to carry the target ``AppTab``
/// raw value. `ContentView` reads this key and updates its `selectedTab` state.
enum TendrilDeepLinkKey {
    static let destination = "destination"
}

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

    /// Tracks the current scene phase so we can schedule the lapsed-user
    /// re-engagement notification pipeline when the app moves to background
    /// and cancel it when the user returns. This is the app-side half of
    /// `NotificationManager.scheduleLapsedReEngage()`.
    @Environment(\.scenePhase) private var scenePhase

    private var isDemoMode: Bool {
        CommandLine.arguments.contains("-DEMO_MODE")
    }

    private static let deepLinkLogger = Logger(
        subsystem: "com.ufuk.tendril",
        category: "deeplink"
    )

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
                    .onOpenURL { url in
                        handleDeepLink(url)
                    }
            } else {
                OnboardingView(isShowing: showOnboardingBinding)
                    .environment(\.appTheme, ThemeManager.shared.currentTheme)
            }
        }
        .modelContainer(modelContainer)
        .onChange(of: scenePhase) { _, newPhase in
            handleScenePhaseChange(newPhase)
        }
    }

    /// Routes scene phase transitions to the lapsed re-engagement pipeline.
    /// `.background` → schedule day-2 / day-7 / day-14 reminders.
    /// `.active` → cancel any pending lapsed reminders (the user came back).
    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .background:
            Task { @MainActor in
                await NotificationManager.shared.handleAppDidEnterBackground()
            }
        case .active:
            NotificationManager.shared.cancelLapsedReEngage()
        case .inactive:
            break
        @unknown default:
            break
        }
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

    // MARK: - Deep Link Handling

    /// Handles `tendril://` URLs fired from widgets, Shortcuts, Siri, or Spotlight.
    ///
    /// Supported URLs:
    /// - `tendril://today`                  → switches to Today tab
    /// - `tendril://garden`                 → switches to Garden tab
    /// - `tendril://stats`                  → switches to Stats tab
    /// - `tendril://stats/achievements`     → switches to Stats tab (achievements section planned v2.1)
    /// - `tendril://habit/<uuid>`           → opens the Today tab (habit detail navigation planned v2.1)
    /// - `tendril://settings`               → switches to Settings tab
    ///
    /// Routing is performed by posting ``Notification.Name/tendrilDeepLink`` with a
    /// target ``AppTab`` raw value in `userInfo`. `ContentView` listens and mutates
    /// its `selectedTab` state, keeping `App`-level scope minimal.
    private func handleDeepLink(_ url: URL) {
        guard url.scheme == "tendril" else {
            Self.deepLinkLogger.warning("Ignoring unsupported URL scheme: \(url.scheme ?? "nil", privacy: .public)")
            return
        }

        let host = url.host?.lowercased() ?? ""
        Self.deepLinkLogger.info("Received deep link host=\(host, privacy: .public) path=\(url.path, privacy: .public)")

        let destination: AppTab
        switch host {
        case "today", "habit":
            destination = .today
        case "garden":
            destination = .garden
        case "stats":
            destination = .stats
        case "settings":
            destination = .settings
        default:
            Self.deepLinkLogger.warning("Unknown deep link host: \(host, privacy: .public) — defaulting to Today")
            destination = .today
        }

        NotificationCenter.default.post(
            name: .tendrilDeepLink,
            object: nil,
            userInfo: [TendrilDeepLinkKey.destination: destination.rawValue]
        )
    }
}
