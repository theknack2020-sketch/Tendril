import SwiftUI

enum HabitColor: String, CaseIterable, Identifiable {
    case sage
    case terracotta
    case ocean
    case lavender
    case amber
    case stone
    case moss
    case coral
    case slate
    case plum

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .sage: Color(red: 0.56, green: 0.68, blue: 0.55)
        case .terracotta: Color(red: 0.80, green: 0.52, blue: 0.40)
        case .ocean: Color(red: 0.35, green: 0.58, blue: 0.70)
        case .lavender: Color(red: 0.65, green: 0.55, blue: 0.78)
        case .amber: Color(red: 0.85, green: 0.70, blue: 0.35)
        case .stone: Color(red: 0.60, green: 0.58, blue: 0.55)
        case .moss: Color(red: 0.40, green: 0.60, blue: 0.42)
        case .coral: Color(red: 0.90, green: 0.50, blue: 0.50)
        case .slate: Color(red: 0.45, green: 0.52, blue: 0.58)
        case .plum: Color(red: 0.55, green: 0.35, blue: 0.55)
        }
    }

    var displayName: String {
        rawValue.capitalized
    }

    static func from(_ string: String) -> HabitColor {
        HabitColor(rawValue: string) ?? .sage
    }
}
