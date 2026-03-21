import SwiftUI
import SwiftData

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.position)
    private var habits: [Habit]

    @State private var showingAddHabit = false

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
            .navigationTitle("Today")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAddHabit = true
                    } label: {
                        Image(systemName: "plus")
                            .fontWeight(.semibold)
                    }
                }
            }
            .sheet(isPresented: $showingAddHabit) {
                AddHabitView()
            }
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        ContentUnavailableView {
            Label("No Habits Yet", systemImage: "leaf")
        } description: {
            Text("Start small. Add your first habit and watch it grow.")
        } actions: {
            Button("Add Habit") {
                showingAddHabit = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.green)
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
                        Text("All done! 🌿")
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
        .modelContainer(for: [Habit.self, HabitCompletion.self], inMemory: true)
}
