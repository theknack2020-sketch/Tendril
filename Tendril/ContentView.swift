import SwiftData
import SwiftUI

// MARK: - App Tab

/// Top-level destinations for the app. Used by both the compact `TabView`
/// and the regular-width `NavigationSplitView` so iPad landscape surfaces
/// get a sidebar-driven layout instead of scaled iPhone chrome.
enum AppTab: Int, CaseIterable, Identifiable, Hashable {
    case today
    case garden
    case stats
    case settings

    var id: Int {
        rawValue
    }

    var titleKey: LocalizedStringResource {
        switch self {
        case .today: "today"
        case .garden: "feature_garden"
        case .stats: "stats"
        case .settings: "settings"
        }
    }

    var systemImage: String {
        switch self {
        case .today: "leaf.fill"
        case .garden: "tree.fill"
        case .stats: "chart.bar.fill"
        case .settings: "gearshape.fill"
        }
    }
}

// MARK: - Content View

struct ContentView: View {
    @State private var selectedTab: AppTab = .today
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.scenePhase) private var scenePhase
    /// Snapshot of active habits used to refresh the streak-at-risk
    /// notification with live completion state on every scene transition.
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.position)
    private var habitsSnapshot: [Habit]

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                iPadSplitLayout
            } else {
                compactTabLayout
            }
        }
        .tint(.tendrilGreen)
        .animation(reduceMotion ? .none : .spring(duration: 0.35, bounce: 0.2), value: selectedTab)
        .onChange(of: selectedTab) { _, _ in
            FeedbackManager.shared.tabSwitch()
        }
        .onChange(of: scenePhase) { _, newPhase in
            // NotificationManager handles scheduling/cancelling lapsed and
            // streak-at-risk prompts based on lifecycle transitions so that
            // returning users don't get pinged by stale win-back pushes.
            let habits = habitsSnapshot
            switch newPhase {
            case .active:
                Task { await NotificationManager.shared.handleAppDidBecomeActive(habits: habits) }
            case .background:
                Task { await NotificationManager.shared.handleAppDidEnterBackground() }
            case .inactive:
                break
            @unknown default:
                break
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .tendrilDeepLink)) { notification in
            // Deep links from widgets / `tendril://` URLs land here. `TendrilApp`
            // parses the URL host and posts this notification with the target
            // `AppTab.rawValue` — we just switch the visible tab.
            guard
                let raw = notification.userInfo?[TendrilDeepLinkKey.destination] as? Int,
                let destination = AppTab(rawValue: raw)
            else { return }
            selectedTab = destination
        }
    }

    // MARK: - Compact (iPhone / Split View)

    private var compactTabLayout: some View {
        TabView(selection: $selectedTab) {
            TodayView()
                .tabItem {
                    Label(String(localized: AppTab.today.titleKey), systemImage: AppTab.today.systemImage)
                }
                .tag(AppTab.today)

            GardenTabView()
                .tabItem {
                    Label(String(localized: AppTab.garden.titleKey), systemImage: AppTab.garden.systemImage)
                }
                .tag(AppTab.garden)

            StatsView()
                .tabItem {
                    Label(String(localized: AppTab.stats.titleKey), systemImage: AppTab.stats.systemImage)
                }
                .tag(AppTab.stats)

            SettingsView()
                .tabItem {
                    Label(String(localized: AppTab.settings.titleKey), systemImage: AppTab.settings.systemImage)
                }
                .tag(AppTab.settings)
        }
    }

    // MARK: - Regular (iPad / Stage Manager)

    private var iPadSplitLayout: some View {
        NavigationSplitView {
            sidebarList
                .navigationTitle("Tendril")
                .listStyle(.sidebar)
        } detail: {
            detailContent
        }
        .navigationSplitViewStyle(.balanced)
    }

    private var sidebarSelection: Binding<AppTab?> {
        Binding(
            get: { selectedTab },
            set: { newValue in
                if let newValue {
                    selectedTab = newValue
                }
            }
        )
    }

    private var sidebarList: some View {
        List(AppTab.allCases, selection: sidebarSelection) { tab in
            sidebarRow(for: tab)
        }
    }

    @ViewBuilder
    private func sidebarRow(for tab: AppTab) -> some View {
        let titleText = Text(tab.titleKey)
        Label {
            titleText
        } icon: {
            Image(systemName: tab.systemImage)
                .foregroundStyle(Color.tendrilGreen)
        }
        .tag(tab)
        .accessibilityLabel(titleText)
    }

    @ViewBuilder
    private var detailContent: some View {
        switch selectedTab {
        case .today:
            TodayView()
        case .garden:
            GardenTabView()
        case .stats:
            StatsView()
        case .settings:
            SettingsView()
        }
    }
}

// MARK: - Garden Tab Wrapper

/// Standalone tab wrapper for GardenView with its own @Query
private struct GardenTabView: View {
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.position)
    private var habits: [Habit]

    var body: some View {
        NavigationStack {
            GardenView(habits: habits, compact: false)
                .navigationTitle(String(localized: "feature_garden"))
                .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Preview

#Preview {
    ContentView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
