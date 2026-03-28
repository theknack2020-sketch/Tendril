import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var selectedTab = 0
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView()
                .tabItem {
                    Label(String(localized: "today"), systemImage: "leaf.fill")
                }
                .tag(0)

            GardenTabView()
                .tabItem {
                    Label(String(localized: "feature_garden"), systemImage: "tree.fill")
                }
                .tag(1)

            StatsView()
                .tabItem {
                    Label(String(localized: "stats"), systemImage: "chart.bar.fill")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Label(String(localized: "settings"), systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .tint(.tendrilGreen)
        .animation(reduceMotion ? .none : .spring(duration: 0.35, bounce: 0.2), value: selectedTab)
        .onChange(of: selectedTab) { _, _ in
            FeedbackManager.shared.tabSwitch()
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
