import SwiftUI

enum Achievement: String, CaseIterable, Identifiable {
    case firstStep      // Complete first habit
    case firstWeek      // 7-day streak
    case twoWeeks       // 14-day streak
    case oneMonth       // 30-day streak
    case centurion      // 100-day streak
    case perfectWeek    // 7/7 days in a week, all habits
    case earlyBird      // Complete all habits before noon
    case tenHabits      // Track 10 different habits total
    case hundredCheckins // 100 total completions

    var id: String { rawValue }

    var title: String {
        switch self {
        case .firstStep: "First Step"
        case .firstWeek: "One Week Strong"
        case .twoWeeks: "Fortnight"
        case .oneMonth: "Monthly Master"
        case .centurion: "Centurion"
        case .perfectWeek: "Perfect Week"
        case .earlyBird: "Early Bird"
        case .tenHabits: "Diversified"
        case .hundredCheckins: "Century Club"
        }
    }

    var description: String {
        switch self {
        case .firstStep: "Completed your very first habit"
        case .firstWeek: "Maintained a 7-day streak"
        case .twoWeeks: "Maintained a 14-day streak"
        case .oneMonth: "Maintained a 30-day streak"
        case .centurion: "Maintained a 100-day streak"
        case .perfectWeek: "Completed every habit for 7 days straight"
        case .earlyBird: "Finished all habits before noon"
        case .tenHabits: "Created 10 different habits"
        case .hundredCheckins: "Reached 100 total check-ins"
        }
    }

    var icon: String {
        switch self {
        case .firstStep: "leaf.fill"
        case .firstWeek: "flame.fill"
        case .twoWeeks: "flame.fill"
        case .oneMonth: "trophy.fill"
        case .centurion: "crown.fill"
        case .perfectWeek: "star.fill"
        case .earlyBird: "sunrise.fill"
        case .tenHabits: "square.grid.3x3.fill"
        case .hundredCheckins: "checkmark.seal.fill"
        }
    }

    var color: Color {
        switch self {
        case .firstStep: .green
        case .firstWeek: .orange
        case .twoWeeks: .orange
        case .oneMonth: .yellow
        case .centurion: .purple
        case .perfectWeek: .yellow
        case .earlyBird: .cyan
        case .tenHabits: .blue
        case .hundredCheckins: .mint
        }
    }

    static func earned(habits: [Habit]) -> Set<Achievement> {
        var earned: Set<Achievement> = []
        let totalCompletions = habits.reduce(0) { $0 + $1.completions.count }
        let bestStreak = habits.map(\.longestStreak).max() ?? 0

        // First completion
        if totalCompletions >= 1 { earned.insert(.firstStep) }

        // Streak milestones
        if bestStreak >= 7 { earned.insert(.firstWeek) }
        if bestStreak >= 14 { earned.insert(.twoWeeks) }
        if bestStreak >= 30 { earned.insert(.oneMonth) }
        if bestStreak >= 100 { earned.insert(.centurion) }

        // Total habits
        if habits.count >= 10 { earned.insert(.tenHabits) }

        // Total completions
        if totalCompletions >= 100 { earned.insert(.hundredCheckins) }

        return earned
    }
}
