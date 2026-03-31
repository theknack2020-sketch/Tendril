import SwiftUI

/// Time-of-day grouping for habits (Productive-style morning/afternoon/evening blocks)
enum TimeBlock: String, CaseIterable, Identifiable, Codable {
    case anytime
    case morning
    case afternoon
    case evening

    var id: String {
        rawValue
    }

    var displayName: String {
        switch self {
        case .anytime: String(localized: "Anytime")
        case .morning: String(localized: "Morning")
        case .afternoon: String(localized: "Afternoon")
        case .evening: String(localized: "Evening")
        }
    }

    var icon: String {
        switch self {
        case .anytime: "clock"
        case .morning: "sunrise.fill"
        case .afternoon: "sun.max.fill"
        case .evening: "moon.stars.fill"
        }
    }

    var shortLabel: String {
        switch self {
        case .anytime: "Any"
        case .morning: "AM"
        case .afternoon: "PM"
        case .evening: "Eve"
        }
    }

    var color: Color {
        switch self {
        case .anytime: .secondary
        case .morning: .orange
        case .afternoon: .yellow
        case .evening: .indigo
        }
    }

    /// Suggested time range for display
    var timeRange: String {
        switch self {
        case .anytime: ""
        case .morning: "6:00 – 12:00"
        case .afternoon: "12:00 – 18:00"
        case .evening: "18:00 – 24:00"
        }
    }

    /// Whether this block is currently active based on time of day
    var isCurrentBlock: Bool {
        let hour = Calendar.current.component(.hour, from: Date())
        return switch self {
        case .anytime: true
        case .morning: hour >= 6 && hour < 12
        case .afternoon: hour >= 12 && hour < 18
        case .evening: hour >= 18 || hour < 6
        }
    }

    /// The currently active time block
    static var current: TimeBlock {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour >= 6, hour < 12 { return .morning }
        if hour >= 12, hour < 18 { return .afternoon }
        return .evening
    }
}
