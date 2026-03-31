import SwiftUI

// MARK: - App Theme System

enum TendrilAppTheme: String, CaseIterable, Identifiable {
    // Free themes
    case sage
    case cream
    case midnight

    // Pro themes
    case ocean
    case sunset
    case lavender
    case rose
    case amber
    case forest
    case charcoal

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .sage: "Sage"
        case .cream: "Cream"
        case .midnight: "Midnight"
        case .ocean: "Ocean"
        case .sunset: "Sunset"
        case .lavender: "Lavender"
        case .rose: "Rose"
        case .amber: "Amber"
        case .forest: "Forest"
        case .charcoal: "Charcoal"
        }
    }

    var isFree: Bool {
        switch self {
        case .sage, .cream, .midnight: true
        default: false
        }
    }

    var isPro: Bool { !isFree }

    var accent: Color {
        switch self {
        case .sage:     Color(red: 0.45, green: 0.63, blue: 0.44)
        case .cream:    Color(red: 0.72, green: 0.62, blue: 0.48)
        case .midnight: Color(red: 0.45, green: 0.55, blue: 0.75)
        case .ocean:    Color(red: 0.25, green: 0.55, blue: 0.78)
        case .sunset:   Color(red: 0.90, green: 0.50, blue: 0.40)
        case .lavender: Color(red: 0.62, green: 0.50, blue: 0.80)
        case .rose:     Color(red: 0.85, green: 0.45, blue: 0.55)
        case .amber:    Color(red: 0.85, green: 0.68, blue: 0.30)
        case .forest:   Color(red: 0.28, green: 0.52, blue: 0.35)
        case .charcoal: Color(red: 0.50, green: 0.50, blue: 0.52)
        }
    }

    var cardLight: Color {
        switch self {
        case .sage:     Color(red: 0.96, green: 0.97, blue: 0.94)
        case .cream:    Color(red: 0.98, green: 0.96, blue: 0.92)
        case .midnight: Color(red: 0.14, green: 0.16, blue: 0.22)
        case .ocean:    Color(red: 0.93, green: 0.96, blue: 0.98)
        case .sunset:   Color(red: 0.99, green: 0.96, blue: 0.94)
        case .lavender: Color(red: 0.96, green: 0.95, blue: 0.98)
        case .rose:     Color(red: 0.99, green: 0.95, blue: 0.96)
        case .amber:    Color(red: 0.99, green: 0.97, blue: 0.92)
        case .forest:   Color(red: 0.94, green: 0.97, blue: 0.94)
        case .charcoal: Color(red: 0.96, green: 0.96, blue: 0.96)
        }
    }

    var cardDark: Color {
        switch self {
        case .sage:     Color(red: 0.15, green: 0.16, blue: 0.15)
        case .cream:    Color(red: 0.18, green: 0.16, blue: 0.14)
        case .midnight: Color(red: 0.10, green: 0.12, blue: 0.18)
        case .ocean:    Color(red: 0.12, green: 0.15, blue: 0.20)
        case .sunset:   Color(red: 0.18, green: 0.14, blue: 0.13)
        case .lavender: Color(red: 0.16, green: 0.14, blue: 0.20)
        case .rose:     Color(red: 0.18, green: 0.14, blue: 0.16)
        case .amber:    Color(red: 0.18, green: 0.16, blue: 0.12)
        case .forest:   Color(red: 0.12, green: 0.16, blue: 0.13)
        case .charcoal: Color(red: 0.14, green: 0.14, blue: 0.14)
        }
    }

    func card(_ scheme: ColorScheme) -> Color {
        scheme == .dark ? cardDark : cardLight
    }

    var gradient: LinearGradient {
        LinearGradient(
            colors: [accent, accent.opacity(0.7)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Preview swatch colors for the theme picker
    var swatchColors: [Color] {
        [accent, cardLight, accent.opacity(0.5)]
    }
}

// MARK: - Theme Manager

@Observable
final class ThemeManager: @unchecked Sendable {
    static let shared = ThemeManager()

    var currentTheme: TendrilAppTheme {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "appTheme")
        }
    }

    private init() {
        let saved = UserDefaults.standard.string(forKey: "appTheme") ?? "sage"
        self.currentTheme = TendrilAppTheme(rawValue: saved) ?? .sage
    }

    func setTheme(_ theme: TendrilAppTheme) {
        currentTheme = theme
    }
}

// MARK: - Environment Key

private struct AppThemeKey: EnvironmentKey {
    static let defaultValue: TendrilAppTheme = .sage
}

extension EnvironmentValues {
    var appTheme: TendrilAppTheme {
        get { self[AppThemeKey.self] }
        set { self[AppThemeKey.self] = newValue }
    }
}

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
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.25 : 0.08), radius: 8, x: 0, y: 4)
    }
}

struct TendrilStatCardModifier: ViewModifier {
    let accentColor: Color
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .padding()
            .background(Color.tendrilCard(colorScheme))
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: accentColor.opacity(0.15), radius: 10, x: 0, y: 4)
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.2 : 0.05), radius: 4, x: 0, y: 2)
    }
}

struct TendrilButtonPressModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme

    func body(content: Content) -> some View {
        content
            .shadow(color: .black.opacity(colorScheme == .dark ? 0.3 : 0.1), radius: 6, x: 0, y: 3)
    }
}

extension View {
    func tendrilCard() -> some View {
        modifier(TendrilCardModifier())
    }

    func tendrilStatCard(accent: Color = .clear) -> some View {
        modifier(TendrilStatCardModifier(accentColor: accent))
    }

    func tendrilButtonShadow() -> some View {
        modifier(TendrilButtonPressModifier())
    }
}

// MARK: - Gradient Presets

enum TendrilGradient {
    /// Hero banner gradient — green-to-teal for headers
    static let heroBanner = LinearGradient(
        colors: [Color.tendrilGreen, Color.tendrilGreen.opacity(0.7)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Subtle ambient gradient for card overlays
    static func cardOverlay(_ color: Color) -> LinearGradient {
        LinearGradient(
            colors: [color.opacity(0.08), color.opacity(0.02)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// CTA button gradient — bold green
    static let ctaButton = LinearGradient(
        colors: [Color.tendrilGreen, Color(red: 0.35, green: 0.55, blue: 0.35)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Onboarding page background gradient
    static let onboardingBackground = LinearGradient(
        colors: {
            #if os(watchOS)
            return [Color.black, Color.tendrilGreen.opacity(0.05)]
            #else
            return [Color(.systemBackground), Color.tendrilGreen.opacity(0.05)]
            #endif
        }(),
        startPoint: .top,
        endPoint: .bottom
    )

    /// Stats section header gradient
    static let statsHeader = LinearGradient(
        colors: [Color.tendrilGreen.opacity(0.12), Color.tendrilGreen.opacity(0.03)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Weekly review hero gradient
    static let weeklyReviewHero = LinearGradient(
        colors: [Color.yellow.opacity(0.15), Color.orange.opacity(0.05)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Achievement badge gradient
    static func achievementGlow(_ color: Color) -> RadialGradient {
        RadialGradient(
            colors: [color.opacity(0.2), color.opacity(0.05)],
            center: .center,
            startRadius: 0,
            endRadius: 40
        )
    }

    /// Paywall hero gradient
    static let paywallHero: LinearGradient = {
        #if os(watchOS)
        let bgColor = Color.black
        #else
        let bgColor = Color(.systemGroupedBackground)
        #endif
        return LinearGradient(
            colors: [
                Color.tendrilGreen.opacity(0.15),
                Color(red: 0.35, green: 0.55, blue: 0.35).opacity(0.08),
                bgColor,
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }()
}

// MARK: - Spring Presets

enum TendrilSpring {
    /// Standard interactive spring — buttons, toggles
    static let interactive = Animation.spring(duration: 0.35, bounce: 0.2)

    /// Bouncy spring — checkmarks, celebrations
    static let bouncy = Animation.spring(duration: 0.5, bounce: 0.4)

    /// Gentle spring — card appearances, sheet present
    static let gentle = Animation.spring(duration: 0.6, bounce: 0.15)

    /// Snappy spring — tab switches, segment changes
    static let snappy = Animation.spring(duration: 0.25, bounce: 0.1)

    /// Float-in spring — list item entrance
    static let floatIn = Animation.spring(duration: 0.5, bounce: 0.25)

    /// Scale spring — button press/release
    static let press = Animation.spring(duration: 0.2, bounce: 0.3)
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

// MARK: - Animated Appear Modifier

struct AnimatedAppearModifier: ViewModifier {
    let delay: Double
    @State private var appeared = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : (reduceMotion ? 0 : 12))
            .scaleEffect(appeared ? 1 : (reduceMotion ? 1 : 0.96))
            .onAppear {
                if reduceMotion {
                    appeared = true
                } else {
                    withAnimation(TendrilSpring.floatIn.delay(delay)) {
                        appeared = true
                    }
                }
            }
    }
}

extension View {
    /// Staggered float-in appearance with accessibility support
    func animatedAppear(delay: Double = 0) -> some View {
        modifier(AnimatedAppearModifier(delay: delay))
    }
}

// MARK: - Primary CTA Button Style (Scale Press)

struct PrimaryCTAButtonStyle: ButtonStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? (reduceMotion ? 1 : 0.95) : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(reduceMotion ? .none : .spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
