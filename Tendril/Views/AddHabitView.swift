import SwiftUI
import SwiftData

struct AddHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    var editingHabit: Habit?

    @State private var name: String = ""
    @State private var selectedIcon: String = "circle.fill"
    @State private var selectedColor: HabitColor = .sage

    private var isEditing: Bool { editingHabit != nil }
    private var isValid: Bool { !name.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        NavigationStack {
            Form {
                // Name
                Section(String(localized: "name")) {
                    TextField(String(localized: "habit_placeholder"), text: $name)
                        .textInputAutocapitalization(.sentences)
                        .onChange(of: name) { _, newValue in
                            if newValue.count > 50 {
                                name = String(newValue.prefix(50))
                            }
                        }
                }

                // Icon
                Section(String(localized: "icon")) {
                    IconPickerView(selectedIcon: $selectedIcon, accentColor: selectedColor.color)
                }

                // Color
                Section(String(localized: "color")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(HabitColor.allCases) { color in
                            Button {
                                selectedColor = color
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(color.color)
                                        .frame(width: 40, height: 40)

                                    if selectedColor == color {
                                        Circle()
                                            .strokeBorder(.white, lineWidth: 2.5)
                                            .frame(width: 40, height: 40)
                                        Image(systemName: "checkmark")
                                            .font(.caption.bold())
                                            .foregroundStyle(.white)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(color.displayName)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle(isEditing ? String(localized: "edit_habit") : String(localized: "new_habit"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "cancel")) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? String(localized: "save") : String(localized: "add")) { save() }
                        .fontWeight(.semibold)
                        .disabled(!isValid)
                }
            }
            .onAppear {
                if let habit = editingHabit {
                    name = habit.name
                    selectedIcon = habit.icon
                    selectedColor = HabitColor.from(habit.color)
                }
            }
        }
    }

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        if let habit = editingHabit {
            habit.name = trimmedName
            habit.icon = selectedIcon
            habit.color = selectedColor.rawValue
        } else {
            // Get the next position
            let descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\Habit.position, order: .reverse)])
            let maxPosition = (try? modelContext.fetch(descriptor).first?.position) ?? -1

            let habit = Habit(
                name: trimmedName,
                icon: selectedIcon,
                color: selectedColor.rawValue,
                position: maxPosition + 1
            )
            modelContext.insert(habit)
        }

        dismiss()
    }
}

#Preview {
    AddHabitView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
