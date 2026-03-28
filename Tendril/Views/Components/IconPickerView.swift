import SwiftUI

struct IconPickerView: View {
    @Binding var selectedIcon: String
    var accentColor: Color = .green
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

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
        "tortoise.fill": "Tortoise", "bird.fill": "Bird"
    ]

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 12) {
            ForEach(icons, id: \.self) { icon in
                Button {
                    FeedbackManager.shared.selection()
                    withAnimation(TendrilSpring.interactive) {
                        selectedIcon = icon
                    }
                } label: {
                    Image(systemName: icon)
                        .font(.title3)
                        .frame(width: 40, height: 40)
                        .foregroundStyle(selectedIcon == icon ? .white : accentColor)
                        .background {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(selectedIcon == icon ? accentColor : accentColor.opacity(0.1))
                                .shadow(color: selectedIcon == icon ? accentColor.opacity(0.3) : .clear, radius: 4, x: 0, y: 2)
                        }
                        .scaleEffect(selectedIcon == icon ? 1.08 : 1.0)
                        .animation(reduceMotion ? .none : TendrilSpring.interactive, value: selectedIcon)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(iconLabels[icon] ?? icon)
                .accessibilityAddTraits(selectedIcon == icon ? .isSelected : [])
                .accessibilityHint("Select \(iconLabels[icon] ?? icon) as habit icon")
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    IconPickerView(selectedIcon: .constant("leaf.fill"))
        .padding()
}
