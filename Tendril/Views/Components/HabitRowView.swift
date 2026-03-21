import SwiftUI
import SwiftData

struct HabitRowView: View {
    @Environment(\.modelContext) private var modelContext
    let habit: Habit

    @State private var isCompleted: Bool = false
    @State private var editingHabit: Habit?

    var body: some View {
        Button {
            toggleCompletion()
        } label: {
            HStack(spacing: 14) {
                // Completion circle
                CompletionCircle(isCompleted: isCompleted, color: habitColor)

                // Habit icon
                Image(systemName: habit.icon)
                    .font(.title3)
                    .foregroundStyle(habitColor)
                    .frame(width: 28)

                // Habit name + streak
                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.body)
                        .foregroundStyle(isCompleted ? .secondary : .primary)
                        .strikethrough(isCompleted, color: .secondary)
                }

                Spacer()

                // Streak badge
                if habit.currentStreak >= 2 {
                    HStack(spacing: 3) {
                        Image(systemName: "flame.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                        Text("\(habit.currentStreak)")
                            .font(.caption.monospacedDigit().bold())
                            .foregroundStyle(.orange)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.orange.opacity(0.12), in: Capsule())
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button(role: .destructive) {
                modelContext.delete(habit)
            } label: {
                Label("Delete", systemImage: "trash")
            }

            Button {
                editingHabit = habit
            } label: {
                Label("Edit", systemImage: "pencil")
            }
            .tint(.orange)
        }
        .sheet(item: $editingHabit) { habit in
            AddHabitView(editingHabit: habit)
        }
        .onAppear {
            isCompleted = habit.isCompletedToday
        }
        .onChange(of: habit.completions.count) {
            isCompleted = habit.isCompletedToday
        }
    }

    // MARK: - Helpers

    private var habitColor: Color {
        HabitColor.from(habit.color).color
    }

    private func toggleCompletion() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()

        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
            habit.toggleCompletion(for: .now, context: modelContext)
            isCompleted = habit.isCompletedToday
        }
    }
}
