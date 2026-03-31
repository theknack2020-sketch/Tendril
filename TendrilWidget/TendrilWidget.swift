import WidgetKit
import SwiftUI
import SwiftData

// MARK: - Timeline Entry

struct HabitWidgetEntry: TimelineEntry {
    let date: Date
    let completedCount: Int
    let totalCount: Int
    let habitNames: [String]
    let habitCompleted: [Bool]
}

// MARK: - Timeline Provider

struct TendrilWidgetProvider: TimelineProvider {

    private func fetchData() -> (completed: Int, total: Int, names: [String], done: [Bool]) {
        guard let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.ufuk.tendril"
        ) else { return (0, 0, [], []) }

        let dbURL = groupURL.appendingPathComponent("Tendril.sqlite")
        guard FileManager.default.fileExists(atPath: dbURL.path) else { return (0, 0, [], []) }

        do {
            let schema = Schema([Habit.self, HabitCompletion.self])
            let config = ModelConfiguration("Tendril", schema: schema, url: dbURL, allowsSave: false)
            let container = try ModelContainer(for: schema, configurations: [config])
            let context = ModelContext(container)

            let descriptor = FetchDescriptor<Habit>(
                predicate: #Predicate<Habit> { !$0.isArchived },
                sortBy: [SortDescriptor(\Habit.position)]
            )
            let habits = try context.fetch(descriptor)

            let calendar = Calendar.current
            let today = calendar.startOfDay(for: .now)
            var names: [String] = []
            var done: [Bool] = []
            var completedCount = 0

            for habit in habits.prefix(5) {
                let isComplete = habit.completions.contains {
                    calendar.isDate($0.date, inSameDayAs: today)
                }
                names.append(habit.name)
                done.append(isComplete)
                if isComplete { completedCount += 1 }
            }

            return (completedCount, habits.count, names, done)
        } catch {
            return (0, 0, [], [])
        }
    }

    func placeholder(in context: Context) -> HabitWidgetEntry {
        HabitWidgetEntry(date: .now, completedCount: 3, totalCount: 5, habitNames: ["Meditate", "Read", "Exercise"], habitCompleted: [true, true, false])
    }

    func getSnapshot(in context: Context, completion: @escaping (HabitWidgetEntry) -> Void) {
        if context.isPreview {
            completion(placeholder(in: context))
        } else {
            let data = fetchData()
            completion(HabitWidgetEntry(date: .now, completedCount: data.completed, totalCount: data.total, habitNames: data.names, habitCompleted: data.done))
        }
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HabitWidgetEntry>) -> Void) {
        let data = fetchData()
        let entry = HabitWidgetEntry(date: .now, completedCount: data.completed, totalCount: data.total, habitNames: data.names, habitCompleted: data.done)

        // Refresh every 30 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: .now) ?? .now
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        completion(timeline)
    }
}

// MARK: - Small Widget

struct SmallWidgetView: View {
    let entry: HabitWidgetEntry

    private var progress: Double {
        guard entry.totalCount > 0 else { return 0 }
        return Double(entry.completedCount) / Double(entry.totalCount)
    }

    var body: some View {
        VStack(spacing: 8) {
            // Progress ring
            ZStack {
                Circle()
                    .strokeBorder(Color.green.opacity(0.2), lineWidth: 5)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 0) {
                    Text("\(entry.completedCount)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                    Text("/\(entry.totalCount)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 60, height: 60)

            Text("Tendril")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

// MARK: - Medium Widget

struct MediumWidgetView: View {
    let entry: HabitWidgetEntry

    private var progress: Double {
        guard entry.totalCount > 0 else { return 0 }
        return Double(entry.completedCount) / Double(entry.totalCount)
    }

    var body: some View {
        HStack(spacing: 16) {
            // Progress ring
            ZStack {
                Circle()
                    .strokeBorder(Color.green.opacity(0.2), lineWidth: 5)
                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 0) {
                    Text("\(entry.completedCount)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                    Text("/\(entry.totalCount)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 60, height: 60)

            // Habit list
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(zip(entry.habitNames.indices, entry.habitNames)), id: \.0) { index, name in
                    HStack(spacing: 6) {
                        Image(systemName: entry.habitCompleted[index] ? "checkmark.circle.fill" : "circle")
                            .font(.caption)
                            .foregroundStyle(entry.habitCompleted[index] ? .green : .secondary)
                        Text(name)
                            .font(.caption)
                            .foregroundStyle(entry.habitCompleted[index] ? .secondary : .primary)
                            .lineLimit(1)
                    }
                }

                if entry.totalCount > entry.habitNames.count {
                    Text("+\(entry.totalCount - entry.habitNames.count) more")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

// MARK: - Widget Bundle

@main
struct TendrilWidgetBundle: WidgetBundle {
    var body: some Widget {
        TendrilHomeWidget()
        HabitProgressLiveActivity()
    }
}

// MARK: - Home Screen Widget

struct TendrilHomeWidget: Widget {
    let kind: String = "TendrilWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TendrilWidgetProvider()) { entry in
            switch WidgetFamily.systemSmall {
            default:
                SmallWidgetView(entry: entry)
            }
        }
        .configurationDisplayName("Tendril")
        .description("Track your daily habits at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
