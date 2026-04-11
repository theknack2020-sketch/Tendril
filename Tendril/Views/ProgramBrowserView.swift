import SwiftData
import SwiftUI

/// Browse and install curated habit programs
struct ProgramBrowserView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @ScaledMetric(relativeTo: .title) private var headerIconSize: CGFloat = 32
    @ScaledMetric(relativeTo: .title) private var installedIconSize: CGFloat = 48

    @State private var showingPaywall = false
    @State private var installedProgram: HabitProgram?

    private let subscriptions = SubscriptionManager.shared

    /// Single column on iPhone (dense card content); two columns on iPad.
    private var gridColumns: [GridItem] {
        let count = horizontalSizeClass == .regular ? 2 : 1
        return Array(repeating: GridItem(.flexible(), spacing: TendrilSpacing.lg, alignment: .top), count: count)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: TendrilSpacing.lg) {
                    header
                        .animatedAppear()

                    LazyVGrid(columns: gridColumns, spacing: TendrilSpacing.lg) {
                        ForEach(Array(ProgramLibrary.all.enumerated()), id: \.element.id) { index, program in
                            ProgramCard(
                                program: program,
                                isPremium: subscriptions.isPremium,
                                onInstall: { installProgram(program) },
                                onUpgrade: {
                                    FeedbackManager.shared.buttonTap()
                                    showingPaywall = true
                                }
                            )
                            .animatedAppear(delay: reduceMotion ? 0 : Double(index) * 0.06)
                        }
                    }
                }
                .padding(.horizontal, TendrilSpacing.lg)
                .padding(.bottom, TendrilSpacing.xxl)
            }
            .background(backgroundGradient.ignoresSafeArea())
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

    // MARK: - Header

    private var header: some View {
        VStack(spacing: TendrilSpacing.sm) {
            Image(systemName: "sparkles")
                .font(.system(size: headerIconSize))
                .foregroundStyle(Color.tendrilGreen)
                .symbolEffect(.pulse, options: reduceMotion ? .nonRepeating : .repeating)
                .accessibilityHidden(true)

            Text(String(localized: "Habit Programs"))
                .font(.title2.weight(.bold))

            Text(String(localized: "Curated routines designed by wellness experts"))
                .font(.callout)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, TendrilSpacing.lg)
    }

    private var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [Color.tendrilGreen.opacity(colorScheme == .dark ? 0.08 : 0.06), Color(.systemBackground)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    // MARK: - Install Program

    private func installProgram(_ program: HabitProgram) {
        if program.isPro, !subscriptions.isPremium {
            FeedbackManager.shared.buttonTap()
            showingPaywall = true
            return
        }
        FeedbackManager.shared.saveSuccess()
        SoundManager.shared.playCelebration()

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

        withAnimation(reduceMotion ? nil : TendrilSpring.bouncy) { installedProgram = program }

        Task { @MainActor in
            try? await Task.sleep(for: .seconds(2))
            withAnimation(reduceMotion ? nil : TendrilSpring.gentle) { installedProgram = nil }
        }
    }

    // MARK: - Installed Overlay

    private func installedOverlay(_ program: HabitProgram) -> some View {
        VStack(spacing: TendrilSpacing.md) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: installedIconSize))
                .foregroundStyle(.green)
                .symbolEffect(.bounce, value: installedProgram != nil)
                .accessibilityHidden(true)

            Text(String(localized: "\(program.name) added!"))
                .font(.body.weight(.bold))

            Text(String(localized: "\(program.habits.count) habits added to your routine"))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(TendrilSpacing.xxl)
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
    @ScaledMetric(relativeTo: .title) private var coverIconSize: CGFloat = 40

    private var accentColor: Color {
        HabitColor.from(program.accentColor).color
    }

    private var isLocked: Bool {
        program.isPro && !isPremium
    }

    private var cardShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            coverZone
            cardBody
        }
        .background(cardShape.fill(Color.tendrilCard(colorScheme)))
        .clipShape(cardShape)
        .overlay(cardShape.strokeBorder(
            isLocked ? Color.white.opacity(0.04) : accentColor.opacity(0.14),
            lineWidth: 0.5
        ))
        .shadow(color: accentColor.opacity(colorScheme == .dark ? 0.18 : 0.12), radius: 12, x: 0, y: 6)
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.25 : 0.04), radius: 3, x: 0, y: 1)
        .accessibilityElement(children: .contain)
    }

    // MARK: - Cover Zone

    private var coverZone: some View {
        ZStack(alignment: .topTrailing) {
            LinearGradient(
                colors: [accentColor, accentColor.opacity(0.6)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .frame(height: 110)
            .overlay(alignment: .center) {
                Image(systemName: program.icon)
                    .font(.system(size: coverIconSize, weight: .semibold))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
                    .symbolRenderingMode(.hierarchical)
                    .accessibilityHidden(true)
            }
            .overlay(alignment: .top) {
                LinearGradient(colors: [.white.opacity(0.18), .clear], startPoint: .top, endPoint: .center)
                    .allowsHitTesting(false)
            }

            HStack(spacing: 6) {
                if isLocked { proBadge }
                durationBadge
            }
            .padding(TendrilSpacing.md)
        }
    }

    private var durationBadge: some View {
        Text(program.duration)
            .font(.caption2.weight(.bold))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(Capsule().fill(.black.opacity(0.25)))
            .overlay(Capsule().strokeBorder(.white.opacity(0.25), lineWidth: 0.5))
            .accessibilityLabel("Duration: \(program.duration)")
    }

    private var proBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "crown.fill")
                .font(.caption2.weight(.bold))
                .accessibilityHidden(true)
            Text("PRO")
                .font(.caption2.weight(.heavy))
                .tracking(0.5)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(Capsule().fill(.black.opacity(0.3)))
        .overlay(Capsule().strokeBorder(.white.opacity(0.3), lineWidth: 0.5))
        .accessibilityLabel("Premium program")
    }

    // MARK: - Card Body

    private var cardBody: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.md) {
            VStack(alignment: .leading, spacing: 4) {
                Text(program.name)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Text(program.subtitle)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Habit pills
            FlowLayoutSimple(spacing: 6) {
                ForEach(program.habits) { template in
                    HStack(spacing: 4) {
                        Image(systemName: template.icon)
                            .font(.caption2)
                            .accessibilityHidden(true)
                        Text(template.name)
                            .font(.caption.weight(.medium))
                    }
                    .foregroundStyle(isLocked ? .secondary : .primary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color(.tertiarySystemFill)))
                }
            }
            .opacity(isLocked ? 0.6 : 1.0)

            installButton
        }
        .padding(TendrilSpacing.lg)
    }

    // MARK: - Install Button

    private var installButton: some View {
        Button {
            FeedbackManager.shared.buttonTap()
            if isLocked {
                onUpgrade()
            } else {
                onInstall()
            }
        } label: {
            installButtonLabel
        }
        .buttonStyle(PrimaryCTAButtonStyle())
        .frame(minHeight: 44)
        .accessibilityLabel(isLocked
            ? "Unlock \(program.name) with Premium"
            : "Add habits from \(program.name)")
    }

    @ViewBuilder
    private var installButtonLabel: some View {
        let countText = "\(program.habits.count)"
        HStack(spacing: 6) {
            Image(systemName: isLocked ? "lock.fill" : "plus.circle.fill")
                .font(isLocked ? .footnote : .callout)
                .accessibilityHidden(true)
            Text(isLocked ? "Unlock with Pro" : "Add \(countText) Habits")
                .font(.callout.weight(.semibold))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 11)
        .foregroundStyle(isLocked ? Color.secondary : Color.white)
        .background(installButtonBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: isLocked ? .clear : accentColor.opacity(0.3), radius: 8, x: 0, y: 4)
    }

    @ViewBuilder
    private var installButtonBackground: some View {
        if isLocked {
            Color(.quaternarySystemFill)
        } else {
            LinearGradient(
                colors: [accentColor, accentColor.opacity(0.75)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        }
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
        var posX: CGFloat = 0
        var posY: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if posX + size.width > maxWidth, posX > 0 {
                posX = 0
                posY += lineHeight + spacing
                lineHeight = 0
            }
            positions.append(CGPoint(x: posX, y: posY))
            posX += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }

        return (CGSize(width: maxWidth, height: posY + lineHeight), positions)
    }
}

#Preview {
    ProgramBrowserView()
        .modelContainer(for: [Habit.self, HabitCompletion.self, StreakFreeze.self], inMemory: true)
}
