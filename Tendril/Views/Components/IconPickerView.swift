import SwiftUI

/// Grid picker for habit icons with premium polish.
///
/// Polish: outer container with hairline border + soft gradient backdrop,
/// per-cell scale-on-press with glow ring on selection, SF Symbol bounce
/// on selection, haptic feedback, Reduce Motion respected.
struct IconPickerView: View {
    @Binding var selectedIcon: String
    var accentColor: Color = .tendrilGreen

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    // Concentric radii: outer container ≈ inner cell + padding.
    private let outerRadius: CGFloat = 20
    private let cellRadius: CGFloat = 12

    private let columns: [GridItem] = Array(
        repeating: GridItem(.flexible(), spacing: TendrilSpacing.md),
        count: 6
    )

    private let icons: [String] = [
        // Wellness & Mind
        "leaf.fill", "brain.head.profile", "heart.fill", "lungs.fill",
        "figure.mind.and.body", "moon.fill", "sun.max.fill", "drop.fill",

        // Fitness
        "figure.run", "figure.walk", "figure.yoga", "dumbbell.fill",
        "bicycle", "figure.swimming", "sportscourt.fill", "flame.fill",

        // Learning & Work
        "book.fill", "pencil.line", "graduationcap.fill", "lightbulb.fill",
        "laptopcomputer", "briefcase.fill", "doc.text.fill", "globe",

        // Daily Life
        "cup.and.saucer.fill", "fork.knife", "bed.double.fill", "alarm.fill",
        "music.note", "paintbrush.fill", "camera.fill", "star.fill",

        // Nature & Calm
        "tree.fill", "cloud.fill", "sparkles", "circle.fill",
        "pawprint.fill", "hare.fill", "tortoise.fill", "bird.fill",
    ]

    private let iconLabels: [String: String] = [
        "leaf.fill": "Leaf", "brain.head.profile": "Brain", "heart.fill": "Heart",
        "lungs.fill": "Lungs", "figure.mind.and.body": "Mindfulness", "moon.fill": "Moon",
        "sun.max.fill": "Sun", "drop.fill": "Water drop", "figure.run": "Running",
        "figure.walk": "Walking", "figure.yoga": "Yoga", "dumbbell.fill": "Dumbbell",
        "bicycle": "Bicycle", "figure.swimming": "Swimming", "sportscourt.fill": "Sports court",
        "flame.fill": "Flame", "book.fill": "Book", "pencil.line": "Pencil",
        "graduationcap.fill": "Graduation cap", "lightbulb.fill": "Lightbulb",
        "laptopcomputer": "Laptop", "briefcase.fill": "Briefcase", "doc.text.fill": "Document",
        "globe": "Globe", "cup.and.saucer.fill": "Cup", "fork.knife": "Fork and knife",
        "bed.double.fill": "Bed", "alarm.fill": "Alarm", "music.note": "Music note",
        "paintbrush.fill": "Paintbrush", "camera.fill": "Camera", "star.fill": "Star",
        "tree.fill": "Tree", "cloud.fill": "Cloud", "sparkles": "Sparkles",
        "circle.fill": "Circle", "pawprint.fill": "Paw print", "hare.fill": "Rabbit",
        "tortoise.fill": "Tortoise", "bird.fill": "Bird",
    ]

    // MARK: - Body

    var body: some View {
        LazyVGrid(columns: columns, spacing: TendrilSpacing.md) {
            ForEach(icons, id: \.self) { icon in
                iconButton(for: icon)
            }
        }
        .padding(TendrilSpacing.md)
        .background(containerSurface)
    }

    // MARK: - Icon Button

    private func iconButton(for icon: String) -> some View {
        let isSelected = selectedIcon == icon

        return Button {
            handleSelection(of: icon)
        } label: {
            Image(systemName: icon)
                .font(.title3.weight(.semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(isSelected ? Color.white : accentColor)
                .symbolEffect(.bounce, value: isSelected && selectedIcon == icon)
                .frame(width: 44, height: 44)
                .background(iconCellBackground(isSelected: isSelected))
                .overlay(iconCellGlow(isSelected: isSelected))
                .overlay(iconCellBorder(isSelected: isSelected))
                .scaleEffect(isSelected ? (reduceMotion ? 1.0 : 1.06) : 1.0)
                .animation(
                    reduceMotion ? nil : TendrilSpring.interactive,
                    value: isSelected
                )
                .contentShape(RoundedRectangle(cornerRadius: cellRadius, style: .continuous))
        }
        .buttonStyle(IconCellButtonStyle(reduceMotion: reduceMotion))
        .accessibilityLabel(iconLabels[icon] ?? icon)
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
        .accessibilityHint(Text("Select \(iconLabels[icon] ?? icon) as habit icon"))
    }

    private func iconCellBackground(isSelected: Bool) -> some View {
        RoundedRectangle(cornerRadius: cellRadius, style: .continuous)
            .fill(
                isSelected
                    ? AnyShapeStyle(
                        LinearGradient(
                            colors: [
                                accentColor,
                                accentColor.opacity(0.82),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    : AnyShapeStyle(accentColor.opacity(colorScheme == .dark ? 0.14 : 0.10))
            )
            .shadow(
                color: isSelected
                    ? accentColor.opacity(colorScheme == .dark ? 0.45 : 0.30)
                    : .clear,
                radius: isSelected ? 10 : 0,
                x: 0,
                y: isSelected ? 4 : 0
            )
    }

    private func iconCellGlow(isSelected: Bool) -> some View {
        RoundedRectangle(cornerRadius: cellRadius, style: .continuous)
            .stroke(accentColor.opacity(isSelected ? 0.40 : 0.0), lineWidth: 3)
            .blur(radius: isSelected && !reduceMotion ? 5 : 0)
            .opacity(isSelected ? 1 : 0)
            .allowsHitTesting(false)
    }

    private func iconCellBorder(isSelected: Bool) -> some View {
        RoundedRectangle(cornerRadius: cellRadius, style: .continuous)
            .strokeBorder(
                isSelected
                    ? Color.white.opacity(0.35)
                    : Color.white.opacity(colorScheme == .dark ? 0.06 : 0.0),
                lineWidth: isSelected ? 1 : 0.5
            )
    }

    // MARK: - Container Surface

    private var containerSurface: some View {
        RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        accentColor.opacity(colorScheme == .dark ? 0.08 : 0.05),
                        accentColor.opacity(0.0),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .background(
                RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                    .fill(Color(.secondarySystemBackground).opacity(colorScheme == .dark ? 0.50 : 0.40))
            )
            .overlay(
                RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                    .strokeBorder(
                        colorScheme == .dark
                            ? Color.white.opacity(0.08)
                            : Color.black.opacity(0.05),
                        lineWidth: 0.5
                    )
            )
            .shadow(
                color: .black.opacity(colorScheme == .dark ? 0.20 : 0.05),
                radius: 10,
                x: 0,
                y: 3
            )
    }

    // MARK: - Actions

    private func handleSelection(of icon: String) {
        FeedbackManager.shared.selection()

        if reduceMotion {
            selectedIcon = icon
        } else {
            withAnimation(TendrilSpring.interactive) {
                selectedIcon = icon
            }
        }
    }
}

// MARK: - Icon Cell Button Style

private struct IconCellButtonStyle: ButtonStyle {
    let reduceMotion: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? (reduceMotion ? 1.0 : 0.92) : 1.0)
            .opacity(configuration.isPressed ? 0.88 : 1.0)
            .animation(
                reduceMotion ? nil : TendrilSpring.press,
                value: configuration.isPressed
            )
    }
}

#Preview {
    IconPickerView(selectedIcon: .constant("leaf.fill"))
        .padding()
}
