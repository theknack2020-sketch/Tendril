import SwiftUI
import SwiftData

struct HabitRowView: View {
    @Environment(\.modelContext) private var modelContext
    let habit: Habit

    @State private var isCompleted: Bool = false
    @State private var editingHabit: Habit?
    @State private var showingShareSheet = false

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
                Label(String(localized: "delete"), systemImage: "trash")
            }

            Button {
                editingHabit = habit
            } label: {
                Label(String(localized: "edit"), systemImage: "pencil")
            }
            .tint(.orange)
        }
        .swipeActions(edge: .leading, allowsFullSwipe: false) {
            if habit.currentStreak >= 2 {
                Button {
                    showingShareSheet = true
                } label: {
                    Label(String(localized: "share_streak"), systemImage: "square.and.arrow.up")
                }
                .tint(Color.tendrilGreen)
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            let card = StreakShareCard(
                habitName: habit.name,
                habitIcon: habit.icon,
                streak: habit.currentStreak,
                habitColor: habitColor
            )
            let image = card.renderImage()
            ShareSheet(items: [image])
                .presentationDetents([.medium])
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
        let wasCompleted = isCompleted

        withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
            habit.toggleCompletion(for: .now, context: modelContext)
            isCompleted = habit.isCompletedToday
        }

        if !wasCompleted {
            FeedbackManager.shared.completionHaptic()
            // Streak milestone check
            if habit.currentStreak > 0 && habit.currentStreak % 7 == 0 {
                Task {
                    try? await Task.sleep(for: .milliseconds(300))
                    FeedbackManager.shared.streakMilestoneHaptic()
                }
            }
        } else {
            FeedbackManager.shared.uncompleteHaptic()
        }
    }
}
