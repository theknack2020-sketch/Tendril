import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.position)
    private var habits: [Habit]

    @State private var showingAddHabit = false
    @State private var showingPaywall = false
    private let subscriptions = SubscriptionManager.shared
    private let freeHabitLimit = 3

    private var completedCount: Int {
        habits.filter(\.isCompletedToday).count
    }

    var body: some View {
        NavigationStack {
            Group {
                if habits.isEmpty {
                    emptyState
                } else {
                    habitList
                }
            }
            .safeAreaInset(edge: .top) {
                if !habits.isEmpty {
                    GardenView(habits: habits, compact: true)
                        .padding(.horizontal)
                        .padding(.bottom, 4)
                }
            }
            .navigationTitle(String(localized: "today"))
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if !subscriptions.isPremium && habits.count >= freeHabitLimit {
                            showingPaywall = true
                        } else {
                            showingAddHabit = true
                        }
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        ContentUnavailableView {
            Label(String(localized: "no_habits_yet"), systemImage: "leaf")
        } description: {
            Text("add_first_habit_desc")
        } actions: {
            Button {
                showingAddHabit = true
            } label: {
                Text("add_your_first_habit")
                    .font(TendrilFont.headline())
            }
            .buttonStyle(.borderedProminent)
            .tint(.tendrilGreen)
        }
    }

    // MARK: - Habit List

    private var habitList: some View {
        List {
            Section {
                ForEach(habits) { habit in
                    HabitRowView(habit: habit)
                }
                .onDelete(perform: deleteHabits)
                .onMove(perform: moveHabits)
            } header: {
                HStack {
                    Text("\(completedCount)/\(habits.count) complete")
                    Spacer()
                    if completedCount == habits.count && !habits.isEmpty {
                        Text("all_done")
                            .foregroundStyle(.green)
                    }
                }
                .font(.subheadline)
                .textCase(nil)
            }
        }
        .listStyle(.insetGrouped)
    }

    // MARK: - Actions

    private func deleteHabits(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(habits[index])
        }
    }

    private func moveHabits(from source: IndexSet, to destination: Int) {
        var mutableHabits = habits
        mutableHabits.move(fromOffsets: source, toOffset: destination)
        for (index, habit) in mutableHabits.enumerated() {
            habit.position = index
        }
    }
}

#Preview {
    TodayView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
