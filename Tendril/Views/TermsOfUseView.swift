import SwiftUI

struct TermsOfUseView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private struct TermsSection: Identifiable {
        let id = UUID()
        let title: String
        let body: String
    }

    private let sections: [TermsSection] = [
        TermsSection(
            title: "Acceptance of Terms",
            body: "By downloading, installing, or using Tendril, you agree to these Terms of Use. If you do not agree, do not use the app."
        ),
        TermsSection(
            title: "Description of Service",
            body: "Tendril is a habit tracking application. The app provides tools to create, track, and analyze daily habits. Some features require a Premium subscription."
        ),
        TermsSection(
            title: "Subscriptions & Purchases",
            body: """
            Tendril offers auto-renewable subscriptions and a one-time lifetime purchase through Apple's App Store.

            • Monthly subscription: Billed monthly after any free trial period ends.
            • Annual subscription: Billed annually after any free trial period ends.
            • Lifetime purchase: A one-time purchase that unlocks Premium features permanently.

            Payment is charged to your Apple ID account at confirmation of purchase. Subscriptions automatically renew unless you turn off auto-renewal at least 24 hours before the end of the current billing period.

            You can manage and cancel subscriptions in your Apple ID account settings (Settings → Apple ID → Subscriptions).

            Free trial periods, if offered, automatically convert to a paid subscription unless cancelled before the trial ends. Any unused portion of a free trial is forfeited when you purchase a subscription.
            """
        ),
        TermsSection(
            title: "Refunds",
            body: "All purchases are processed by Apple. For refunds, contact Apple Support or use the Report a Problem page at reportaproblem.apple.com."
        ),
        TermsSection(
            title: "User Data",
            body: "Your data is stored on your device and optionally synced via your personal iCloud account. We do not collect, access, or store your personal data. See our Privacy Policy for details."
        ),
        TermsSection(
            title: "Intellectual Property",
            body: "Tendril, its design, and its content are protected by copyright and intellectual property laws. You may not copy, modify, distribute, or reverse-engineer any part of the application."
        ),
        TermsSection(
            title: "Disclaimer",
            body: "Tendril is provided \"as is\" without warranties of any kind. We do not guarantee that the app will be error-free or uninterrupted. Tendril is not a substitute for professional medical, psychological, or therapeutic advice."
        ),
        TermsSection(
            title: "Limitation of Liability",
            body: "To the maximum extent permitted by law, Tendril and its developers shall not be liable for any indirect, incidental, special, or consequential damages arising from the use or inability to use the app."
        ),
        TermsSection(
            title: "Changes to Terms",
            body: "We reserve the right to update these Terms of Use at any time. Continued use of the app after changes constitutes acceptance of the updated terms."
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
            .navigationTitle(String(localized: "terms_of_use"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(String(localized: "done")) {
                        FeedbackManager.shared.buttonTap()
                        dismiss()
                    }
                    .accessibilityLabel("Done")
                    .accessibilityHint("Closes the terms of use")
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
                Image(systemName: "doc.text.fill")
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

    private func sectionCard(_ section: TermsSection) -> some View {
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
    TermsOfUseView()
}
