import ActivityKit
import SwiftUI
import WidgetKit

/// Live Activity showing today's habit progress on Lock Screen + Dynamic Island
struct HabitProgressLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: HabitProgressAttributes.self) { context in
            // Lock Screen / StandBy presentation
            lockScreenView(context: context)
        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded
                DynamicIslandExpandedRegion(.leading) {
                    Image(systemName: "leaf.fill")
                        .font(.title2)
                        .foregroundStyle(.green)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.completedCount)/\(context.attributes.totalHabits)")
                        .font(.title2.bold().monospacedDigit())
                        .foregroundStyle(.green)
                }
                DynamicIslandExpandedRegion(.center) {
                    Text("Today's Habits")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        // Progress bar
                        let progress = context.attributes.totalHabits > 0
                            ? Double(context.state.completedCount) / Double(context.attributes.totalHabits)
                            : 0
                        ProgressView(value: progress)
                            .tint(.green)

                        if let lastHabit = context.state.lastCompletedHabit {
                            Text("✅ \(lastHabit)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        if context.state.currentStreak > 0 {
                            Text("\(context.state.currentStreak)-day streak 🔥")
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(.orange)
                        }
                    }
                }
            } compactLeading: {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(.green)
            } compactTrailing: {
                Text("\(context.state.completedCount)/\(context.attributes.totalHabits)")
                    .font(.caption.bold().monospacedDigit())
                    .foregroundStyle(.green)
            } minimal: {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(.green)
            }
        }
    }

    // MARK: - Lock Screen View

    @ViewBuilder
    private func lockScreenView(context: ActivityViewContext<HabitProgressAttributes>) -> some View {
        let progress = context.attributes.totalHabits > 0
            ? Double(context.state.completedCount) / Double(context.attributes.totalHabits)
            : 0
        let allDone = context.state.completedCount >= context.attributes.totalHabits

        VStack(spacing: 10) {
            HStack {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(.green)
                Text("Tendril")
                    .font(.headline)
                Spacer()
                Text(allDone ? "All done! ✨" : "\(context.state.completedCount)/\(context.attributes.totalHabits)")
                    .font(.subheadline.bold().monospacedDigit())
                    .foregroundStyle(allDone ? .green : .primary)
            }

            ProgressView(value: progress)
                .tint(.green)

            if let lastHabit = context.state.lastCompletedHabit {
                HStack {
                    Text("Last: \(lastHabit)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    if context.state.currentStreak > 0 {
                        Text("\(context.state.currentStreak)d 🔥")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.orange)
                    }
                }
            }
        }
        .padding(16)
    }
}
