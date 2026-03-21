import SwiftUI

struct SettingsView: View {
    @State private var notifications = NotificationManager.shared
    @State private var subscriptions = SubscriptionManager.shared
    @State private var showingPaywall = false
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
                    Toggle("Daily Reminder", isOn: $notifications.reminderEnabled)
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
                            "Reminder Time",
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
                    Text("Notifications")
                } footer: {
                    Text("Get a gentle nudge to check in on your habits each day.")
                }

                // Premium
                Section {
                    if subscriptions.isPremium {
                        Label {
                            Text("Premium Active")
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
                                    Text("Upgrade to Premium")
                                        .font(.subheadline.weight(.medium))
                                    Text("Unlimited habits, analytics & more")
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
                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundStyle(.secondary)
                    }

                    Link(destination: URL(string: "https://tendril.app/privacy")!) {
                        HStack {
                            Text("Privacy Policy")
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                // Data
                Section("Your Data") {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("All data stays on your device")
                                .font(.subheadline)
                            Text("No accounts. No tracking. No ads.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "lock.shield.fill")
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
        }
    }
}

#Preview {
    SettingsView()
}
