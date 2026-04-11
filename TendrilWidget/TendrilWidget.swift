import AppIntents
import OSLog
import SwiftData
import SwiftUI
import WidgetKit

private let widgetLogger = Logger(subsystem: "com.ufuk.tendril", category: "widget")

// MARK: - Timeline Entry

struct HabitWidgetEntry: TimelineEntry {
    let date: Date
    let completedCount: Int
    let totalCount: Int
    let habits: [HabitSnapshot]

    /// Identifier for deep link fallback when the user taps the widget background.
    /// Widget extension doesn't need the full Habit type — a lightweight snapshot
    /// keeps the timeline entry `Sendable` and cheap to serialize.
    struct HabitSnapshot: Identifiable, Hashable {
        let id: UUID
        let name: String
        let icon: String
        let isCompleted: Bool
    }
}

// MARK: - Timeline Provider

/// Lightweight result returned by `TendrilWidgetProvider.fetchData()`.
/// A nominal type avoids the `large_tuple` SwiftLint violation and keeps the
/// downstream call sites easy to read.
private struct WidgetDataSnapshot {
    var completed: Int
    var total: Int
    var habits: [HabitWidgetEntry.HabitSnapshot]

    static let empty = WidgetDataSnapshot(completed: 0, total: 0, habits: [])
}

struct TendrilWidgetProvider: TimelineProvider {
    /// Maximum habits to display in the largest (systemLarge) widget layout.
    /// systemMedium truncates further; small/accessory families show a single glance number.
    private static let maxHabitsLarge = 8

    private func fetchData() -> WidgetDataSnapshot {
        guard let groupURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.ufuk.tendril"
        ) else { return .empty }

        let dbURL = groupURL.appendingPathComponent("Tendril.sqlite")
        guard FileManager.default.fileExists(atPath: dbURL.path) else { return .empty }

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
            var snapshots: [HabitWidgetEntry.HabitSnapshot] = []

            // Fetch enough rows for systemLarge. Downstream views slice further.
            for habit in habits.prefix(Self.maxHabitsLarge) {
                let isComplete = habit.completions.contains {
                    calendar.isDate($0.date, inSameDayAs: today)
                }
                snapshots.append(
                    HabitWidgetEntry.HabitSnapshot(
                        id: habit.id,
                        name: habit.name,
                        icon: habit.icon,
                        isCompleted: isComplete
                    )
                )
            }

            // Count completions over the full fetched list so the "3 of 7"
            // glance number stays correct even if we only show the prefix.
            let fullCompleted = habits.reduce(into: 0) { partial, habit in
                if habit.completions.contains(where: { calendar.isDate($0.date, inSameDayAs: today) }) {
                    partial += 1
                }
            }

            return WidgetDataSnapshot(completed: fullCompleted, total: habits.count, habits: snapshots)
        } catch {
            let message = error.localizedDescription
            widgetLogger.error("TendrilWidgetProvider fetchData failed: \(message, privacy: .public)")
            return .empty
        }
    }

    func placeholder(in _: Context) -> HabitWidgetEntry {
        HabitWidgetEntry(
            date: .now,
            completedCount: 3,
            totalCount: 5,
            habits: [
                .init(id: UUID(), name: "Meditate", icon: "leaf.fill", isCompleted: true),
                .init(id: UUID(), name: "Read", icon: "book.fill", isCompleted: true),
                .init(id: UUID(), name: "Exercise", icon: "figure.run", isCompleted: false),
                .init(id: UUID(), name: "Water", icon: "drop.fill", isCompleted: false),
                .init(id: UUID(), name: "Journal", icon: "square.and.pencil", isCompleted: false),
            ]
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (HabitWidgetEntry) -> Void) {
        if context.isPreview {
            completion(placeholder(in: context))
            return
        }
        let data = fetchData()
        completion(
            HabitWidgetEntry(
                date: .now,
                completedCount: data.completed,
                totalCount: data.total,
                habits: data.habits
            )
        )
    }

    func getTimeline(in _: Context, completion: @escaping (Timeline<HabitWidgetEntry>) -> Void) {
        let data = fetchData()
        let entry = HabitWidgetEntry(
            date: .now,
            completedCount: data.completed,
            totalCount: data.total,
            habits: data.habits
        )

        // Refresh every 30 minutes. Button(intent:) taps also trigger
        // `WidgetCenter.shared.reloadAllTimelines()` from inside
        // `CompleteHabitIntent.perform()` so interactive updates don't wait
        // for this periodic schedule.
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: .now) ?? .now
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

// MARK: - Shared helpers

/// Deep link URL the tap on the widget background navigates to.
/// Widget URL scheme is registered in the main app's `Info.plist`.
let widgetDeepLinkURL = URL(string: "tendril://today")

/// Computed helpers shared across widget family views. `internal` access so
/// `LargeWidgetView` (in a sibling file within this widget extension target)
/// can read `progress` and the pre-sliced habit lists.
extension HabitWidgetEntry {
    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    var mediumHabits: ArraySlice<HabitSnapshot> {
        habits.prefix(5)
    }

    var largeHabits: ArraySlice<HabitSnapshot> {
        habits.prefix(8)
    }
}

// MARK: - Small Widget

struct SmallWidgetView: View {
    let entry: HabitWidgetEntry

    var body: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .strokeBorder(Color.green.opacity(0.2), lineWidth: 5)
                Circle()
                    .trim(from: 0, to: entry.progress)
                    .stroke(Color.green, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))

                VStack(spacing: 0) {
                    Text("\(entry.completedCount)")
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .accessibilityLabel("\(entry.completedCount) completed")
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
    }
}

// MARK: - Medium Widget (interactive)

struct MediumWidgetView: View {
    let entry: HabitWidgetEntry

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .strokeBorder(Color.green.opacity(0.2), lineWidth: 5)
                Circle()
                    .trim(from: 0, to: entry.progress)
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
            .accessibilityElement(children: .combine)
            .accessibilityLabel("\(entry.completedCount) of \(entry.totalCount) habits done today")

            VStack(alignment: .leading, spacing: 4) {
                ForEach(entry.mediumHabits) { snapshot in
                    InteractiveHabitRow(snapshot: snapshot, compact: true)
                }

                if entry.totalCount > entry.mediumHabits.count {
                    Text("+\(entry.totalCount - entry.mediumHabits.count) more")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)
        }
    }
}

// `LargeWidgetView` lives in `TendrilWidgetLargeView.swift` to keep the
// primary timeline / bundle file focused.

// MARK: - Interactive Row

/// A habit row with a `Button(intent:)` checkbox that fires
/// `CompleteHabitIntent(habitID:)`. Tapping toggles today's completion
/// without launching the app (iOS 17+). Marked `internal` so the split-out
/// `LargeWidgetView` in `TendrilWidgetLargeView.swift` can reuse it.
struct InteractiveHabitRow: View {
    let snapshot: HabitWidgetEntry.HabitSnapshot
    let compact: Bool

    var body: some View {
        Button(intent: CompleteHabitIntent(habitID: snapshot.id.uuidString)) {
            HStack(spacing: 8) {
                Image(systemName: snapshot.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(compact ? .caption : .subheadline)
                    .foregroundStyle(snapshot.isCompleted ? .green : .secondary)
                    .contentTransition(.symbolEffect(.replace))

                Text(snapshot.name)
                    .font(compact ? .caption : .subheadline)
                    .foregroundStyle(snapshot.isCompleted ? .secondary : .primary)
                    .lineLimit(1)
                    .strikethrough(snapshot.isCompleted, color: .secondary)

                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityDescription)
        .accessibilityHint(snapshot.isCompleted ? "Already done today" : "Tap to mark complete")
    }

    private var accessibilityDescription: String {
        "\(snapshot.name), \(snapshot.isCompleted ? "completed" : "not completed")"
    }
}

// Accessory widget views (circular, rectangular, inline) live in
// `TendrilWidgetAccessoryViews.swift` to keep this file focused on the
// home-screen system families and timeline provider.

// MARK: - Family-aware Entry View

struct TendrilWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: HabitWidgetEntry

    var body: some View {
        Group {
            switch family {
            case .systemSmall:
                SmallWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            case .systemMedium:
                MediumWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            case .systemLarge:
                LargeWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            case .accessoryCircular:
                AccessoryCircularView(entry: entry)
            case .accessoryRectangular:
                AccessoryRectangularView(entry: entry)
            case .accessoryInline:
                AccessoryInlineView(entry: entry)
            default:
                SmallWidgetView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            }
        }
        // Tapping the non-interactive background opens the Today tab via the
        // `tendril://` URL scheme registered in the main app's Info.plist.
        .widgetURL(widgetDeepLinkURL)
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
            TendrilWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Tendril")
        .description("Track your daily habits at a glance. Tap a habit to check it off.")
        .supportedFamilies([
            .systemSmall,
            .systemMedium,
            .systemLarge,
            .accessoryCircular,
            .accessoryRectangular,
            .accessoryInline,
        ])
    }
}
