import SwiftUI

struct IconPickerView: View {
    @Binding var selectedIcon: String
    var accentColor: Color = .green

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

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
            ForEach(icons, id: \.self) { icon in
                Button {
                    selectedIcon = icon
                } label: {
                    Image(systemName: icon)
                        .font(.title3)
                        .frame(width: 40, height: 40)
                        .foregroundStyle(selectedIcon == icon ? .white : accentColor)
                        .background {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selectedIcon == icon ? accentColor : accentColor.opacity(0.1))
                        }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(icon)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    IconPickerView(selectedIcon: .constant("leaf.fill"))
        .padding()
}
