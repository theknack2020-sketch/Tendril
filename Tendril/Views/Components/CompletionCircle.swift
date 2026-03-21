import SwiftUI

struct CompletionCircle: View {
    let isCompleted: Bool
    let color: Color
    let size: CGFloat

    init(isCompleted: Bool, color: Color, size: CGFloat = 30) {
        self.isCompleted = isCompleted
        self.color = color
        self.size = size
    }

    var body: some View {
        ZStack {
            // Outer ring
            Circle()
                .strokeBorder(
                    isCompleted ? color : color.opacity(0.3),
                    lineWidth: 2.5
                )
                .frame(width: size, height: size)

            // Fill
            if isCompleted {
                Circle()
                    .fill(color)
                    .frame(width: size, height: size)
                    .transition(.scale(scale: 0.01).combined(with: .opacity))

                // Checkmark
                Image(systemName: "checkmark")
                    .font(.system(size: size * 0.42, weight: .bold))
                    .foregroundStyle(.white)
                    .transition(.scale(scale: 0.3).combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.55, blendDuration: 0), value: isCompleted)
    }
}

#Preview {
    HStack(spacing: 20) {
        CompletionCircle(isCompleted: false, color: .green)
        CompletionCircle(isCompleted: true, color: .green)
        CompletionCircle(isCompleted: true, color: .orange)
        CompletionCircle(isCompleted: true, color: .blue, size: 40)
    }
    .padding()
}
