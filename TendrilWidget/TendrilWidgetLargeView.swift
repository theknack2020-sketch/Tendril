import AppIntents
import SwiftUI
import WidgetKit

// MARK: - Large Widget (interactive)

//
// Full-size widget shown on the home screen. Displays the progress ring,
// a header with a garden-stage hint, and up to 8 interactive habit rows
// backed by `CompleteHabitIntent(habitID:)`. Each tap fires the intent
// in-place (iOS 17+) so users can check off habits without launching the
// app; the intent then calls `WidgetCenter.shared.reloadAllTimelines()`
// to refresh every widget on screen.

struct LargeWidgetView: View {
    let entry: HabitWidgetEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header

            Divider().opacity(0.4)

            habitList

            Spacer(minLength: 0)
        }
    }

    // MARK: - Subviews

    private var header: some View {
        HStack(spacing: 12) {
            progressRing
                .frame(width: 56, height: 56)
                .accessibilityElement(children: .combine)
                .accessibilityLabel(
                    "\(entry.completedCount) of \(entry.totalCount) habits done today"
                )

            VStack(alignment: .leading, spacing: 2) {
                Text("Today")
                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                Text(gardenStageLabel(progress: entry.progress))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 0)
        }
    }

    private var progressRing: some View {
        ZStack {
            Circle()
                .strokeBorder(Color.green.opacity(0.2), lineWidth: 6)
            Circle()
                .trim(from: 0, to: entry.progress)
                .stroke(Color.green, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))

            VStack(spacing: -2) {
                Text("\(entry.completedCount)")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                Text("/\(entry.totalCount)")
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var habitList: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(entry.largeHabits) { snapshot in
                InteractiveHabitRow(snapshot: snapshot, compact: false)
            }

            if entry.totalCount > entry.largeHabits.count {
                Text("+\(entry.totalCount - entry.largeHabits.count) more in Tendril")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .padding(.leading, 2)
            }

            if entry.totalCount == 0 {
                Text("Open Tendril to start your first habit.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
            }
        }
    }

    /// Narrative hint rendered under "Today" in the large widget. Matches the
    /// tone of the Garden feature — a copy-only hint, not an authoritative
    /// stage calculation, since the widget has no access to the full model.
    private func gardenStageLabel(progress: Double) -> String {
        switch progress {
        case 0: "Seeds waiting 🌱"
        case 0 ..< 0.34: "Sprouting"
        case 0.34 ..< 0.67: "Growing steadily"
        case 0.67 ..< 1.0: "Almost there"
        default: "Fully bloomed 🌿"
        }
    }
}
