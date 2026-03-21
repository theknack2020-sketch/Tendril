import SwiftUI
import SwiftData

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    @State private var habitName = ""
    @State private var selectedIcon = "sun.max"

    private let pages: [(icon: String, titleKey: String, subtitleKey: String)] = [
        ("leaf.fill", "onboarding_title_1", "onboarding_sub_1"),
        ("lock.shield.fill", "onboarding_title_2", "onboarding_sub_2"),
        ("chart.line.uptrend.xyaxis", "onboarding_title_3", "onboarding_sub_3")
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                ForEach(0..<3, id: \.self) { index in
                    welcomePage(index: index)
                        .tag(index)
                }

                createHabitPage
                    .tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .animation(.easeInOut(duration: 0.3), value: currentPage)

            bottomSection
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
        }
        .background(Color(.systemBackground))
    }

    // MARK: - Welcome Pages

    private func welcomePage(index: Int) -> some View {
        let page = pages[index]
        return VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.tendrilGreen.opacity(0.12))
                    .frame(width: 120, height: 120)

                Image(systemName: page.icon)
                    .font(.system(size: 48, weight: .medium))
                    .foregroundStyle(Color.tendrilGreen)
            }

            VStack(spacing: 12) {
                Text(String(localized: String.LocalizationValue(page.titleKey)))
                    .font(TendrilFont.title(.bold))
                    .multilineTextAlignment(.center)

                Text(String(localized: String.LocalizationValue(page.subtitleKey)))
                    .font(TendrilFont.body())
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            Spacer()
            Spacer()
        }
    }

    // MARK: - Create Habit Page

    private var createHabitPage: some View {
        VStack(spacing: 24) {
            Spacer()

            ZStack {
                Circle()
                    .fill(Color.tendrilGreen.opacity(0.12))
                    .frame(width: 120, height: 120)

                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 48, weight: .medium))
                    .foregroundStyle(Color.tendrilGreen)
            }

            VStack(spacing: 12) {
                Text("onboarding_create_title")
                    .font(TendrilFont.title(.bold))
                    .multilineTextAlignment(.center)

                Text("onboarding_create_sub")
                    .font(TendrilFont.body())
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }

            VStack(spacing: 16) {
                TextField(String(localized: "habit_placeholder"), text: $habitName)
                    .font(TendrilFont.body())
                    .padding()
                    .background(Color(.secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                quickSuggestions
            }
            .padding(.horizontal, 32)

            Spacer()
            Spacer()
        }
    }

    private var quickSuggestions: some View {
        let suggestions = [
            ("sun.max", "Meditate"),
            ("figure.walk", "Walk"),
            ("book", "Read"),
            ("drop", "Drink Water"),
            ("bed.double", "Sleep Early")
        ]

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(suggestions, id: \.1) { icon, name in
                    Button {
                        habitName = name
                        selectedIcon = icon
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: icon)
                                .font(.caption)
                            Text(name)
                                .font(TendrilFont.caption())
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(
                            habitName == name
                                ? Color.tendrilGreen.opacity(0.15)
                                : Color(.tertiarySystemBackground)
                        )
                        .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - Bottom Section

    private var bottomSection: some View {
        VStack(spacing: 16) {
            // Page indicators
            HStack(spacing: 8) {
                ForEach(0..<4, id: \.self) { index in
                    Circle()
                        .fill(index == currentPage ? Color.tendrilGreen : Color(.tertiaryLabel))
                        .frame(width: index == currentPage ? 10 : 6,
                               height: index == currentPage ? 10 : 6)
                        .animation(.spring(response: 0.3), value: currentPage)
                }
            }

            Button {
                if currentPage < 3 {
                    withAnimation {
                        currentPage += 1
                    }
                } else {
                    completeOnboarding()
                }
            } label: {
                Text(currentPage == 3
                     ? (habitName.isEmpty
                        ? String(localized: "onboarding_skip")
                        : String(localized: "onboarding_start"))
                     : String(localized: "continue"))
                    .font(TendrilFont.body(.semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.tendrilGreen)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    // MARK: - Actions

    private func completeOnboarding() {
        if !habitName.trimmingCharacters(in: .whitespaces).isEmpty {
            let habit = Habit(
                name: habitName.trimmingCharacters(in: .whitespaces),
                icon: selectedIcon,
                color: "sage"
            )
            modelContext.insert(habit)
        }
        withAnimation {
            hasCompletedOnboarding = true
        }
    }
}

#Preview {
    OnboardingView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
