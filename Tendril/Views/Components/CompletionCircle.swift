import SwiftUI

struct CompletionCircle: View {
    let isCompleted: Bool
    let color: Color
    let size: CGFloat
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(isCompleted: Bool, color: Color, size: CGFloat = 44) {
        self.isCompleted = isCompleted
        self.color = color
        self.size = size
    }

    var body: some View {
        ZStack {
            // Background ring — always visible
            Circle()
                .strokeBorder(
                    isCompleted ? color : color.opacity(0.25),
                    lineWidth: 3
                )
                .frame(width: size, height: size)

            // Subtle inner shadow on incomplete state
            if !isCompleted {
                Circle()
                    .fill(
                        .shadow(.inner(color: color.opacity(0.08), radius: 3, x: 0, y: 2))
                    )
                    .foregroundStyle(.clear)
                    .frame(width: size - 6, height: size - 6)
            }

            // Filled state
            if isCompleted {
                Circle()
                    .fill(color)
                    .frame(width: size, height: size)
                    .shadow(color: color.opacity(0.4), radius: 8, x: 0, y: 3)
                    .transition(.scale(scale: 0.01).combined(with: .opacity))

                // Checkmark
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.4, weight: .bold))
                    .foregroundStyle(.white)
                    .transition(.scale(scale: 0.3).combined(with: .opacity))
                    .symbolEffect(.bounce, value: isCompleted)
            }
        }
        .animation(
            reduceMotion ? .none : .spring(response: 0.3, dampingFraction: 0.5),
            value: isCompleted
        )
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 20) {
        CompletionCircle(isCompleted: false, color: .green)
        CompletionCircle(isCompleted: true, color: .green)
        CompletionCircle(isCompleted: true, color: .orange)
        CompletionCircle(isCompleted: true, color: .blue, size: 48)
    }
    .padding()
}
