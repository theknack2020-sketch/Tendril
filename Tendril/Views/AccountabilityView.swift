import SwiftData
import SwiftUI

/// Share your weekly progress with accountability partners
struct AccountabilityView: View {
    let habits: [Habit]

    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var partners: [AccountabilityPartner] = []
    @State private var showingAddPartner = false
    @State private var newPartnerName = ""
    @State private var selectedEmoji = "🤝"

    private let partnerEmojis = ["🤝", "👫", "💪", "🌱", "⭐", "🎯", "🔥", "💚"]

    private var report: AccountabilityReport {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let weekStart = calendar.date(byAdding: .day, value: -6, to: today) ?? today
        let weekDays = (0 ..< 7).compactMap { calendar.date(byAdding: .day, value: $0, to: weekStart) }

        var totalCompleted = 0
        var totalPossible = habits.count * 7
        var daysWithAllDone = 0

        for day in weekDays {
            let dayCompleted = habits.count(where: { $0.isCompletedOn(day) })
            totalCompleted += dayCompleted
            if dayCompleted == habits.count, !habits.isEmpty { daysWithAllDone += 1 }
        }

        let bestHabit = habits.max(by: { $0.currentStreak < $1.currentStreak })

        return AccountabilityReport(
            weekOf: weekStart,
            totalHabits: habits.count,
            completionRate: totalPossible > 0 ? Double(totalCompleted) / Double(totalPossible) : 0,
            bestStreak: bestHabit?.currentStreak ?? 0,
            bestHabitName: bestHabit?.name ?? "—",
            completedDays: daysWithAllDone,
            totalDays: 7
        )
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Weekly report card
                    reportCard
                        .animatedAppear()

                    // Share buttons
                    shareSection
                        .animatedAppear(delay: 0.1)

                    // Partners list
                    partnersSection
                        .animatedAppear(delay: 0.15)
                }
                .padding()
            }
            .navigationTitle("Accountability")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingAddPartner) {
                addPartnerSheet
            }
            .onAppear {
                loadPartners()
            }
        }
    }

    // MARK: - Report Card

    private var reportCard: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Image(systemName: "chart.bar.fill")
                    .font(.title3)
                    .foregroundStyle(Color.tendrilGreen)
                Text("This Week")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                Spacer()
                let pct = Int(report.completionRate * 100)
                Text("\(pct)%")
                    .font(.system(size: 28, weight: .bold, design: .rounded).monospacedDigit())
                    .foregroundStyle(Color.tendrilGreen)
            }

            // Progress bar
            ProgressView(value: report.completionRate)
                .tint(Color.tendrilGreen)

            // Stats grid
            HStack(spacing: 0) {
                statCell(value: "\(report.completedDays)/7", label: "Perfect Days", icon: "star.fill")
                Divider().frame(height: 36)
                statCell(value: "\(report.bestStreak)d", label: "Best Streak", icon: "flame.fill")
                Divider().frame(height: 36)
                statCell(value: "\(report.totalHabits)", label: "Habits", icon: "leaf.fill")
            }
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(colorScheme == .dark ? Color.white.opacity(0.05) : Color.white)
                .shadow(color: .black.opacity(0.06), radius: 8, x: 0, y: 4)
        )
    }

    private func statCell(value: String, label: String, icon _: String) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded).monospacedDigit())
                .contentTransition(.numericText())
            Text(label)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label): \(value)")
    }

    // MARK: - Share Section

    private var shareSection: some View {
        VStack(spacing: 12) {
            // Share text
            ShareLink(item: report.shareText) {
                HStack(spacing: 8) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 14, weight: .semibold))
                    Text("Share Weekly Report")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .foregroundStyle(.white)
                .background(
                    LinearGradient(
                        colors: [Color.tendrilGreen, Color(red: 0.3, green: 0.55, blue: 0.35)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                )
                .shadow(color: Color.tendrilGreen.opacity(0.25), radius: 8, x: 0, y: 4)
            }
            .accessibilityLabel("Share your weekly habit report")

            // Quick share to specific partner
            if !partners.isEmpty {
                Text("Quick share to:")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)

                HStack(spacing: 10) {
                    ForEach(partners.prefix(4)) { partner in
                        ShareLink(item: "Hey \(partner.name)! 🌱\n\n\(report.shareText)") {
                            VStack(spacing: 4) {
                                Text(partner.emoji)
                                    .font(.title2)
                                Text(partner.name)
                                    .font(.system(size: 10, weight: .medium, design: .rounded))
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                            }
                            .frame(width: 60)
                            .padding(.vertical, 8)
                            .background(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color(.tertiarySystemFill))
                            )
                        }
                        .accessibilityLabel("Share with \(partner.name)")
                    }
                }
            }
        }
    }

    // MARK: - Partners Section

    private var partnersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Partners")
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                Spacer()
                Button {
                    FeedbackManager.shared.buttonTap()
                    showingAddPartner = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundStyle(Color.tendrilGreen)
                }
                .accessibilityLabel("Add accountability partner")
            }

            if partners.isEmpty {
                HStack(spacing: 12) {
                    Image(systemName: "person.2")
                        .font(.title2)
                        .foregroundStyle(.secondary.opacity(0.5))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("No partners yet")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                        Text("Add a friend to share your progress")
                            .font(.system(size: 12, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 8)
            } else {
                ForEach(partners) { partner in
                    HStack(spacing: 12) {
                        Text(partner.emoji)
                            .font(.title2)
                            .frame(width: 36, height: 36)
                            .background(Color(.tertiarySystemFill), in: Circle())

                        VStack(alignment: .leading, spacing: 2) {
                            Text(partner.name)
                                .font(.system(size: 14, weight: .semibold, design: .rounded))

                            let formatter = RelativeDateTimeFormatter()
                            Text("Added \(formatter.localizedString(for: partner.addedAt, relativeTo: .now))")
                                .font(.system(size: 11, design: .rounded))
                                .foregroundStyle(.secondary)
                        }

                        Spacer()

                        // Remove
                        Button {
                            FeedbackManager.shared.light()
                            withAnimation(TendrilSpring.interactive) {
                                partners.removeAll { $0.id == partner.id }
                                savePartners()
                            }
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(.secondary.opacity(0.4))
                        }
                        .accessibilityLabel("Remove \(partner.name)")
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(colorScheme == .dark ? Color.white.opacity(0.04) : Color.white.opacity(0.8))
                .shadow(color: .black.opacity(0.04), radius: 6, x: 0, y: 3)
        )
    }

    // MARK: - Add Partner Sheet

    private var addPartnerSheet: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Emoji picker
                Text(selectedEmoji)
                    .font(.system(size: 50))

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(partnerEmojis, id: \.self) { emoji in
                            Button {
                                FeedbackManager.shared.selection()
                                selectedEmoji = emoji
                            } label: {
                                Text(emoji)
                                    .font(.title2)
                                    .padding(8)
                                    .background(
                                        Circle().fill(
                                            selectedEmoji == emoji
                                                ? Color.tendrilGreen.opacity(0.2)
                                                : Color(.tertiarySystemFill)
                                        )
                                    )
                            }
                            .accessibilityLabel("Emoji \(emoji)")
                            .accessibilityAddTraits(selectedEmoji == emoji ? .isSelected : [])
                        }
                    }
                    .padding(.horizontal)
                }

                // Name field
                TextField("Partner's name", text: $newPartnerName)
                    .font(.system(size: 17, design: .rounded))
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                    .accessibilityLabel("Partner name")

                Spacer()
            }
            .padding(.top, 32)
            .navigationTitle("Add Partner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { showingAddPartner = false }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let trimmed = newPartnerName.trimmingCharacters(in: .whitespaces)
                        guard !trimmed.isEmpty else { return }
                        FeedbackManager.shared.saveSuccess()
                        let partner = AccountabilityPartner(name: trimmed, emoji: selectedEmoji)
                        partners.append(partner)
                        savePartners()
                        newPartnerName = ""
                        selectedEmoji = "🤝"
                        showingAddPartner = false
                    }
                    .disabled(newPartnerName.trimmingCharacters(in: .whitespaces).isEmpty)
                    .fontWeight(.bold)
                }
            }
        }
    }

    // MARK: - Persistence (UserDefaults — lightweight, no SwiftData needed)

    private func loadPartners() {
        guard let data = UserDefaults.standard.data(forKey: "accountability_partners"),
              let decoded = try? JSONDecoder().decode([AccountabilityPartner].self, from: data)
        else { return }
        partners = decoded
    }

    private func savePartners() {
        guard let data = try? JSONEncoder().encode(partners) else { return }
        UserDefaults.standard.set(data, forKey: "accountability_partners")
    }
}

#Preview {
    AccountabilityView(habits: [])
}
