import SwiftUI

// MARK: - Color Palette

extension Color {
    // Primary brand colors
    static let tendrilGreen = Color(red: 0.45, green: 0.63, blue: 0.44)
    static let tendrilCream = Color(red: 0.97, green: 0.95, blue: 0.91)
    static let tendrilStone = Color(red: 0.62, green: 0.58, blue: 0.53)

    // Surface colors
    static let tendrilCardLight = Color(red: 0.98, green: 0.97, blue: 0.94)
    static let tendrilCardDark = Color(red: 0.15, green: 0.16, blue: 0.15)

    static func tendrilCard(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? tendrilCardDark : tendrilCardLight
    }
}

// MARK: - Typography

struct TendrilFont {
    static func largeTitle(_ weight: Font.Weight = .bold) -> Font {
        .system(size: 34, weight: weight, design: .rounded)
    }

    static func title(_ weight: Font.Weight = .semibold) -> Font {
        .system(size: 22, weight: weight, design: .rounded)
    }

    static func headline(_ weight: Font.Weight = .semibold) -> Font {
        .system(size: 17, weight: weight, design: .rounded)
    }

    static func body(_ weight: Font.Weight = .regular) -> Font {
        .system(size: 17, weight: weight, design: .default)
    }

    static func caption(_ weight: Font.Weight = .regular) -> Font {
        .system(size: 12, weight: weight, design: .default)
    }

    static func stat() -> Font {
        .system(size: 28, weight: .bold, design: .rounded).monospacedDigit()
    }
}

// MARK: - View Modifiers

struct TendrilCardModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.tendrilCard(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

extension View {
    func tendrilCard() -> some View {
        modifier(TendrilCardModifier())
    }
}

// MARK: - Spacing

enum TendrilSpacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}
