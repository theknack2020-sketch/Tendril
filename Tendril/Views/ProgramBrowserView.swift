import SwiftData
import SwiftUI

/// Browse and install curated habit programs
struct ProgramBrowserView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var showingPaywall = false
    @State private var installedProgram: HabitProgram?

    private let subscriptions = SubscriptionManager.shared

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: TendrilSpacing.lg) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 32))
                            .foregroundStyle(Color.tendrilGreen)
                            .accessibilityHidden(true)

                        Text(String(localized: "Habit Programs"))
                            .font(.system(size: 24, weight: .bold, design: .rounded))

                        Text(String(localized: "Curated routines designed by wellness experts"))
                            .font(.system(size: 14, design: .rounded))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, TendrilSpacing.lg)
                    .animatedAppear()

                    // Program cards
                    ForEach(Array(ProgramLibrary.all.enumerated()), id: \.element.id) { index, program in
                        ProgramCard(
                            program: program,
                            isPremium: subscriptions.isPremium,
                            onInstall: { installProgram(program) },
                            onUpgrade: { showingPaywall = true }
                        )
                        .animatedAppear(delay: Double(index) * 0.06)
                    }
                }
                .padding(.horizontal, TendrilSpacing.lg)
                .padding(.bottom, TendrilSpacing.xxl)
            }
            .navigationTitle(String(localized: "Programs"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(String(localized: "Done")) {
                        FeedbackManager.shared.buttonTap()
                        dismiss()
                    }
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .overlay {
                if let program = installedProgram {
                    installedOverlay(program)
                }
            }
        }
    }

    // MARK: - Install Program

    private func installProgram(_ program: HabitProgram) {
        if program.isPro, !subscriptions.isPremium {
            showingPaywall = true
            return
        }

        FeedbackManager.shared.saveSuccess()
        SoundManager.shared.playCelebration()

        // Get max position
        let descriptor = FetchDescriptor<Habit>(sortBy: [SortDescriptor(\Habit.position, order: .reverse)])
        let maxPosition = (try? modelContext.fetch(descriptor).first?.position) ?? -1
        var position = maxPosition + 1

        for template in program.habits {
            let habit = Habit(
                name: template.name,
                icon: template.icon,
                color: template.color,
                position: position,
                hasDuration: template.hasDuration,
                targetDuration: template.targetDuration,
                healthKitType: template.healthKitType,
                healthKitGoal: template.healthKitGoal
            )
            habit.timeBlock = template.timeBlock.rawValue
            modelContext.insert(habit)
            position += 1
        }

        // Show success overlay
        withAnimation(TendrilSpring.bouncy) {
            installedProgram = program
        }

        // Auto-dismiss after 2s
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            withAnimation(TendrilSpring.gentle) {
                installedProgram = nil
            }
        }
    }

    // MARK: - Installed Overlay

    private func installedOverlay(_ program: HabitProgram) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)
                .symbolEffect(.bounce, value: installedProgram != nil)

            Text(String(localized: "\(program.name) added!"))
                .font(.system(size: 17, weight: .bold, design: .rounded))

            Text(String(localized: "\(program.habits.count) habits added to your routine"))
                .font(.system(size: 13, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .padding(32)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.2), radius: 30, x: 0, y: 15)
        .transition(.scale(scale: 0.8).combined(with: .opacity))
        .accessibilityLabel("\(program.name) installed with \(program.habits.count) habits")
    }
}

// MARK: - Program Card

struct ProgramCard: View {
    let program: HabitProgram
    let isPremium: Bool
    let onInstall: () -> Void
    let onUpgrade: () -> Void

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var accentColor: Color {
        HabitColor.from(program.accentColor).color
    }

    private var isLocked: Bool {
        program.isPro && !isPremium
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.md) {
            // Header
            HStack(spacing: 12) {
                // Icon circle
                ZStack {
                    Circle()
                        .fill(accentColor.opacity(0.12))
                        .frame(width: 44, height: 44)

                    Image(systemName: program.icon)
                        .font(.system(size: 20))
                        .foregroundStyle(accentColor)
                }

                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(program.name)
                            .font(.system(size: 16, weight: .bold, design: .rounded))

                        if isLocked {
                            Image(systemName: "crown.fill")
                                .font(.system(size: 10))
                                .foregroundStyle(.orange)
                        }
                    }

                    Text(program.subtitle)
                        .font(.system(size: 12, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                Spacer()

                // Duration badge
                Text(program.duration)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(accentColor)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(accentColor.opacity(0.1), in: Capsule())
            }

            // Habit pills
            FlowLayoutSimple(spacing: 6) {
                ForEach(program.habits) { template in
                    HStack(spacing: 4) {
                        Image(systemName: template.icon)
                            .font(.system(size: 10))
                        Text(template.name)
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                    }
                    .foregroundStyle(isLocked ? .secondary : .primary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        Capsule().fill(Color(.tertiarySystemFill))
                    )
                }
            }
            .opacity(isLocked ? 0.6 : 1.0)

            // Install button
            Button {
                FeedbackManager.shared.buttonTap()
                if isLocked {
                    onUpgrade()
                } else {
                    onInstall()
                }
            } label: {
                HStack(spacing: 6) {
                    if isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 12))
                        Text(String(localized: "Unlock with Pro"))
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                    } else {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 14))
                        Text(String(localized: "Add \(program.habits.count) Habits"))
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .foregroundStyle(isLocked ? .secondary : .white)
                .background(
                    isLocked
                        ? AnyShapeStyle(Color(.quaternarySystemFill))
                        : AnyShapeStyle(
                            LinearGradient(
                                colors: [accentColor, accentColor.opacity(0.8)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .shadow(color: isLocked ? .clear : accentColor.opacity(0.25), radius: 6, x: 0, y: 3)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isLocked
                ? "Unlock \(program.name) with Premium"
                : "Add \(program.habits.count) habits from \(program.name)")
        }
        .padding(TendrilSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(colorScheme == .dark ? Color.white.opacity(0.04) : Color.white.opacity(0.8))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            isLocked ? Color.clear : accentColor.opacity(0.15),
                            lineWidth: 0.5
                        )
                )
        )
        .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Simple Flow Layout (non-generic for Sendable)

struct FlowLayoutSimple: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) -> CGSize {
        layoutResult(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache _: inout ()) {
        let result = layoutResult(proposal: proposal, subviews: subviews)
        for (index, pos) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + pos.x, y: bounds.minY + pos.y),
                proposal: .unspecified
            )
        }
    }

    private func layoutResult(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += lineHeight + spacing
                lineHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }

        return (CGSize(width: maxWidth, height: y + lineHeight), positions)
    }
}

#Preview {
    ProgramBrowserView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
