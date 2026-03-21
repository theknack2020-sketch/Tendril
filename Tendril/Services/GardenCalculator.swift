import Foundation

enum GardenStage: Int, CaseIterable {
    case barren = 0     // 0-25% consistency
    case sprouting = 1  // 25-50%
    case growing = 2    // 50-75%
    case flourishing = 3 // 75-100%

    var title: String {
        switch self {
        case .barren: "Bare Soil"
        case .sprouting: "First Sprouts"
        case .growing: "Growing Strong"
        case .flourishing: "Flourishing"
        }
    }

    var subtitle: String {
        switch self {
        case .barren: "Complete habits to see your garden grow"
        case .sprouting: "Your seeds are taking root"
        case .growing: "Beautiful progress — keep going"
        case .flourishing: "Your garden is thriving!"
        }
    }

    static func from(consistency: Double) -> GardenStage {
        switch consistency {
        case ..<0.25: .barren
        case 0.25..<0.50: .sprouting
        case 0.50..<0.75: .growing
        default: .flourishing
        }
    }
}

enum GardenCalculator {
    static func calculateStage(habits: [Habit]) -> GardenStage {
        guard !habits.isEmpty else { return .barren }
        let avg = habits.map(\.consistency).reduce(0, +) / Double(habits.count)
        return GardenStage.from(consistency: avg)
    }

    /// Returns 0.0-1.0 representing today's progress
    static func todayProgress(habits: [Habit]) -> Double {
        guard !habits.isEmpty else { return 0 }
        let completed = Double(habits.filter(\.isCompletedToday).count)
        return completed / Double(habits.count)
    }
}
