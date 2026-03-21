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
                ZStack {
                    Circle()
                        .strokeBorder(habitColor.opacity(0.3), lineWidth: 2.5)
                        .frame(width: 30, height: 30)

                    if isCompleted {
                        Circle()
                            .fill(habitColor)
                            .frame(width: 30, height: 30)
                            .transition(.scale.combined(with: .opacity))

                        Image(systemName: "checkmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .transition(.scale)
                    }
                }
                .animation(.spring(response: 0.35, dampingFraction: 0.6), value: isCompleted)

                // Habit icon
                Image(systemName: habit.icon)
                    .font(.title3)
                    .foregroundStyle(habitColor)
                    .frame(width: 28)

                // Habit name
                Text(habit.name)
                    .font(.body)
                    .foregroundStyle(isCompleted ? .secondary : .primary)
                    .strikethrough(isCompleted, color: .secondary)

                Spacer()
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
