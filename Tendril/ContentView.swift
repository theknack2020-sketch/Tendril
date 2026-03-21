import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TodayView()
                .tabItem {
                    Label(String(localized: "today"), systemImage: "checkmark.circle")
                }

            StatsView()
                .tabItem {
                    Label(String(localized: "stats"), systemImage: "chart.bar")
                }

            SettingsView()
                .tabItem {
                    Label(String(localized: "settings"), systemImage: "gear")
                }
        }
        .tint(.primary)
    }
}


#Preview {
    ContentView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
