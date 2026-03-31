import SwiftUI

/// Post-completion mood tracking — how the user feels after completing a habit
enum Mood: String, CaseIterable, Identifiable, Codable, Sendable {
    case great
    case good
    case okay
    case low

    var id: String { rawValue }

    var emoji: String {
        return switch self {
        case .great: "😊"
        case .good: "🙂"
        case .okay: "😐"
        case .low: "😔"
        }
    }

    var label: String {
        return switch self {
        case .great: String(localized: "Great")
        case .good: String(localized: "Good")
        case .okay: String(localized: "Okay")
        case .low: String(localized: "Low")
        }
    }

    var color: Color {
        return switch self {
        case .great: .green
        case .good: Color.tendrilGreen
        case .okay: .orange
        case .low: .red
        }
    }

    /// Numeric value for averaging (4=great, 1=low)
    var score: Double {
        return switch self {
        case .great: 4.0
        case .good: 3.0
        case .okay: 2.0
        case .low: 1.0
        }
    }

    /// Create from score for display
    static func fromScore(_ score: Double) -> Mood {
        switch score {
        case 3.5...: .great
        case 2.5 ..< 3.5: .good
        case 1.5 ..< 2.5: .okay
        default: .low
        }
    }
}
