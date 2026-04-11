import SwiftData
import SwiftUI

struct CalendarHeatmapView: View {
    let habits: [Habit]
    let monthsToShow: Int

    @State private var selectedDate: Date?
    @State private var tooltipPosition: CGPoint = .zero
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    // Dynamic Type-aware cell and legend sizes. On iPad regular width we
    // enlarge the cells so the heatmap fills the available space nicely.
    @ScaledMetric(relativeTo: .caption2) private var baseCellSize: CGFloat = 10
    @ScaledMetric(relativeTo: .caption2) private var weekdayColumnWidth: CGFloat = 16
    @ScaledMetric(relativeTo: .caption2) private var legendSwatchSize: CGFloat = 12
    @ScaledMetric(relativeTo: .caption) private var tooltipSwatchSize: CGFloat = 12

    init(habits: [Habit], monthsToShow: Int = 3) {
        self.habits = habits
        self.monthsToShow = monthsToShow
    }

    private var calendar: Calendar {
        Calendar.current
    }

    private var dateRange: [Date] {
        let today = calendar.startOfDay(for: .now)
        guard let start = calendar.date(byAdding: .month, value: -monthsToShow, to: today) else { return [] }

        var dates: [Date] = []
        var current = start
        while current <= today {
            dates.append(current)
            current = calendar.date(byAdding: .day, value: 1, to: current)!
        }
        return dates
    }

    private func completionRatio(for date: Date) -> Double {
        guard !habits.isEmpty else { return 0 }

        let activeHabits = habits.filter { calendar.startOfDay(for: $0.createdAt) <= date }
        guard !activeHabits.isEmpty else { return 0 }

        let completedCount = activeHabits.count(where: { $0.isCompletedOn(date) })
        return Double(completedCount) / Double(activeHabits.count)
    }

    private func cellColor(for ratio: Double) -> Color {
        if ratio == 0 { return Color(.systemGray5) }
        if ratio < 0.25 { return Color(red: 0.75, green: 0.90, blue: 0.72) }
        if ratio < 0.50 { return Color(red: 0.55, green: 0.80, blue: 0.50) }
        if ratio < 0.75 { return Color(red: 0.38, green: 0.68, blue: 0.35) }
        if ratio < 1.0 { return Color(red: 0.28, green: 0.55, blue: 0.25) }
        return Color(red: 0.20, green: 0.45, blue: 0.18)
    }

    private var weekdays: [String] {
        let symbols = calendar.veryShortWeekdaySymbols
        let firstWeekday = calendar.firstWeekday
        return Array(symbols[(firstWeekday - 1)...]) + Array(symbols[..<(firstWeekday - 1)])
    }

    /// Effective cell size — scales with Dynamic Type and iPad regular width.
    private var cellSize: CGFloat {
        let ipadBoost: CGFloat = horizontalSizeClass == .regular ? 1.4 : 1.0
        return baseCellSize * ipadBoost
    }

    private let cellSpacing: CGFloat = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Weekday labels + grid
            HStack(alignment: .top, spacing: 3) {
                // Weekday labels
                VStack(spacing: cellSpacing) {
                    ForEach(Array(weekdays.enumerated()), id: \.offset) { _, day in
                        Text(day)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .frame(width: weekdayColumnWidth, height: cellSize)
                    }
                }
                .accessibilityHidden(true)

                // Heatmap grid
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHGrid(rows: Array(repeating: GridItem(.fixed(cellSize), spacing: cellSpacing), count: 7), spacing: cellSpacing) {
                        // Pad start to align with correct weekday
                        if let firstDate = dateRange.first {
                            let weekday = calendar.component(.weekday, from: firstDate)
                            let adjustedWeekday = (weekday - calendar.firstWeekday + 7) % 7
                            ForEach(0 ..< adjustedWeekday, id: \.self) { _ in
                                Color.clear.frame(width: cellSize, height: cellSize)
                            }
                        }

                        ForEach(dateRange, id: \.self) { date in
                            let ratio = completionRatio(for: date)
                            let isToday = calendar.isDateInToday(date)
                            let isSelected = selectedDate.map { calendar.isDate($0, inSameDayAs: date) } ?? false

                            RoundedRectangle(cornerRadius: 2.5)
                                .fill(cellColor(for: ratio))
                                .frame(width: cellSize, height: cellSize)
                                .shadow(
                                    color: ratio == 1.0 ? .green.opacity(0.2) : .clear,
                                    radius: 3, x: 0, y: 1
                                )
                                .overlay {
                                    if isToday {
                                        RoundedRectangle(cornerRadius: 2.5)
                                            .strokeBorder(
                                                AngularGradient(
                                                    colors: [.tendrilGreen, .tendrilGreen.opacity(0.5), .tendrilGreen],
                                                    center: .center
                                                ),
                                                lineWidth: 1.5
                                            )
                                    } else if isSelected {
                                        RoundedRectangle(cornerRadius: 2.5)
                                            .strokeBorder(.primary.opacity(0.5), lineWidth: 1)
                                    }
                                }
                                .scaleEffect(isSelected ? 1.3 : 1.0)
                                .animation(.spring(duration: 0.2, bounce: 0.3), value: isSelected)
                                .onTapGesture {
                                    FeedbackManager.shared.selection()
                                    withAnimation(TendrilSpring.interactive) {
                                        if isSelected {
                                            selectedDate = nil
                                        } else {
                                            selectedDate = date
                                        }
                                    }
                                }
                                .accessibilityLabel("\(date.formatted(.dateTime.month().day())): \(Int(ratio * 100)) percent")
                        }
                    }
                }
                .defaultScrollAnchor(.trailing)
            }

            // Tooltip for selected date
            if let selected = selectedDate {
                let ratio = completionRatio(for: selected)
                HStack(spacing: TendrilSpacing.sm) {
                    RoundedRectangle(cornerRadius: 2.5)
                        .fill(cellColor(for: ratio))
                        .frame(width: tooltipSwatchSize, height: tooltipSwatchSize)

                    Text(selected.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.primary)

                    Spacer()

                    HStack(spacing: 4) {
                        Text("\(Int(ratio * 100))%")
                            .font(.caption.bold())
                            .foregroundStyle(ratio == 1.0 ? .green : ratio > 0 ? .orange : .secondary)
                            .contentTransition(.numericText())
                        Text("completed")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.horizontal, TendrilSpacing.md)
                .padding(.vertical, TendrilSpacing.sm)
                .background(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .fill(.ultraThinMaterial)
                        .shadow(color: .black.opacity(0.08), radius: 4, x: 0, y: 2)
                )
                .transition(.opacity.combined(with: .move(edge: .top)))
                .accessibilityElement(children: .combine)
                .accessibilityLabel("\(selected.formatted(.dateTime.month().day().weekday(.wide))): \(Int(ratio * 100)) percent completed")
            }

            // Legend
            HStack(spacing: 4) {
                Text("Less")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                ForEach([0.0, 0.25, 0.5, 0.75, 1.0], id: \.self) { ratio in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(cellColor(for: ratio))
                        .frame(width: legendSwatchSize, height: legendSwatchSize)
                }
                Text("More")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Legend: from less completions to more completions")
        }
    }
}
