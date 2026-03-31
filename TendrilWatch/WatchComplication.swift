import SwiftData
import SwiftUI
import WidgetKit

// MARK: - Watch Complication Entry

struct TendrilComplicationEntry: TimelineEntry {
    let date: Date
    let completedCount: Int
    let totalCount: Int
    let progress: Double
}

// MARK: - Timeline Provider

struct TendrilComplicationProvider: TimelineProvider {
    func placeholder(in _: Context) -> TendrilComplicationEntry {
        TendrilComplicationEntry(date: .now, completedCount: 3, totalCount: 5, progress: 0.6)
    }

    func getSnapshot(in _: Context, completion: @escaping (TendrilComplicationEntry) -> Void) {
        let data = fetchData()
        completion(TendrilComplicationEntry(
            date: .now,
            completedCount: data.completed,
            totalCount: data.total,
            progress: data.total > 0 ? Double(data.completed) / Double(data.total) : 0
        ))
    }

    func getTimeline(in _: Context, completion: @escaping (Timeline<TendrilComplicationEntry>) -> Void) {
        let data = fetchData()
        let entry = TendrilComplicationEntry(
            date: .now,
            completedCount: data.completed,
            totalCount: data.total,
            progress: data.total > 0 ? Double(data.completed) / Double(data.total) : 0
        )
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }

    private func fetchData() -> (completed: Int, total: Int) {
        guard let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.ufuk.tendril"
        ) else { return (0, 0) }

        let dbURL = groupURL.appendingPathComponent("Tendril.sqlite")
        guard FileManager.default.fileExists(atPath: dbURL.path) else { return (0, 0) }

        do {
            let schema = Schema([Habit.self, HabitCompletion.self])
            let config = ModelConfiguration("Tendril", schema: schema, url: dbURL, allowsSave: false)
            let container = try ModelContainer(for: schema, configurations: [config])
            let context = ModelContext(container)

            let descriptor = FetchDescriptor<Habit>(
                predicate: #Predicate<Habit> { !$0.isArchived }
            )
            let habits = try context.fetch(descriptor)
            let completed = habits.filter(\.isCompletedToday).count
            return (completed, habits.count)
        } catch {
            return (0, 0)
        }
    }
}

// MARK: - Complication Views

struct TendrilComplicationView: View {
    var entry: TendrilComplicationEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .accessoryCircular:
            circularView
        case .accessoryRectangular:
            rectangularView
        case .accessoryInline:
            inlineView
        case .accessoryCorner:
            cornerView
        default:
            circularView
        }
    }

    private var circularView: some View {
        ZStack {
            AccessoryWidgetBackground()

            Gauge(value: entry.progress) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 10))
            }
            .gaugeStyle(.accessoryCircularCapacity)
            .tint(.green)
        }
        .accessibilityLabel("\(entry.completedCount) of \(entry.totalCount) habits done")
    }

    private var rectangularView: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tendril")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(.green)
                    .widgetAccentable()

                Text("\(entry.completedCount)/\(entry.totalCount) done")
                    .font(.system(size: 13, weight: .medium, design: .rounded))

                ProgressView(value: entry.progress)
                    .tint(.green)
            }
        }
        .accessibilityLabel("\(entry.completedCount) of \(entry.totalCount) habits completed today")
    }

    private var inlineView: some View {
        HStack(spacing: 4) {
            Image(systemName: "leaf.fill")
            Text("\(entry.completedCount)/\(entry.totalCount)")
        }
        .accessibilityLabel("\(entry.completedCount) of \(entry.totalCount) habits done")
    }

    private var cornerView: some View {
        ZStack {
            AccessoryWidgetBackground()
            Image(systemName: "leaf.fill")
                .font(.system(size: 16))
                .foregroundStyle(.green)
        }
        .widgetLabel {
            Gauge(value: entry.progress) {
                Text("\(entry.completedCount)/\(entry.totalCount)")
            }
            .gaugeStyle(.accessoryLinearCapacity)
            .tint(.green)
        }
    }
}

// MARK: - Widget

struct TendrilComplication: Widget {
    let kind = "TendrilComplication"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TendrilComplicationProvider()) { entry in
            TendrilComplicationView(entry: entry)
        }
        .configurationDisplayName("Tendril Habits")
        .description("Track your daily habit progress")
        .supportedFamilies([
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline,
            .accessoryCorner,
        ])
    }
}
