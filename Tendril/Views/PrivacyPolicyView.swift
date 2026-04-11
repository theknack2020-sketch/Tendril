import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct PolicySection: Identifiable {
        let id = UUID()
        let title: String
        let body: String
    }

    private let sections: [PolicySection] = [
        PolicySection(
            title: "Overview",
            body: "Tendril is designed with your privacy as the top priority. We believe your personal data — including your habits, streaks, and progress — belongs to you and only you."
        ),
        PolicySection(
            title: "Data Collection",
            body: "Tendril collects zero personal data. We do not use analytics SDKs, advertising frameworks, or any third-party tracking tools. Your habit data is stored exclusively on your device and, if you choose, synced via your personal iCloud account."
        ),
        PolicySection(
            title: "iCloud Sync",
            body: "If you have iCloud enabled on your device, Tendril may sync your habit data across your Apple devices using Apple's CloudKit framework. This data is encrypted and stored in your personal iCloud account. We have no access to this data."
        ),
        PolicySection(
            title: "No Accounts Required",
            body: "Tendril does not require you to create an account, provide an email address, or share any personal information to use the app."
        ),
        PolicySection(
            title: "Subscriptions",
            body: "Premium subscriptions are processed entirely through Apple's App Store. We do not collect or store any payment information."
        ),
        PolicySection(
            title: "Third-Party Services",
            body: "Tendril uses no third-party SDKs, analytics platforms, crash reporters, or advertising networks. The only external service used is Apple's native frameworks (StoreKit, CloudKit, WidgetKit)."
        ),
        PolicySection(
            title: "Data Deletion",
            body: "You can delete all your data at any time by deleting the app from your device. If you use iCloud sync, you can also remove Tendril data from your iCloud storage via Settings > Apple ID > iCloud > Manage Storage."
        ),
        PolicySection(
            title: "Children's Privacy",
            body: "Tendril does not knowingly collect data from children under 13. The app does not require any personal information from any user."
        ),
        PolicySection(
            title: "Changes to This Policy",
            body: "We may update this privacy policy from time to time. Any changes will be reflected in app updates."
        ),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: TendrilSpacing.lg) {
                    lastUpdatedCard
                        .animatedAppear()

                    ForEach(Array(sections.enumerated()), id: \.element.id) { index, section in
                        sectionCard(section)
                            .animatedAppear(delay: reduceMotion ? 0 : Double(index + 1) * 0.04)
                    }

                    footerCard
                        .animatedAppear(delay: reduceMotion ? 0 : Double(sections.count + 1) * 0.04)
                }
                .padding(.horizontal, TendrilSpacing.lg)
                .padding(.top, TendrilSpacing.sm)
                .padding(.bottom, TendrilSpacing.xxl)
            }
            .background(backgroundGradient.ignoresSafeArea())
            .navigationTitle(String(localized: "privacy_policy"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "done")) {
                        FeedbackManager.shared.buttonTap()
                        dismiss()
                    }
                    .accessibilityLabel("Done")
                    .accessibilityHint("Closes the privacy policy")
                }
            }
        }
    }

    // MARK: - Subviews

    private var backgroundGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.tendrilGreen.opacity(colorScheme == .dark ? 0.08 : 0.06),
                Color(.systemBackground),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    private var lastUpdatedCard: some View {
        HStack(spacing: TendrilSpacing.md) {
            ZStack {
                Circle()
                    .fill(Color.tendrilGreen.opacity(0.14))
                    .frame(width: 44, height: 44)
                Image(systemName: "lock.shield.fill")
                    .font(.title3)
                    .foregroundStyle(Color.tendrilGreen)
                    .accessibilityHidden(true)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Last updated")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.8)
                Text("March 2026")
                    .font(.headline)
                    .foregroundStyle(.primary)
            }

            Spacer(minLength: 0)
        }
        .padding(TendrilSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color.tendrilCard(colorScheme))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.tendrilGreen.opacity(0.18), lineWidth: 0.5)
        )
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.25 : 0.06), radius: 10, x: 0, y: 4)
        .accessibilityElement(children: .combine)
    }

    private func sectionCard(_ section: PolicySection) -> some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.sm) {
            VStack(alignment: .leading, spacing: 6) {
                Text(section.title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .accessibilityAddTraits(.isHeader)

                Rectangle()
                    .fill(Color.tendrilGreen.opacity(0.5))
                    .frame(width: 28, height: 1.5)
                    .accessibilityHidden(true)
            }

            Text(section.body)
                .font(.callout)
                .foregroundStyle(.secondary)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(TendrilSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.tendrilCard(colorScheme))
        )
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.22 : 0.05), radius: 8, x: 0, y: 3)
        .accessibilityElement(children: .combine)
    }

    private var footerCard: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.sm) {
            Text("Questions?")
                .font(.headline)
                .foregroundStyle(.primary)

            Link(destination: URL(string: "mailto:theknack2020@gmail.com") ?? URL(fileURLWithPath: "/")) {
                HStack(spacing: 6) {
                    Image(systemName: "envelope.fill")
                        .font(.footnote)
                        .accessibilityHidden(true)
                    Text("theknack2020@gmail.com")
                        .font(.callout.weight(.medium))
                }
                .foregroundStyle(Color.tendrilGreen)
            }
            .accessibilityLabel("Contact support by email")

            Divider()
                .padding(.vertical, 4)

            Text("© 2026 TheKnack")
                .font(.footnote)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(TendrilSpacing.lg)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(Color.tendrilCard(colorScheme))
        )
        .shadow(color: .black.opacity(colorScheme == .dark ? 0.22 : 0.05), radius: 8, x: 0, y: 3)
    }
}

#Preview {
    PrivacyPolicyView()
}
