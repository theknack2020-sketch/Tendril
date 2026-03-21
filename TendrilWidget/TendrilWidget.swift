import WidgetKit
import SwiftUI

struct TendrilWidgetEntry: TimelineEntry {
    let date: Date
    let completedCount: Int
    let totalCount: Int
}

struct TendrilWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> TendrilWidgetEntry {
        TendrilWidgetEntry(date: .now, completedCount: 3, totalCount: 5)
    }

    func getSnapshot(in context: Context, completion: @escaping (TendrilWidgetEntry) -> Void) {
        completion(TendrilWidgetEntry(date: .now, completedCount: 3, totalCount: 5))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TendrilWidgetEntry>) -> Void) {
        let entry = TendrilWidgetEntry(date: .now, completedCount: 0, totalCount: 0)
        let timeline = Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(60 * 30)))
        completion(timeline)
    }
}

struct TendrilWidgetEntryView: View {
    var entry: TendrilWidgetEntry

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "leaf.fill")
                .font(.title2)
                .foregroundStyle(.green)

            Text("Tendril")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

@main
struct TendrilWidgetBundle: Widget {
    let kind: String = "TendrilWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TendrilWidgetProvider()) { entry in
            TendrilWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Tendril")
        .description("Track your daily habits.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
