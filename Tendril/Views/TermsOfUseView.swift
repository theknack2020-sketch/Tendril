import SwiftUI

struct TermsOfUseView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    section(
                        title: "Acceptance of Terms",
                        body: "By downloading, installing, or using Tendril, you agree to these Terms of Use. If you do not agree, do not use the app."
                    )

                    section(
                        title: "Description of Service",
                        body: "Tendril is a habit tracking application. The app provides tools to create, track, and analyze daily habits. Some features require a Premium subscription."
                    )

                    section(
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
                    )

                    section(
                        title: "Refunds",
                        body: "All purchases are processed by Apple. For refunds, contact Apple Support or use the Report a Problem page at reportaproblem.apple.com."
                    )

                    section(
                        title: "User Data",
                        body: "Your data is stored on your device and optionally synced via your personal iCloud account. We do not collect, access, or store your personal data. See our Privacy Policy for details."
                    )

                    section(
                        title: "Intellectual Property",
                        body: "Tendril, its design, and its content are protected by copyright and intellectual property laws. You may not copy, modify, distribute, or reverse-engineer any part of the application."
                    )

                    section(
                        title: "Disclaimer",
                        body: "Tendril is provided \"as is\" without warranties of any kind. We do not guarantee that the app will be error-free or uninterrupted. Tendril is not a substitute for professional medical, psychological, or therapeutic advice."
                    )

                    section(
                        title: "Limitation of Liability",
                        body: "To the maximum extent permitted by law, Tendril and its developers shall not be liable for any indirect, incidental, special, or consequential damages arising from the use or inability to use the app."
                    )

                    section(
                        title: "Changes to Terms",
                        body: "We reserve the right to update these Terms of Use at any time. Continued use of the app after changes constitutes acceptance of the updated terms."
                    )

                    section(
                        title: "Contact",
                        body: "For questions about these terms, contact us at theknack2020@gmail.com."
                    )

                    Text("Last updated: March 2026")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .padding()
            }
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

    private func section(title: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            Text(body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TermsOfUseView()
}
