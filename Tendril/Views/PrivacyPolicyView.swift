import SwiftUI

struct PrivacyPolicyView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Group {
                        section(
                            title: "Overview",
                            body: "Tendril is designed with your privacy as the top priority. We believe your personal data — including your habits, streaks, and progress — belongs to you and only you."
                        )

                        section(
                            title: "Data Collection",
                            body: "Tendril collects zero personal data. We do not use analytics SDKs, advertising frameworks, or any third-party tracking tools. Your habit data is stored exclusively on your device and, if you choose, synced via your personal iCloud account."
                        )

                        section(
                            title: "iCloud Sync",
                            body: "If you have iCloud enabled on your device, Tendril may sync your habit data across your Apple devices using Apple's CloudKit framework. This data is encrypted and stored in your personal iCloud account. We have no access to this data."
                        )

                        section(
                            title: "No Accounts Required",
                            body: "Tendril does not require you to create an account, provide an email address, or share any personal information to use the app."
                        )
                    }

                    Group {
                        section(
                            title: "Subscriptions",
                            body: "Premium subscriptions are processed entirely through Apple's App Store. We do not collect or store any payment information."
                        )

                        section(
                            title: "Third-Party Services",
                            body: "Tendril uses no third-party SDKs, analytics platforms, crash reporters, or advertising networks. The only external service used is Apple's native frameworks (StoreKit, CloudKit, WidgetKit)."
                        )

                        section(
                            title: "Data Deletion",
                            body: "You can delete all your data at any time by deleting the app from your device. If you use iCloud sync, you can also remove Tendril data from your iCloud storage via Settings > Apple ID > iCloud > Manage Storage."
                        )

                        section(
                            title: "Children's Privacy",
                            body: "Tendril does not knowingly collect data from children under 13. The app does not require any personal information from any user."
                        )

                        section(
                            title: "Changes to This Policy",
                            body: "We may update this privacy policy from time to time. Any changes will be reflected in app updates."
                        )

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Contact")
                                .font(.headline)
                                .accessibilityAddTraits(.isHeader)
                            Text("If you have questions about this privacy policy, please contact us at theknack2020@gmail.com")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Text("Last updated: March 2026")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                .padding()
            }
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
    PrivacyPolicyView()
}
