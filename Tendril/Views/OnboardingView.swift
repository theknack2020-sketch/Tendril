import SwiftData
import SwiftUI

// MARK: - Onboarding Pulsing Glow Phase

private enum GlowPhase: CaseIterable {
    case rest, expand, bright
}

struct OnboardingView: View {
    @Binding var isShowing: Bool

    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var currentPage = 0
    @State private var habitName = ""
    @State private var selectedIcon = "sun.max"
    @State private var appeared = false
    @ScaledMetric(relativeTo: .largeTitle) private var onboardingHeroSize: CGFloat = 64

    private let totalPages = 4

    // MARK: - Page Data

    private struct OnboardingPage {
        let icon: String
        let titleKey: String
        let subtitleKey: String
        let gradientColors: [Color]
        let featureBullets: [(icon: String, text: String)]
    }

    private let pages: [OnboardingPage] = [
        // Welcome
        OnboardingPage(
            icon: "leaf.fill",
            titleKey: "onboarding_title_1",
            subtitleKey: "onboarding_sub_1",
            gradientColors: [
                Color(red: 0.08, green: 0.10, blue: 0.09),
                Color(red: 0.12, green: 0.18, blue: 0.13),
                Color(red: 0.06, green: 0.08, blue: 0.07),
            ],
            featureBullets: []
        ),
        // Features
        OnboardingPage(
            icon: "sparkles",
            titleKey: "onboarding_title_features",
            subtitleKey: "onboarding_sub_features",
            gradientColors: [
                Color(red: 0.10, green: 0.09, blue: 0.08),
                Color(red: 0.16, green: 0.15, blue: 0.12),
                Color(red: 0.07, green: 0.07, blue: 0.06),
            ],
            featureBullets: [
                ("checkmark.circle.fill", "Track habits with a single tap"),
                ("bell.fill", "Smart reminders at the right time"),
                ("leaf.fill", "Watch your zen garden bloom"),
                ("chart.bar.fill", "Beautiful stats & streaks"),
            ]
        ),
        // Privacy Promise
        OnboardingPage(
            icon: "lock.shield.fill",
            titleKey: "onboarding_title_2",
            subtitleKey: "onboarding_sub_2",
            gradientColors: [
                Color(red: 0.08, green: 0.08, blue: 0.12),
                Color(red: 0.12, green: 0.13, blue: 0.20),
                Color(red: 0.06, green: 0.06, blue: 0.09),
            ],
            featureBullets: []
        ),
        // Get Started
        OnboardingPage(
            icon: "plus.circle.fill",
            titleKey: "onboarding_create_title",
            subtitleKey: "onboarding_create_sub",
            gradientColors: [
                Color(red: 0.06, green: 0.10, blue: 0.08),
                Color(red: 0.10, green: 0.16, blue: 0.12),
                Color(red: 0.05, green: 0.08, blue: 0.06),
            ],
            featureBullets: []
        ),
    ]

    // MARK: - Body

    var body: some View {
        ZStack {
            // Full-screen animated gradient background
            pageGradient
                .ignoresSafeArea()
                .animation(reduceMotion ? .none : .easeInOut(duration: 0.8), value: currentPage)

            VStack(spacing: 0) {
                // Skip button - top right
                HStack {
                    Spacer()
                    if currentPage < totalPages - 1 {
                        Button {
                            FeedbackManager.shared.buttonTap()
                            withAnimation(reduceMotion ? .none : TendrilSpring.gentle) {
                                currentPage = totalPages - 1
                            }
                        } label: {
                            Text("Skip")
                                .font(.system(.subheadline, design: .rounded).weight(.medium))
                                .foregroundStyle(.white.opacity(0.5))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 8)
                        }
                        .accessibilityLabel("Skip to last step")
                        .transition(.opacity)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .frame(height: 44)
                .animation(reduceMotion ? .none : .easeOut(duration: 0.3), value: currentPage)

                // Page content
                TabView(selection: $currentPage) {
                    ForEach(0 ..< totalPages, id: \.self) { index in
                        if index < 3 {
                            infoPage(index: index)
                                .tag(index)
                        } else {
                            createHabitPage
                                .tag(3)
                        }
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(reduceMotion ? .none : TendrilSpring.gentle, value: currentPage)

                // Bottom: capsule dots + CTA button
                bottomSection
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                    .frame(maxWidth: sizeClass == .regular ? 500 : .infinity)
            }
        }
        .onAppear {
            withAnimation(reduceMotion ? .none : .easeOut(duration: 0.6)) {
                appeared = true
            }
        }
        .onChange(of: currentPage) { _, _ in
            FeedbackManager.shared.pageChange()
        }
    }

    // MARK: - Per-Page Gradient Background

    private var pageGradient: some View {
        let colors = pages[min(currentPage, pages.count - 1)].gradientColors
        return LinearGradient(
            colors: colors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: - Info Pages (Welcome, Features, Privacy)

    private func infoPage(index: Int) -> some View {
        let page = pages[index]
        return VStack(spacing: 0) {
            Spacer()

            // Hero icon with PhaseAnimator pulsing glow
            heroIcon(systemName: page.icon)
                .padding(.bottom, 32)

            // Title
            VStack(spacing: 14) {
                Text(String(localized: String.LocalizationValue(page.titleKey)))
                    .font(.system(.title, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                    .shadow(color: .white.opacity(0.08), radius: 12, x: 0, y: 0)

                Text(String(localized: String.LocalizationValue(page.subtitleKey)))
                    .font(.system(.title3, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .lineSpacing(4)
            }

            // Feature bullets (page 1 only)
            if !page.featureBullets.isEmpty {
                featureBulletsView(page.featureBullets)
                    .padding(.top, 32)
            }

            Spacer()
            Spacer()
        }
        .frame(maxWidth: sizeClass == .regular ? 500 : .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Step \(index + 1) of \(totalPages)")
    }

    // MARK: - Hero Icon with PhaseAnimator Pulsing Glow

    private func heroIcon(systemName: String) -> some View {
        ZStack {
            if reduceMotion {
                // Static fallback — no animation
                glowCircles()

                Image(systemName: systemName)
                    .font(.system(size: onboardingHeroSize, weight: .medium))
                    .foregroundStyle(Color.tendrilGreen)
            } else {
                // PhaseAnimator: auto-cycling pulsing glow (3 phases)
                PhaseAnimator(GlowPhase.allCases) { phase in
                    glowCircles()
                        .scaleEffect(glowScale(for: phase))
                        .opacity(glowOpacity(for: phase))
                } animation: { phase in
                    switch phase {
                    case .rest: .easeInOut(duration: 1.2)
                    case .expand: .easeInOut(duration: 1.0)
                    case .bright: .easeInOut(duration: 1.4)
                    }
                }

                Image(systemName: systemName)
                    .font(.system(size: onboardingHeroSize, weight: .medium))
                    .foregroundStyle(Color.tendrilGreen)
                    .symbolEffect(.bounce, value: currentPage)
            }
        }
        .frame(width: 140, height: 140)
        .accessibilityHidden(true)
    }

    private func glowCircles() -> some View {
        ZStack {
            // Outer diffused glow
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.tendrilGreen.opacity(0.06),
                            Color.tendrilGreen.opacity(0),
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 80
                    )
                )
                .frame(width: 160, height: 160)

            // Inner glow ring
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.tendrilGreen.opacity(0.15),
                            Color.tendrilGreen.opacity(0.05),
                            Color.clear,
                        ],
                        center: .center,
                        startRadius: 0,
                        endRadius: 65
                    )
                )
                .frame(width: 130, height: 130)
        }
    }

    private func glowScale(for phase: GlowPhase) -> CGFloat {
        switch phase {
        case .rest: 0.95
        case .expand: 1.05
        case .bright: 1.0
        }
    }

    private func glowOpacity(for phase: GlowPhase) -> Double {
        switch phase {
        case .rest: 0.7
        case .expand: 1.0
        case .bright: 0.85
        }
    }

    // MARK: - Feature Bullets

    private func featureBulletsView(_ bullets: [(icon: String, text: String)]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(Array(bullets.enumerated()), id: \.offset) { index, bullet in
                HStack(spacing: 14) {
                    Image(systemName: bullet.icon)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(Color.tendrilGreen)
                        .frame(width: 28, height: 28)
                        .background(Color.tendrilGreen.opacity(0.15))
                        .clipShape(Circle())
                        .accessibilityHidden(true)

                    Text(bullet.text)
                        .font(.system(.callout, design: .rounded).weight(.medium))
                        .foregroundStyle(.white.opacity(0.85))
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 12)
                .animation(
                    reduceMotion
                        ? .none
                        : .spring(duration: 0.5, bounce: 0.2).delay(Double(index) * 0.1),
                    value: appeared
                )
            }
        }
        .padding(.horizontal, 40)
    }

    // MARK: - Create Habit Page

    private var createHabitPage: some View {
        VStack(spacing: 0) {
            Spacer()

            heroIcon(systemName: "plus.circle.fill")
                .padding(.bottom, 32)

            VStack(spacing: 14) {
                Text(String(localized: "onboarding_create_title"))
                    .font(.system(.title, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)

                Text(String(localized: "onboarding_create_sub"))
                    .font(.system(.title3, design: .rounded))
                    .foregroundStyle(.white.opacity(0.65))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .lineSpacing(4)
            }

            VStack(spacing: 16) {
                // Text field with frosted glass style
                TextField(
                    String(localized: "habit_placeholder"),
                    text: $habitName
                )
                .font(.system(.body, design: .rounded))
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(.white.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(.white.opacity(0.1), lineWidth: 1)
                        )
                )
                .tint(Color.tendrilGreen)
                .accessibilityLabel("Your first habit name")
                .accessibilityHint("Type the name of your first habit")

                quickSuggestions
            }
            .padding(.horizontal, 32)
            .padding(.top, 28)

            Spacer()
            Spacer()
        }
        .frame(maxWidth: sizeClass == .regular ? 500 : .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Step \(totalPages) of \(totalPages): Create your first habit")
    }

    // MARK: - Quick Suggestions

    private var quickSuggestions: some View {
        let suggestions = [
            ("sun.max", "Meditate"),
            ("figure.walk", "Walk"),
            ("book", "Read"),
            ("drop", "Drink Water"),
            ("bed.double", "Sleep Early"),
        ]

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(suggestions, id: \.1) { icon, name in
                    Button {
                        FeedbackManager.shared.selection()
                        withAnimation(TendrilSpring.interactive) {
                            habitName = name
                            selectedIcon = icon
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: icon)
                                .font(.footnote.weight(.medium))
                                .accessibilityHidden(true)
                            Text(name)
                                .font(.system(.footnote, design: .rounded).weight(.medium))
                        }
                        .foregroundStyle(habitName == name ? .white : .white.opacity(0.7))
                        .padding(.horizontal, 14)
                        .padding(.vertical, 9)
                        .background(
                            Capsule()
                                .fill(
                                    habitName == name
                                        ? Color.tendrilGreen.opacity(0.35)
                                        : .white.opacity(0.08)
                                )
                                .overlay(
                                    Capsule()
                                        .strokeBorder(
                                            habitName == name
                                                ? Color.tendrilGreen.opacity(0.5)
                                                : .white.opacity(0.08),
                                            lineWidth: 1
                                        )
                                )
                        )
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(name) suggestion")
                    .accessibilityAddTraits(habitName == name ? .isSelected : [])
                    .accessibilityHint("Selects \(name) as your first habit")
                }
            }
        }
    }

    // MARK: - Bottom Section

    private var bottomSection: some View {
        VStack(spacing: 24) {
            // Capsule-style page dots
            capsulePageDots

            // CTA Button
            ctaButton
        }
    }

    private var capsulePageDots: some View {
        HStack(spacing: 8) {
            ForEach(0 ..< totalPages, id: \.self) { index in
                Capsule()
                    .fill(
                        index == currentPage
                            ? Color.tendrilGreen
                            : .white.opacity(0.25)
                    )
                    .frame(
                        width: index == currentPage ? 24 : 8,
                        height: 8
                    )
                    .shadow(
                        color: index == currentPage
                            ? Color.tendrilGreen.opacity(0.4)
                            : .clear,
                        radius: 6,
                        x: 0,
                        y: 0
                    )
                    .animation(
                        reduceMotion ? .none : TendrilSpring.interactive,
                        value: currentPage
                    )
            }
        }
        .accessibilityLabel("Page \(currentPage + 1) of \(totalPages)")
    }

    private var ctaButton: some View {
        Button {
            FeedbackManager.shared.buttonTap()
            if currentPage < totalPages - 1 {
                withAnimation(reduceMotion ? .none : TendrilSpring.gentle) {
                    currentPage += 1
                }
            } else {
                completeOnboarding()
            }
        } label: {
            HStack(spacing: 8) {
                Text(ctaLabel)
                    .font(.system(.body, design: .rounded).weight(.semibold))

                if currentPage < totalPages - 1 {
                    Image(systemName: "arrow.right")
                        .font(.callout.weight(.semibold))
                        .accessibilityHidden(true)
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 54)
            .background(
                LinearGradient(
                    colors: [
                        Color.tendrilGreen,
                        Color(red: 0.32, green: 0.52, blue: 0.32),
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: Color.tendrilGreen.opacity(0.35), radius: 12, x: 0, y: 6)
            .shadow(color: Color.tendrilGreen.opacity(0.15), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(PrimaryCTAButtonStyle())
        .accessibilityLabel(
            currentPage == totalPages - 1
                ? (habitName.isEmpty ? "Skip" : "Get started")
                : "Continue to next step"
        )
    }

    private var ctaLabel: String {
        if currentPage == totalPages - 1 {
            return habitName.isEmpty
                ? String(localized: "onboarding_skip")
                : String(localized: "onboarding_start")
        }
        return String(localized: "continue")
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
            FeedbackManager.shared.saveSuccess()
            SoundManager.shared.playSaveSuccess()
        }
        FeedbackManager.shared.celebrate()
        withAnimation(reduceMotion ? .none : TendrilSpring.gentle) {
            isShowing = false
        }
    }
}

// MARK: - Preview

#Preview {
    OnboardingView(isShowing: .constant(true))
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
