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
                    if context.isStale {
                        HStack(spacing: 6) {
                            Image(systemName: "arrow.trianglehead.2.clockwise")
                                .foregroundStyle(.secondary)
                            Text("Open Tendril to refresh")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } else {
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
        if context.isStale {
            stalePlaceholderView
        } else {
            activeLockScreenView(context: context)
        }
    }

    /// Fallback UI when the Live Activity content has passed its staleDate
    /// (typically after midnight, when "today's progress" no longer applies).
    /// Skill reference: apple-live-activities §Stale Date + Review Checklist.
    private var stalePlaceholderView: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "leaf.fill")
                    .foregroundStyle(.green.opacity(0.5))
                Text("Tendril")
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Spacer()
                Image(systemName: "arrow.trianglehead.2.clockwise")
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Needs refresh")
            }
            Text("Open Tendril to see today's progress")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
    }

    private func activeLockScreenView(context: ActivityViewContext<HabitProgressAttributes>) -> some View {
        let progress = context.attributes.totalHabits > 0
            ? Double(context.state.completedCount) / Double(context.attributes.totalHabits)
            : 0
        let allDone = context.state.completedCount >= context.attributes.totalHabits

        return VStack(spacing: 10) {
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
