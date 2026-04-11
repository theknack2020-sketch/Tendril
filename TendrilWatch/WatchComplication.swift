import OSLog
import SwiftData
import SwiftUI
import WidgetKit

// MARK: - Logger

/// Dedicated logger for the watchOS complication timeline provider. Errors
/// emitted from the shared-container fetch are surfaced via Console.app and
/// sysdiagnose so we can investigate silent "0 of 0" renders that previously
/// hid genuine failures.
private let complicationLogger = Logger(
    subsystem: "com.ufuk.tendril",
    category: "watch.complication"
)

// MARK: - Watch Complication Entry

struct TendrilComplicationEntry: TimelineEntry {
    let date: Date
    let completedCount: Int
    let totalCount: Int
    let progress: Double
    /// `true` when the underlying data fetch failed. Views can render a
    /// neutral placeholder instead of a misleading "0 of 0" count.
    let isPlaceholder: Bool

    init(
        date: Date,
        completedCount: Int,
        totalCount: Int,
        progress: Double,
        isPlaceholder: Bool = false
    ) {
        self.date = date
        self.completedCount = completedCount
        self.totalCount = totalCount
        self.progress = progress
        self.isPlaceholder = isPlaceholder
    }
}

// MARK: - Timeline Provider

struct TendrilComplicationProvider: TimelineProvider {
    /// Number of entries to project into the future. Six entries at 15 minute
    /// intervals cover the next 90 minutes so watchOS has fresh snapshots to
    /// render while we wait for the next reload budget slot.
    private static let entryCount = 6

    /// Gap between successive entries. watchOS caps widget timeline budgets,
    /// so 15 minute spacing keeps us inside the daily allowance while still
    /// updating frequently enough to feel live.
    private static let entryInterval: TimeInterval = 15 * 60

    func placeholder(in _: Context) -> TendrilComplicationEntry {
        TendrilComplicationEntry(
            date: .now,
            completedCount: 3,
            totalCount: 5,
            progress: 0.6
        )
    }

    func getSnapshot(
        in context: Context,
        completion: @escaping (TendrilComplicationEntry) -> Void
    ) {
        if context.isPreview {
            completion(placeholder(in: context))
            return
        }
        completion(makeEntry(at: .now))
    }

    func getTimeline(
        in _: Context,
        completion: @escaping (Timeline<TendrilComplicationEntry>) -> Void
    ) {
        let now = Date()
        let snapshot = makeEntry(at: now)

        // Project the same snapshot forward so the complication keeps
        // rendering accurate data between reloads. If the user completes a
        // habit in the meantime, `WidgetCenter.shared.reloadAllTimelines()`
        // from the main app will force a refresh before these entries expire.
        var entries: [TendrilComplicationEntry] = []
        entries.reserveCapacity(Self.entryCount)
        for offset in 0 ..< Self.entryCount {
            let date = now.addingTimeInterval(Double(offset) * Self.entryInterval)
            entries.append(
                TendrilComplicationEntry(
                    date: date,
                    completedCount: snapshot.completedCount,
                    totalCount: snapshot.totalCount,
                    progress: snapshot.progress,
                    isPlaceholder: snapshot.isPlaceholder
                )
            )
        }

        let nextReload = now.addingTimeInterval(Self.entryInterval)
        completion(Timeline(entries: entries, policy: .after(nextReload)))
    }

    // MARK: - Data

    private func makeEntry(at date: Date) -> TendrilComplicationEntry {
        do {
            let data = try fetchData()
            let progress = data.total > 0
                ? Double(data.completed) / Double(data.total)
                : 0
            return TendrilComplicationEntry(
                date: date,
                completedCount: data.completed,
                totalCount: data.total,
                progress: progress
            )
        } catch {
            complicationLogger.error(
                "Failed to fetch habit data for complication: \(error.localizedDescription, privacy: .public)"
            )
            // Return an explicit placeholder instead of (0, 0) so the view
            // can render a neutral state rather than a misleading score.
            return TendrilComplicationEntry(
                date: date,
                completedCount: 0,
                totalCount: 0,
                progress: 0,
                isPlaceholder: true
            )
        }
    }

    private func fetchData() throws -> (completed: Int, total: Int) {
        guard let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.ufuk.tendril"
        ) else {
            complicationLogger.error("App Group container URL unavailable for group.com.ufuk.tendril")
            throw ComplicationDataError.appGroupUnavailable
        }

        let dbURL = groupURL.appendingPathComponent("Tendril.sqlite")
        guard FileManager.default.fileExists(atPath: dbURL.path) else {
            complicationLogger.notice(
                "Shared SwiftData store not yet present at \(dbURL.path, privacy: .public); waiting for first sync"
            )
            throw ComplicationDataError.storeMissing
        }

        let schema = Schema([Habit.self, HabitCompletion.self])
        let config = ModelConfiguration(
            "Tendril",
            schema: schema,
            url: dbURL,
            allowsSave: false
        )
        let container = try ModelContainer(for: schema, configurations: [config])
        let context = ModelContext(container)

        let descriptor = FetchDescriptor<Habit>(
            predicate: #Predicate<Habit> { !$0.isArchived }
        )
        let habits = try context.fetch(descriptor)
        let completed = habits.filter(\.isCompletedToday).count
        return (completed, habits.count)
    }
}

// MARK: - Errors

private enum ComplicationDataError: Error, LocalizedError {
    case appGroupUnavailable
    case storeMissing

    var errorDescription: String? {
        switch self {
        case .appGroupUnavailable:
            "App Group container could not be resolved"
        case .storeMissing:
            "Shared SwiftData store is not available yet"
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
        .accessibilityLabel(accessibilityDescription)
    }

    private var rectangularView: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Tendril")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundStyle(.green)
                    .widgetAccentable()

                Text(primaryLabel)
                    .font(.system(size: 13, weight: .medium, design: .rounded))

                ProgressView(value: entry.progress)
                    .tint(.green)
            }
        }
        .accessibilityLabel(accessibilityDescription)
    }

    private var inlineView: some View {
        HStack(spacing: 4) {
            Image(systemName: "leaf.fill")
            Text(inlineLabel)
        }
        .accessibilityLabel(accessibilityDescription)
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
                Text(inlineLabel)
            }
            .gaugeStyle(.accessoryLinearCapacity)
            .tint(.green)
        }
    }

    // MARK: - Labels

    private var primaryLabel: String {
        entry.isPlaceholder ? "— / —" : "\(entry.completedCount)/\(entry.totalCount) done"
    }

    private var inlineLabel: String {
        entry.isPlaceholder ? "—" : "\(entry.completedCount)/\(entry.totalCount)"
    }

    private var accessibilityDescription: String {
        if entry.isPlaceholder {
            return "Tendril data unavailable"
        }
        return "\(entry.completedCount) of \(entry.totalCount) habits done"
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
