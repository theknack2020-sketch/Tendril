import SwiftData
import SwiftUI
import TipKit

struct AddHabitView: View {
    private let healthKitTip = HealthKitAutoTrackTip()

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var sizeClass
    @Environment(\.colorScheme) private var colorScheme
    @ScaledMetric(relativeTo: .title) private var habitIconSize: CGFloat = 40
    @Query(filter: #Predicate<Habit> { !$0.isArchived })
    private var existingHabits: [Habit]

    var editingHabit: Habit?

    @State private var name: String = ""
    @State private var selectedIcon: String = "circle.fill"
    @State private var selectedColor: HabitColor = .sage
    @State private var showingPaywall = false
    @State private var hasDuration: Bool = false
    @State private var selectedDuration: TimeInterval = 300 // 5 min default
    @State private var selectedTimeBlock: TimeBlock = .anytime

    // HealthKit linking state
    @State private var selectedHealthMetric: String = "" // "" = Manual
    @State private var healthKitGoal: Double = 0
    @State private var healthAuthRequested = false
    private let healthKit = HealthKitManager.shared

    private let subscriptions = SubscriptionManager.shared
    private let freeHabitLimit = 3

    private let durationOptions: [TimeInterval] = [
        60, 120, 300, 600, 900, 1200, 1800, 2700, 3600,
    ]

    private var isEditing: Bool {
        editingHabit != nil
    }

    private var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }

    private var isAtFreeLimit: Bool {
        !isEditing && !subscriptions.isPremium && existingHabits.count >= freeHabitLimit
    }

    var body: some View {
        NavigationStack {
            Group {
                if isAtFreeLimit {
                    habitLimitView
                } else {
                    habitForm
                }
            }
            .navigationTitle(isEditing ? String(localized: "edit_habit") : String(localized: "new_habit"))
            .navigationBarTitleDisplayMode(.inline)
            .frame(maxWidth: sizeClass == .regular ? 500 : .infinity)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "cancel")) {
                        FeedbackManager.shared.buttonTap()
                        dismiss()
                    }
                    .accessibilityLabel("Cancel")
                    .accessibilityHint("Discards changes and closes the form")
                }
                if !isAtFreeLimit {
                    ToolbarItem(placement: .confirmationAction) {
                        Button {
                            save()
                        } label: {
                            Text(isEditing ? String(localized: "save") : String(localized: "add"))
                                .fontWeight(.bold)
                                .foregroundStyle(isValid ? selectedColor.color : .secondary)
                        }
                        .disabled(!isValid)
                        .accessibilityLabel(isEditing ? "Save changes" : "Add habit")
                        .accessibilityHint(isValid ? "Saves this habit" : "Enter a name first")
                    }
                }
            }
            .onAppear {
                if let habit = editingHabit {
                    name = habit.name
                    selectedIcon = habit.icon
                    selectedColor = HabitColor.from(habit.color)
                    hasDuration = habit.hasDuration
                    selectedDuration = habit.targetDuration > 0 ? habit.targetDuration : 300
                    selectedHealthMetric = habit.healthKitType ?? ""
                    healthKitGoal = habit.healthKitGoal
                    selectedTimeBlock = TimeBlock(rawValue: habit.timeBlock) ?? .anytime
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .onChange(of: showingPaywall) { _, showing in
                if showing { FeedbackManager.shared.sheetPresent() }
            }
        }
    }

    // MARK: - Habit Limit Gate

    private var habitLimitView: some View {
        VStack(spacing: TendrilSpacing.xl) {
            Spacer()

            Image(systemName: "lock.fill")
                .font(.system(size: habitIconSize))
                .foregroundStyle(.orange)
                .shadow(color: .orange.opacity(0.3), radius: 12, x: 0, y: 4)
                .accessibilityHidden(true)

            Text("Habit Limit Reached")
                .font(TendrilFont.title(.bold))
                .multilineTextAlignment(.center)

            Text("Free accounts can track up to \(freeHabitLimit) habits. Upgrade to Premium for unlimited habits.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, TendrilSpacing.xl)

            Button {
                FeedbackManager.shared.cardPress()
                showingPaywall = true
            } label: {
                Text("Unlock Unlimited Habits")
                    .font(TendrilFont.headline())
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(TendrilGradient.ctaButton)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: Color.tendrilGreen.opacity(0.3), radius: 10, x: 0, y: 4)
            }
            .padding(.horizontal, TendrilSpacing.xl)
            .accessibilityLabel("Unlock unlimited habits with Premium")

            Spacer()
        }
        .padding()
    }

    // MARK: - Habit Form

    private var habitForm: some View {
        Form {
            // Name
            Section {
                TextField(String(localized: "habit_placeholder"), text: $name)
                    .textInputAutocapitalization(.sentences)
                    .onChange(of: name) { _, newValue in
                        if newValue.count > 50 {
                            name = String(newValue.prefix(50))
                            FeedbackManager.shared.error()
                        }
                    }
                    .accessibilityLabel("Habit name")
                    .accessibilityHint("Enter the name for your habit, maximum 50 characters")
            } header: {
                Text(String(localized: "name"))
            }
            .listRowBackground(glassRowBackground)
            .animatedAppear(delay: 0)

            // Icon
            Section {
                IconPickerView(selectedIcon: $selectedIcon, accentColor: selectedColor.color)
            } header: {
                Text(String(localized: "icon"))
            }
            .listRowBackground(glassRowBackground)
            .animatedAppear(delay: 0.05)

            // Color
            Section {
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 14) {
                    ForEach(HabitColor.allCases) { color in
                        Button {
                            FeedbackManager.shared.selection()
                            withAnimation(TendrilSpring.interactive) {
                                selectedColor = color
                            }
                        } label: {
                            ZStack {
                                // Outer glow for selected
                                if selectedColor == color {
                                    Circle()
                                        .fill(color.color.opacity(0.2))
                                        .frame(width: 48, height: 48)
                                        .blur(radius: 4)
                                }

                                Circle()
                                    .fill(color.color)
                                    .frame(width: 36, height: 36)
                                    .shadow(color: selectedColor == color ? color.color.opacity(0.5) : .clear, radius: 6, x: 0, y: 2)

                                if selectedColor == color {
                                    Circle()
                                        .strokeBorder(.white, lineWidth: 2.5)
                                        .frame(width: 36, height: 36)
                                    Image(systemName: "checkmark")
                                        .font(.caption.bold())
                                        .foregroundStyle(.white)
                                        .transition(.scale.combined(with: .opacity))
                                        .symbolEffect(.bounce, value: selectedColor)
                                        .accessibilityHidden(true)
                                }
                            }
                            .scaleEffect(selectedColor == color ? 1.12 : 1.0)
                            .animation(reduceMotion ? .none : TendrilSpring.interactive, value: selectedColor)
                        }
                        .buttonStyle(.plain)
                        .frame(minWidth: 44, minHeight: 44)
                        .accessibilityLabel(color.displayName)
                        .accessibilityAddTraits(selectedColor == color ? .isSelected : [])
                        .accessibilityHint("Select \(color.displayName) color for this habit")
                    }
                }
                .padding(.vertical, 6)
            } header: {
                Text(String(localized: "color"))
            }
            .listRowBackground(glassRowBackground)
            .animatedAppear(delay: 0.1)

            // Time Block
            Section {
                HStack(spacing: 4) {
                    ForEach(TimeBlock.allCases) { block in
                        Button {
                            FeedbackManager.shared.selection()
                            withAnimation(TendrilSpring.interactive) {
                                selectedTimeBlock = block
                            }
                        } label: {
                            VStack(spacing: 4) {
                                Image(systemName: block.icon)
                                    .font(.callout)
                                    .foregroundStyle(selectedTimeBlock == block ? block.color : .secondary)
                                    .accessibilityHidden(true)
                                Text(block.displayName)
                                    .font(.caption.weight(.medium))
                                    .foregroundStyle(selectedTimeBlock == block ? .primary : .secondary)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(selectedTimeBlock == block
                                        ? block.color.opacity(0.12)
                                        : Color(.tertiarySystemFill))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .strokeBorder(
                                        selectedTimeBlock == block ? block.color.opacity(0.4) : .clear,
                                        lineWidth: 1.5
                                    )
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(block.displayName)
                        .accessibilityAddTraits(selectedTimeBlock == block ? .isSelected : [])
                    }
                }
            } header: {
                Text("Time of Day")
            }
            .listRowBackground(glassRowBackground)
            .animatedAppear(delay: 0.12)

            // Timed Habit
            Section {
                Toggle(isOn: $hasDuration) {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Timed Habit")
                                .font(.body)
                            Text("Complete after timer finishes")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "timer")
                            .foregroundStyle(selectedColor.color)
                    }
                }
                .onChange(of: hasDuration) { _, newValue in
                    FeedbackManager.shared.selection()
                    if newValue, selectedDuration == 0 {
                        selectedDuration = 300
                    }
                }
                .accessibilityLabel("Timed habit toggle")
                .accessibilityHint(hasDuration ? "Timer is enabled" : "Enable to add a timer for this habit")

                if hasDuration {
                    VStack(alignment: .leading, spacing: TendrilSpacing.sm) {
                        Text("Duration")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.secondary)

                        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 5), spacing: 8) {
                            ForEach(durationOptions, id: \.self) { seconds in
                                let minutes = Int(seconds) / 60
                                let isSelected = selectedDuration == seconds
                                Button {
                                    FeedbackManager.shared.selection()
                                    withAnimation(TendrilSpring.interactive) {
                                        selectedDuration = seconds
                                    }
                                } label: {
                                    Text("\(minutes)m")
                                        .font(.subheadline.weight(.medium).monospacedDigit())
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 10)
                                        .background(
                                            isSelected
                                                ? AnyShapeStyle(
                                                    LinearGradient(
                                                        colors: [selectedColor.color.opacity(0.2), selectedColor.color.opacity(0.1)],
                                                        startPoint: .topLeading,
                                                        endPoint: .bottomTrailing
                                                    )
                                                )
                                                : AnyShapeStyle(Color(.tertiarySystemFill))
                                        )
                                        .foregroundStyle(isSelected ? selectedColor.color : .primary)
                                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                                .strokeBorder(
                                                    isSelected ? selectedColor.color.opacity(0.4) : .clear,
                                                    lineWidth: 1.5
                                                )
                                        )
                                        .shadow(
                                            color: isSelected ? selectedColor.color.opacity(0.15) : .clear,
                                            radius: 4, x: 0, y: 2
                                        )
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("\(minutes) minutes")
                                .accessibilityAddTraits(isSelected ? .isSelected : [])
                            }
                        }
                    }
                    .padding(.vertical, 4)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            } header: {
                Text("Timer")
            }
            .listRowBackground(glassRowBackground)
            .animation(reduceMotion ? .none : TendrilSpring.interactive, value: hasDuration)
            .animatedAppear(delay: 0.15)

            // Health Integration
            if healthKit.isAvailable {
                Section {
                    Picker("Data Source", selection: $selectedHealthMetric) {
                        Text("Manual")
                            .tag("")
                        ForEach(HealthKitManager.availableMetrics) { metric in
                            Label(metric.displayName, systemImage: metric.icon)
                                .tag(metric.id)
                        }
                    }
                    .accessibilityLabel("Health data source")
                    .accessibilityHint("Choose Manual or link to Apple Health for auto-completion")
                    .onChange(of: selectedHealthMetric) { _, newValue in
                        FeedbackManager.shared.selection()
                        if let metric = HealthKitManager.metric(for: newValue) {
                            healthKitGoal = metric.defaultGoal
                            // First time the user picks a health metric — surface
                            // the HealthKit auto-track tip the next render pass.
                            HealthKitAutoTrackTip.firstHealthHabit = true
                        }
                    }

                    if !selectedHealthMetric.isEmpty,
                       let metric = HealthKitManager.metric(for: selectedHealthMetric)
                    {
                        HStack {
                            Text("Daily Goal")
                            Spacer()
                            TextField("Goal", value: $healthKitGoal, format: .number)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 100)
                                .accessibilityLabel("Daily goal value")
                                .accessibilityHint("Enter your daily target in \(metric.unit)")
                            Text(metric.unit)
                                .foregroundStyle(.secondary)
                                .frame(width: 50, alignment: .leading)
                        }

                        if !healthAuthRequested {
                            Button {
                                FeedbackManager.shared.buttonTap()
                                Task {
                                    let granted = await healthKit.requestAuthorization(for: [selectedHealthMetric])
                                    healthAuthRequested = granted
                                }
                            } label: {
                                HStack(spacing: TendrilSpacing.sm) {
                                    Image(systemName: "heart.fill")
                                        .foregroundStyle(.pink)
                                        .shadow(color: .pink.opacity(0.3), radius: 4, x: 0, y: 2)
                                    Text("Allow Health Access")
                                        .foregroundStyle(.pink)
                                }
                            }
                            .accessibilityHint("Requests permission to read health data from Apple Health")
                        }

                        Label {
                            Text("Auto-completes when you reach your daily goal")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        } icon: {
                            Image(systemName: "sparkles")
                                .font(.caption)
                                .foregroundStyle(.yellow)
                                .accessibilityHidden(true)
                        }
                    }
                } header: {
                    Label("Apple Health", systemImage: "heart.fill")
                        .foregroundStyle(.pink)
                        .popoverTip(healthKitTip)
                }
                .listRowBackground(glassRowBackground)
                .animatedAppear(delay: 0.2)
            }

            // Save button section (bottom)
            Section {
                Button {
                    save()
                } label: {
                    HStack {
                        Spacer()
                        Text(isEditing ? String(localized: "save") : String(localized: "add"))
                            .font(TendrilFont.headline())
                            .foregroundStyle(.white)
                        Spacer()
                    }
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                isValid
                                    ? LinearGradient(
                                        colors: [selectedColor.color, selectedColor.color.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    : LinearGradient(colors: [Color(.systemGray4)], startPoint: .top, endPoint: .bottom)
                            )
                            .shadow(color: isValid ? selectedColor.color.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
                    )
                }
                .disabled(!isValid)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
            }
            .animatedAppear(delay: 0.25)

            // Habit count indicator for free users
            if !subscriptions.isPremium, !isEditing {
                Section {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundStyle(.secondary)
                            .accessibilityHidden(true)
                        Text("\(existingHabits.count)/\(freeHabitLimit) free habits used")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .listRowBackground(glassRowBackground)
            }
        }
    }

    // MARK: - Glass Row Background

    private var glassRowBackground: some View {
        RoundedRectangle(cornerRadius: 12, style: .continuous)
            .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white.opacity(0.7))
    }

    // MARK: - Save

    private func save() {
        let trimmedName = name.trimmingCharacters(in: .whitespaces)
        guard !trimmedName.isEmpty else { return }

        FeedbackManager.shared.saveSuccess()
        SoundManager.shared.playSaveSuccess()

        if let habit = editingHabit {
            habit.name = trimmedName
            habit.icon = selectedIcon
            habit.color = selectedColor.rawValue
            habit.hasDuration = hasDuration
            habit.targetDuration = hasDuration ? selectedDuration : 0
            habit.healthKitType = selectedHealthMetric.isEmpty ? nil : selectedHealthMetric
            habit.healthKitGoal = healthKitGoal
            habit.timeBlock = selectedTimeBlock.rawValue
        } else {
            let wasEmpty = existingHabits.isEmpty

            let descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\Habit.position, order: .reverse)])
            let maxPosition = (try? modelContext.fetch(descriptor).first?.position) ?? -1

            let habit = Habit(
                name: trimmedName,
                icon: selectedIcon,
                color: selectedColor.rawValue,
                position: maxPosition + 1,
                hasDuration: hasDuration,
                targetDuration: hasDuration ? selectedDuration : 0,
                healthKitType: selectedHealthMetric.isEmpty ? nil : selectedHealthMetric,
                healthKitGoal: healthKitGoal
            )
            habit.timeBlock = selectedTimeBlock.rawValue
            modelContext.insert(habit)

            if wasEmpty {
                // First habit ever created — a genuine "aha" moment worth
                // counting toward the review prompt gate.
                ReviewManager.shared.recordPositiveAction(.firstHabitCreated)
            }
        }

        dismiss()
    }
}

#Preview {
    AddHabitView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
