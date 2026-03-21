import SwiftUI

struct SettingsView: View {
    @State private var notifications = NotificationManager.shared
    @State private var subscriptions = SubscriptionManager.shared
    @State private var showingPaywall = false
    @State private var showingPrivacyPolicy = false
    @State private var reminderDate: Date = {
        var components = DateComponents()
        components.hour = 8
        components.minute = 0
        return Calendar.current.date(from: components) ?? .now
    }()

    var body: some View {
        NavigationStack {
            Form {
                // Notifications
                Section {
                    Toggle(String(localized: "daily_reminder"), isOn: $notifications.reminderEnabled)
                        .onChange(of: notifications.reminderEnabled) { _, enabled in
                            if enabled {
                                Task {
                                    if !notifications.isAuthorized {
                                        _ = await notifications.requestAuthorization()
                                    }
                                    await notifications.scheduleReminder()
                                }
                            } else {
                                notifications.cancelReminder()
                            }
                        }

                    if notifications.reminderEnabled {
                        DatePicker(
                            String(localized: "reminder_time"),
                            selection: $reminderDate,
                            displayedComponents: .hourAndMinute
                        )
                        .onChange(of: reminderDate) { _, newDate in
                            let components = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                            Task {
                                await notifications.updateReminderTime(
                                    hour: components.hour ?? 8,
                                    minute: components.minute ?? 0
                                )
                            }
                        }
                    }
                } header: {
                    Text("notifications")
                } footer: {
                    Text("notification_footer")
                }

                // Premium
                Section {
                    if subscriptions.isPremium {
                        Label {
                            Text("premium_active")
                                .font(.subheadline.weight(.medium))
                        } icon: {
                            Image(systemName: "checkmark.seal.fill")
                                .foregroundStyle(.green)
                        }
                    } else {
                        Button {
                            showingPaywall = true
                        } label: {
                            Label {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("upgrade_to_premium")
                                        .font(.subheadline.weight(.medium))
                                    Text("unlimited_desc")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            } icon: {
                                Image(systemName: "leaf.fill")
                                    .foregroundStyle(.green)
                            }
                        }
                    }
                }

                // About
                Section(String(localized: "about")) {
                    HStack {
                        Text("version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundStyle(.secondary)
                    }

                    Button {
                        showingPrivacyPolicy = true
                    } label: {
                        HStack {
                            Text("privacy_policy")
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Data
                Section(String(localized: "your_data")) {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("data_on_device")
                                .font(.subheadline)
                            Text("no_tracking")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "lock.shield.fill")
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle(String(localized: "settings"))
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .sheet(isPresented: $showingPrivacyPolicy) {
                PrivacyPolicyView()
            }
        }
    }
}

#Preview {
    SettingsView()
}
