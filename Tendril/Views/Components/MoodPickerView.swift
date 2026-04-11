import SwiftUI

/// Floating mood picker that appears after completing a habit
struct MoodPickerView: View {
    let habitName: String
    let onSelect: (Mood) -> Void
    let onSkip: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    @State private var selectedMood: Mood?

    var body: some View {
        VStack(spacing: 16) {
            // Title
            VStack(spacing: 4) {
                Text(String(localized: "How do you feel?"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)

                Text(String(localized: "After completing \(habitName)"))
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
            }

            // Mood buttons
            HStack(spacing: 12) {
                ForEach(Array(Mood.allCases.enumerated()), id: \.element.id) { index, mood in
                    Button {
                        FeedbackManager.shared.selection()
                        withAnimation(TendrilSpring.interactive) {
                            selectedMood = mood
                        }
                        // Brief delay so user sees selection, then dismiss
                        Task { @MainActor in
                            try? await Task.sleep(for: .milliseconds(300))
                            onSelect(mood)
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(mood.emoji)
                                .font(.title2)
                                .scaleEffect(selectedMood == mood ? 1.2 : 1.0)

                            Text(mood.label)
                                .font(.caption2.weight(.medium))
                                .foregroundStyle(selectedMood == mood ? mood.color : .secondary)
                        }
                        .frame(width: 56, height: 56)
                        .background(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(selectedMood == mood
                                    ? mood.color.opacity(0.12)
                                    : Color(.tertiarySystemFill))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(
                                    selectedMood == mood ? mood.color.opacity(0.4) : .clear,
                                    lineWidth: 1.5
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .opacity(appeared ? 1 : 0)
                    .offset(y: appeared ? 0 : 10)
                    .animation(
                        reduceMotion ? .none :
                            .spring(duration: 0.4, bounce: 0.2).delay(Double(index) * 0.06),
                        value: appeared
                    )
                    .accessibilityLabel("\(mood.label) mood")
                    .accessibilityAddTraits(selectedMood == mood ? .isSelected : [])
                }
            }

            // Skip button
            Button {
                FeedbackManager.shared.light()
                onSkip()
            } label: {
                Text(String(localized: "Skip"))
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            .accessibilityLabel("Skip mood tracking")
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
        )
        .onAppear {
            withAnimation(reduceMotion ? .none : .easeOut(duration: 0.3)) {
                appeared = true
            }
        }
    }
}

#Preview {
    MoodPickerView(
        habitName: "Meditate",
        onSelect: { mood in print("Selected: \(mood)") },
        onSkip: { print("Skipped") }
    )
    .padding()
}
