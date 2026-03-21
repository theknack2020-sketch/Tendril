import SwiftUI
import SwiftData

struct CalendarHeatmapView: View {
    let habits: [Habit]
    let monthsToShow: Int

    @State private var selectedDate: Date?

    init(habits: [Habit], monthsToShow: Int = 3) {
        self.habits = habits
        self.monthsToShow = monthsToShow
    }

    private var calendar: Calendar { Calendar.current }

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

        let completedCount = activeHabits.filter { $0.isCompletedOn(date) }.count
        return Double(completedCount) / Double(activeHabits.count)
    }

    private func cellColor(for ratio: Double) -> Color {
        if ratio == 0 { return Color(.systemGray5) }
        if ratio < 0.5 { return Color.green.opacity(0.3) }
        if ratio < 1.0 { return Color.green.opacity(0.6) }
        return Color.green
    }

    private var weekdays: [String] {
        let symbols = calendar.veryShortWeekdaySymbols
        let firstWeekday = calendar.firstWeekday
        return Array(symbols[(firstWeekday - 1)...]) + Array(symbols[..<(firstWeekday - 1)])
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Weekday labels + grid
            HStack(alignment: .top, spacing: 3) {
                // Weekday labels
                VStack(spacing: 3) {
                    ForEach(Array(weekdays.enumerated()), id: \.offset) { _, day in
                        Text(day)
                            .font(.system(size: 9))
                            .foregroundStyle(.secondary)
                            .frame(width: 14, height: 14)
                    }
                }

                // Heatmap grid
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHGrid(rows: Array(repeating: GridItem(.fixed(14), spacing: 3), count: 7), spacing: 3) {
                        // Pad start to align with correct weekday
                        if let firstDate = dateRange.first {
                            let weekday = calendar.component(.weekday, from: firstDate)
                            let adjustedWeekday = (weekday - calendar.firstWeekday + 7) % 7
                            ForEach(0..<adjustedWeekday, id: \.self) { _ in
                                Color.clear.frame(width: 14, height: 14)
                            }
                        }

                        ForEach(dateRange, id: \.self) { date in
                            let ratio = completionRatio(for: date)
                            let isToday = calendar.isDateInToday(date)

                            RoundedRectangle(cornerRadius: 2)
                                .fill(cellColor(for: ratio))
                                .frame(width: 14, height: 14)
                                .overlay {
                                    if isToday {
                                        RoundedRectangle(cornerRadius: 2)
                                            .strokeBorder(.primary.opacity(0.4), lineWidth: 1)
                                    }
                                }
                                .onTapGesture {
                                    selectedDate = date
                                }
                        }
                    }
                }
                .defaultScrollAnchor(.trailing)
            }

            // Selected date detail
            if let selected = selectedDate {
                HStack {
                    Text(selected.formatted(.dateTime.month().day().weekday(.wide)))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    let ratio = completionRatio(for: selected)
                    Text("\(Int(ratio * 100))%")
                        .font(.caption.bold())
                        .foregroundStyle(ratio == 1.0 ? .green : .secondary)
                }
                .padding(.top, 4)
            }

            // Legend
            HStack(spacing: 4) {
                Text("Less")
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
                ForEach([0.0, 0.3, 0.6, 1.0], id: \.self) { ratio in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(cellColor(for: ratio))
                        .frame(width: 12, height: 12)
                }
                Text("More")
                    .font(.system(size: 9))
                    .foregroundStyle(.secondary)
            }
        }
    }
}
