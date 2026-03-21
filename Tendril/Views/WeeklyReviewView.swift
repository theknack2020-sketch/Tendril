import SwiftUI
import SwiftData

struct WeeklyReviewView: View {
    let habits: [Habit]
    @Environment(\.dismiss) private var dismiss

    private var calendar: Calendar { Calendar.current }

    private var weekStart: Date {
        let today = calendar.startOfDay(for: .now)
        let weekday = calendar.component(.weekday, from: today)
        let daysToSubtract = (weekday - calendar.firstWeekday + 7) % 7
        return calendar.date(byAdding: .day, value: -6, to: today) ?? today
    }

    private var weekDays: [Date] {
        (0..<7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekStart) }
    }

    private var weeklyConsistency: Double {
        guard !habits.isEmpty else { return 0 }
        let total = habits.count * 7
        var completed = 0
        for day in weekDays {
            for habit in habits {
                if habit.isCompletedOn(day) { completed += 1 }
            }
        }
        return Double(completed) / Double(total)
    }

    private var bestDay: (date: Date, count: Int)? {
        weekDays.map { day in
            (day, habits.filter { $0.isCompletedOn(day) }.count)
        }.max(by: { $0.count < $1.count })
    }

    private var bestHabit: Habit? {
        habits.max { a, b in
            weekCompletions(for: a) < weekCompletions(for: b)
        }
    }

    private func weekCompletions(for habit: Habit) -> Int {
        weekDays.filter { habit.isCompletedOn($0) }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: TendrilSpacing.xl) {
                    // Header
                    VStack(spacing: TendrilSpacing.sm) {
                        Image(systemName: "sparkles")
                            .font(.largeTitle)
                            .foregroundStyle(.yellow)

                        Text("Your Week")
                            .font(TendrilFont.title(.bold))

                        Text(weekDateRange)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, TendrilSpacing.xl)

                    // Big number
                    VStack(spacing: 4) {
                        Text("\(Int(weeklyConsistency * 100))%")
                            .font(.system(size: 64, weight: .bold, design: .rounded))
                            .foregroundStyle(weeklyConsistency >= 0.75 ? .green : weeklyConsistency >= 0.5 ? .orange : .red)

                        Text("Weekly Consistency")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    // Daily breakdown
                    VStack(alignment: .leading, spacing: TendrilSpacing.sm) {
                        Text("Daily Breakdown")
                            .font(TendrilFont.headline())

                        HStack(spacing: 6) {
                            ForEach(weekDays, id: \.self) { day in
                                let count = habits.filter { $0.isCompletedOn(day) }.count
                                let ratio = habits.isEmpty ? 0 : Double(count) / Double(habits.count)
                                VStack(spacing: 4) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(ratio == 0 ? Color(.systemGray5) : .green.opacity(0.3 + ratio * 0.7))
                                        .frame(height: 40)

                                    Text(day.formatted(.dateTime.weekday(.narrow)))
                                        .font(.system(size: 10))
                                        .foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    .tendrilCard()

                    // Highlights
                    VStack(alignment: .leading, spacing: TendrilSpacing.md) {
                        Text("Highlights")
                            .font(TendrilFont.headline())

                        if let best = bestDay {
                            HighlightRow(
                                icon: "star.fill",
                                color: .yellow,
                                title: "Best Day",
                                detail: "\(best.date.formatted(.dateTime.weekday(.wide))) — \(best.count)/\(habits.count) habits"
                            )
                        }

                        if let habit = bestHabit {
                            HighlightRow(
                                icon: "trophy.fill",
                                color: .orange,
                                title: "Most Consistent",
                                detail: "\(habit.name) — \(weekCompletions(for: habit))/7 days"
                            )
                        }

                        HighlightRow(
                            icon: "checkmark.circle.fill",
                            color: .green,
                            title: "Total Check-ins",
                            detail: "\(weekDays.reduce(0) { sum, day in sum + habits.filter { $0.isCompletedOn(day) }.count }) this week"
                        )
                    }
                    .tendrilCard()

                    // Encouragement
                    Text(encouragement)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private var weekDateRange: String {
        let start = weekDays.first ?? .now
        let end = weekDays.last ?? .now
        return "\(start.formatted(.dateTime.month().day())) — \(end.formatted(.dateTime.month().day()))"
    }

    private var encouragement: String {
        switch weeklyConsistency {
        case 0..<0.25: "Every journey starts with a single step. Keep showing up."
        case 0.25..<0.50: "You're building momentum. Stay consistent."
        case 0.50..<0.75: "Solid week! Your habits are taking root."
        case 0.75..<1.0: "Outstanding consistency! Your garden is thriving."
        default: "Perfect week! You're unstoppable. 🌿"
        }
    }
}

struct HighlightRow: View {
    let icon: String
    let color: Color
    let title: String
    let detail: String

    var body: some View {
        HStack(spacing: TendrilSpacing.md) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}

#Preview {
    WeeklyReviewView(habits: [])
}
