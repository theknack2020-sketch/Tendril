import SwiftUI
import WidgetKit

// MARK: - Accessory Widgets (Lock Screen / watchOS compatible families)

//
// These views render on the Lock Screen and on watchOS (via the iOS widget
// bundle's supplemental families). They must use `AccessoryWidgetBackground`
// for the tinted/desaturated backing behind the content and avoid relying on
// color alone — the system renders accessory widgets in `.vibrant` mode.

struct AccessoryCircularView: View {
    let entry: HabitWidgetEntry

    var body: some View {
        ZStack {
            AccessoryWidgetBackground()
            Gauge(value: entry.progress) {
                Image(systemName: "leaf.fill")
            } currentValueLabel: {
                Text("\(entry.completedCount)")
                    .font(.system(.headline, design: .rounded))
            }
            .gaugeStyle(.accessoryCircular)
        }
        .accessibilityLabel("\(entry.completedCount) of \(entry.totalCount) habits completed today")
    }
}

struct AccessoryRectangularView: View {
    let entry: HabitWidgetEntry

    private var nextHabitName: String {
        entry.habits.first(where: { !$0.isCompleted })?.name ?? "All done"
    }

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "leaf.fill")
                .font(.headline)
                .widgetAccentable()

            VStack(alignment: .leading, spacing: 1) {
                Text("\(entry.completedCount)/\(entry.totalCount) today")
                    .font(.system(.caption, design: .rounded).bold())
                Text(nextHabitName)
                    .font(.caption2)
                    .lineLimit(1)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
        }
        .containerBackground(for: .widget) { AccessoryWidgetBackground() }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(entry.completedCount) of \(entry.totalCount) habits done. Next: \(nextHabitName)")
    }
}

struct AccessoryInlineView: View {
    let entry: HabitWidgetEntry

    var body: some View {
        Label(
            "\(entry.completedCount) of \(entry.totalCount) habits done",
            systemImage: "leaf.fill"
        )
    }
}
