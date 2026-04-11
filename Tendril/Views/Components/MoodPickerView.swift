import SwiftUI

/// Floating mood picker that appears after completing a habit.
///
/// Polish: double-bezel container, soft ambient shadow, radial gradient backdrop,
/// per-option scale-on-press with glow ring on selection, haptic feedback,
/// Reduce Motion respected.
struct MoodPickerView: View {
    let habitName: String
    let onSelect: (Mood) -> Void
    let onSkip: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme
    @State private var appeared = false
    @State private var selectedMood: Mood?

    // Concentric corner radii (outer − inner padding = inner).
    private let outerRadius: CGFloat = 24
    private let outerPadding: CGFloat = 6
    private var innerRadius: CGFloat {
        outerRadius - outerPadding
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: TendrilSpacing.lg) {
            titleBlock
            moodRow
            skipButton
        }
        .padding(.horizontal, TendrilSpacing.xl)
        .padding(.vertical, TendrilSpacing.lg)
        .background(innerSurface)
        .padding(outerPadding)
        .background(outerShell)
        .shadow(
            color: .black.opacity(colorScheme == .dark ? 0.35 : 0.12),
            radius: 22,
            x: 0,
            y: 10
        )
        .shadow(
            color: .black.opacity(colorScheme == .dark ? 0.18 : 0.04),
            radius: 3,
            x: 0,
            y: 1
        )
        .onAppear {
            if reduceMotion {
                appeared = true
            } else {
                withAnimation(TendrilSpring.gentle) {
                    appeared = true
                }
            }
        }
    }

    // MARK: - Title

    private var titleBlock: some View {
        VStack(spacing: TendrilSpacing.xs) {
            Text(String(localized: "How do you feel?"))
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)

            Text(String(localized: "After completing \(habitName)"))
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Mood Row

    private var moodRow: some View {
        HStack(spacing: TendrilSpacing.md) {
            ForEach(Array(Mood.allCases.enumerated()), id: \.element.id) { index, mood in
                moodButton(for: mood, index: index)
            }
        }
    }

    private func moodButton(for mood: Mood, index: Int) -> some View {
        let isSelected = selectedMood == mood

        return Button {
            handleSelection(of: mood)
        } label: {
            VStack(spacing: TendrilSpacing.xs) {
                Text(mood.emoji)
                    .font(.title2)
                    .scaleEffect(isSelected ? (reduceMotion ? 1.0 : 1.2) : 1.0)

                Text(mood.label)
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(isSelected ? mood.color : .secondary)
            }
            .frame(width: 56, height: 56)
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .background(moodCellBackground(for: mood, selected: isSelected))
            .overlay(moodCellGlow(for: mood, selected: isSelected))
            .overlay(moodCellBorder(for: mood, selected: isSelected))
        }
        .buttonStyle(MoodCellButtonStyle(reduceMotion: reduceMotion))
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : (reduceMotion ? 0 : 10))
        .animation(
            reduceMotion
                ? nil
                : TendrilSpring.floatIn.delay(Double(index) * 0.06),
            value: appeared
        )
        .accessibilityLabel(mood.label)
        .accessibilityAddTraits(isSelected ? [.isSelected, .isButton] : .isButton)
        .accessibilityHint(Text("Rate how you feel as \(mood.label)"))
    }

    private func moodCellBackground(for mood: Mood, selected: Bool) -> some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(
                selected
                    ? AnyShapeStyle(
                        LinearGradient(
                            colors: [
                                mood.color.opacity(0.22),
                                mood.color.opacity(0.08),
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    : AnyShapeStyle(Color(.tertiarySystemFill))
            )
    }

    private func moodCellGlow(for mood: Mood, selected: Bool) -> some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .stroke(mood.color.opacity(selected ? 0.35 : 0.0), lineWidth: 3)
            .blur(radius: selected && !reduceMotion ? 4 : 0)
            .opacity(selected ? 1 : 0)
            .allowsHitTesting(false)
    }

    private func moodCellBorder(for mood: Mood, selected: Bool) -> some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .strokeBorder(
                selected ? mood.color.opacity(0.55) : Color.white.opacity(0.08),
                lineWidth: selected ? 1.5 : 0.5
            )
    }

    // MARK: - Skip

    private var skipButton: some View {
        Button {
            FeedbackManager.shared.light()
            onSkip()
        } label: {
            Text(String(localized: "Skip"))
                .font(.footnote.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, TendrilSpacing.md)
                .padding(.vertical, TendrilSpacing.xs)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(MoodCellButtonStyle(reduceMotion: reduceMotion))
        .accessibilityLabel("Skip mood tracking")
    }

    // MARK: - Surfaces (Double-Bezel)

    private var innerSurface: some View {
        ZStack {
            RoundedRectangle(cornerRadius: innerRadius, style: .continuous)
                .fill(.ultraThinMaterial)

            // Soft radial accent glow to break the flatness of the material fill.
            RoundedRectangle(cornerRadius: innerRadius, style: .continuous)
                .fill(
                    RadialGradient(
                        colors: [
                            Color.tendrilGreen.opacity(colorScheme == .dark ? 0.14 : 0.10),
                            Color.tendrilGreen.opacity(0.0),
                        ],
                        center: .topLeading,
                        startRadius: 0,
                        endRadius: 220
                    )
                )
                .allowsHitTesting(false)

            // Inner highlight for that machined-aluminum feel.
            RoundedRectangle(cornerRadius: innerRadius, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(colorScheme == .dark ? 0.12 : 0.7),
                            Color.white.opacity(0.0),
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 0.8
                )
                .allowsHitTesting(false)
        }
    }

    private var outerShell: some View {
        RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
            .fill(
                colorScheme == .dark
                    ? Color.white.opacity(0.05)
                    : Color.black.opacity(0.04)
            )
            .overlay(
                RoundedRectangle(cornerRadius: outerRadius, style: .continuous)
                    .strokeBorder(
                        colorScheme == .dark
                            ? Color.white.opacity(0.10)
                            : Color.black.opacity(0.06),
                        lineWidth: 0.5
                    )
            )
    }

    // MARK: - Actions

    private func handleSelection(of mood: Mood) {
        FeedbackManager.shared.selection()

        if reduceMotion {
            selectedMood = mood
        } else {
            withAnimation(TendrilSpring.bouncy) {
                selectedMood = mood
            }
        }

        // Brief delay so the user sees the selection bounce before dismissal.
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(320))
            onSelect(mood)
        }
    }
}

// MARK: - Mood Cell Button Style

private struct MoodCellButtonStyle: ButtonStyle {
    let reduceMotion: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? (reduceMotion ? 1.0 : 0.94) : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(
                reduceMotion ? nil : TendrilSpring.press,
                value: configuration.isPressed
            )
    }
}

#Preview {
    MoodPickerView(
        habitName: "Meditate",
        onSelect: { _ in },
        onSkip: {}
    )
    .padding()
}
