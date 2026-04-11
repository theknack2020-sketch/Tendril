import SwiftData
import SwiftUI
import TipKit

struct SettingsView: View {
    @Query(filter: #Predicate<Habit> { !$0.isArchived }, sort: \Habit.position)
    private var habits: [Habit]
    @State private var notifications = NotificationManager.shared
    @State private var subscriptions = SubscriptionManager.shared
    @State private var themeManager = ThemeManager.shared
    @State private var showingPaywall = false
    @State private var showingPrivacyPolicy = false
    @State private var showingPrograms = false
    @State private var showingAccountability = false
    private let healthKit = HealthKitManager.shared
    private let premiumThemeTip = PremiumThemeTip()
    @State private var reminderDate: Date = {
        var components = DateComponents()
        components.hour = 8
        components.minute = 0
        return Calendar.current.date(from: components) ?? .now
    }()

    // Per-category notification toggles. Keys match
    // `NotificationCategory.enabledKey` so iOS-level Settings preferences and
    // in-app toggles stay in sync.
    @AppStorage("notif.streakAtRisk.enabled") private var streakAtRiskEnabled = true
    @AppStorage("notif.achievementUnlock.enabled") private var achievementUnlockEnabled = true
    @AppStorage("notif.lapsedReEngage.enabled") private var lapsedReEngageEnabled = true
    @AppStorage("notif.weeklyReviewReady.enabled") private var weeklyReviewEnabled = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var sizeClass

    private var isRegularWidth: Bool {
        sizeClass == .regular
    }

    var body: some View {
        NavigationStack {
            Form {
                // Pro Upgrade Banner (only if not premium)
                if !subscriptions.isPremium {
                    Section {
                        Button {
                            FeedbackManager.shared.cardPress()
                            showingPaywall = true
                        } label: {
                            HStack(spacing: TendrilSpacing.md) {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color.tendrilGreen.opacity(0.2), Color(red: 0.3, green: 0.6, blue: 0.35).opacity(0.1)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 44, height: 44)

                                    Image(systemName: "crown.fill")
                                        .font(.headline)
                                        .foregroundStyle(
                                            LinearGradient(
                                                colors: [.yellow, .orange],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .symbolEffect(.pulse, options: .repeating)
                                }
                                .accessibilityHidden(true)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text("upgrade_to_premium")
                                        .font(.callout.weight(.semibold))
                                        .foregroundStyle(.primary)
                                    Text("unlimited_desc")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.footnote.weight(.semibold))
                                    .foregroundStyle(.secondary)
                                    .accessibilityHidden(true)
                            }
                            .padding(.vertical, 4)
                        }
                        .listRowBackground(
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(Color(.secondarySystemGroupedBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                                        .strokeBorder(
                                            LinearGradient(
                                                colors: [Color.tendrilGreen.opacity(0.4), Color(red: 0.3, green: 0.6, blue: 0.35).opacity(0.2), Color.tendrilGreen.opacity(0.1)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            ),
                                            lineWidth: 1.5
                                        )
                                )
                                .padding(.horizontal, 2)
                                .padding(.vertical, 1)
                        )
                        .accessibilityLabel("Upgrade to Premium")
                        .accessibilityHint("Opens subscription options with unlimited habits and more features")
                    }
                    .animatedAppear(delay: 0)
                }

                // Habit Programs
                Section {
                    Button {
                        FeedbackManager.shared.buttonTap()
                        showingPrograms = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "sparkles")
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(Color.tendrilGreen)
                                .frame(width: 28)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(String(localized: "Habit Programs"))
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                Text(String(localized: "Curated routines to get started fast"))
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Text("\(ProgramLibrary.all.count)")
                                .font(.footnote.weight(.bold).monospacedDigit())
                                .foregroundStyle(Color.tendrilGreen)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.tendrilGreen.opacity(0.1), in: Capsule())

                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .accessibilityHidden(true)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Browse habit programs")
                    .accessibilityHint("Opens curated habit routines")
                }
                .animatedAppear(delay: 0.03)

                // Accountability
                Section {
                    Button {
                        FeedbackManager.shared.buttonTap()
                        showingAccountability = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "person.2.fill")
                                .font(.callout.weight(.semibold))
                                .foregroundStyle(.orange)
                                .frame(width: 28)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Accountability")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.primary)
                                Text("Share progress with partners")
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .accessibilityHidden(true)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Accountability partners")
                    .accessibilityHint("Share weekly progress with friends")
                }
                .animatedAppear(delay: 0.05)

                // Notifications
                Section {
                    Toggle(String(localized: "daily_reminder"), isOn: $notifications.reminderEnabled)
                        .onChange(of: notifications.reminderEnabled) { _, enabled in
                            FeedbackManager.shared.selection()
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
                        .accessibilityLabel("Daily reminder")
                        .accessibilityHint("Sends a daily notification to remind you to complete your habits")

                    if notifications.reminderEnabled {
                        DatePicker(
                            String(localized: "reminder_time"),
                            selection: $reminderDate,
                            displayedComponents: .hourAndMinute
                        )
                        .onChange(of: reminderDate) { _, newDate in
                            FeedbackManager.shared.selection()
                            let components = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                            Task {
                                await notifications.updateReminderTime(
                                    hour: components.hour ?? 8,
                                    minute: components.minute ?? 0
                                )
                            }
                        }
                        .accessibilityLabel("Reminder time")
                        .accessibilityHint("Choose the time for your daily reminder")
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                } header: {
                    settingSectionHeader(icon: "bell.badge.fill", title: "notifications", color: .blue)
                } footer: {
                    Text("notification_footer")
                }
                .animatedAppear(delay: 0.03)

                // Notification Categories — granular per-type toggles
                Section {
                    notificationCategoryToggle(
                        title: String(localized: "notif_streak_at_risk_title"),
                        caption: String(localized: "notif_streak_at_risk_caption"),
                        isOn: $streakAtRiskEnabled,
                        category: .streakAtRisk
                    )

                    notificationCategoryToggle(
                        title: String(localized: "notif_achievement_title"),
                        caption: String(localized: "notif_achievement_caption"),
                        isOn: $achievementUnlockEnabled,
                        category: .achievementUnlock
                    )

                    notificationCategoryToggle(
                        title: String(localized: "notif_lapsed_title"),
                        caption: String(localized: "notif_lapsed_caption"),
                        isOn: $lapsedReEngageEnabled,
                        category: .lapsedReEngage
                    )

                    notificationCategoryToggle(
                        title: String(localized: "notif_weekly_review_title"),
                        caption: String(localized: "notif_weekly_review_caption"),
                        isOn: $weeklyReviewEnabled,
                        category: .weeklyReviewReady
                    )
                } header: {
                    settingSectionHeader(icon: "bell.fill", title: "notif_categories_header", color: .blue)
                } footer: {
                    Text("notif_categories_footer")
                }
                .animatedAppear(delay: 0.04)

                // Apple Health
                if healthKit.isAvailable {
                    Section {
                        HStack(spacing: TendrilSpacing.md) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [.pink.opacity(0.15), .red.opacity(0.08)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 36, height: 36)

                                Image(systemName: "heart.fill")
                                    .font(.callout)
                                    .foregroundStyle(.pink)
                            }
                            .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Apple Health")
                                    .font(.subheadline.weight(.medium))
                                Text("Auto-complete habits with health data")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()

                            // Status badge
                            Text("Connected")
                                .font(.caption.weight(.medium))
                                .foregroundStyle(.green)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3)
                                .background(
                                    Capsule()
                                        .fill(.green.opacity(0.12))
                                )
                        }
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Apple Health integration. Connected. Auto-complete habits with health data.")

                        Button {
                            FeedbackManager.shared.buttonTap()
                            if let url = URL(string: "x-apple-health://") {
                                UIApplication.shared.open(url)
                            }
                        } label: {
                            HStack {
                                Text("Manage in Health App")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .accessibilityHidden(true)
                            }
                        }
                        .accessibilityLabel("Manage Health permissions")
                        .accessibilityHint("Opens the Apple Health app to manage data sharing")
                    } header: {
                        settingSectionHeader(icon: "heart.fill", title: "Health", color: .pink)
                    }
                    .animatedAppear(delay: 0.05)
                }

                // Feedback
                Section {
                    Toggle("Haptic Feedback", isOn: Binding(
                        get: { FeedbackManager.shared.isEnabled },
                        set: { FeedbackManager.shared.setEnabled($0) }
                    ))
                    .accessibilityLabel("Haptic feedback")
                    .accessibilityHint("Enables or disables vibration feedback when interacting with the app")

                    Toggle("Sound Effects", isOn: Binding(
                        get: { SoundManager.shared.isEnabled },
                        set: { SoundManager.shared.setEnabled($0) }
                    ))
                    .accessibilityLabel("Sound effects")
                    .accessibilityHint("Enables or disables sound effects for completions and actions")
                } header: {
                    settingSectionHeader(icon: "waveform", title: "Feedback", color: .purple)
                }
                .animatedAppear(delay: 0.07)

                // Themes
                Section {
                    themePickerGrid
                } header: {
                    settingSectionHeader(icon: "paintpalette.fill", title: "Appearance", color: .orange)
                }
                .animatedAppear(delay: 0.09)

                // Premium Status (if premium)
                if subscriptions.isPremium {
                    Section {
                        HStack(spacing: TendrilSpacing.md) {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.title2)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.green, Color.tendrilGreen],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .symbolEffect(.pulse, isActive: true)
                                .accessibilityHidden(true)

                            VStack(alignment: .leading, spacing: 2) {
                                Text("premium_active")
                                    .font(.subheadline.weight(.semibold))
                                Text("All features unlocked")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }

                            Spacer()
                        }
                        .padding(.vertical, 2)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Premium active. All features unlocked.")
                    } header: {
                        settingSectionHeader(icon: "leaf.fill", title: "Subscription", color: .green)
                    }
                    .animatedAppear(delay: 0.11)
                }

                // About
                Section {
                    // App icon + version card
                    HStack(spacing: TendrilSpacing.md) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.tendrilGreen.opacity(0.2), Color.tendrilGreen.opacity(0.08)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 48, height: 48)

                            Image(systemName: "leaf.fill")
                                .font(.title3)
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.green, Color.tendrilGreen],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        }
                        .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("Tendril")
                                .font(.callout.weight(.semibold))
                            Text("Version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
                    .padding(.vertical, 2)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Tendril, version \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")

                    // Share
                    Button {
                        FeedbackManager.shared.light()
                        shareApp()
                    } label: {
                        settingsRow(icon: "square.and.arrow.up", title: "Share Tendril", color: .blue)
                    }
                    .accessibilityLabel("Share Tendril")
                    .accessibilityHint("Share the app with friends")

                    // Rate
                    Button {
                        FeedbackManager.shared.light()
                        rateApp()
                    } label: {
                        settingsRow(icon: "star.fill", title: "Rate on App Store", color: .yellow)
                    }
                    .accessibilityLabel("Rate on App Store")
                    .accessibilityHint("Opens the App Store to rate Tendril")

                    // Privacy Policy
                    Button {
                        FeedbackManager.shared.light()
                        showingPrivacyPolicy = true
                    } label: {
                        settingsRow(icon: "hand.raised.fill", title: String(localized: "privacy_policy"), color: .indigo)
                    }
                    .accessibilityLabel("Privacy Policy")
                    .accessibilityHint("Opens the privacy policy details")
                } header: {
                    settingSectionHeader(icon: "info.circle.fill", title: String(localized: "about"), color: .gray)
                }
                .animatedAppear(delay: 0.13)

                // Data
                Section {
                    HStack(spacing: TendrilSpacing.md) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(.green.opacity(0.12))
                                .frame(width: 36, height: 36)

                            Image(systemName: "lock.shield.fill")
                                .font(.callout)
                                .foregroundStyle(.green)
                        }
                        .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: 2) {
                            Text("data_on_device")
                                .font(.subheadline.weight(.medium))
                            Text("no_tracking")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        Spacer()
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("Your data stays on your device. No tracking or analytics.")
                } header: {
                    settingSectionHeader(icon: "shield.checkered", title: String(localized: "your_data"), color: .green)
                }
                .animatedAppear(delay: 0.15)
            }
            .animation(reduceMotion ? .none : TendrilSpring.interactive, value: notifications.reminderEnabled)
            .navigationTitle(String(localized: "settings"))
            .sheet(isPresented: $showingPaywall) {
                PaywallView()
            }
            .sheet(isPresented: $showingPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showingPrograms) {
                ProgramBrowserView()
            }
            .sheet(isPresented: $showingAccountability) {
                AccountabilityView(habits: habits)
            }
            .onChange(of: showingPaywall) { _, showing in
                if showing { FeedbackManager.shared.sheetPresent() }
            }
        }
    }

    // MARK: - Section Header with Accent Bar

    private func settingSectionHeader(icon: String, title: LocalizedStringKey, color: Color) -> some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(
                    LinearGradient(
                        colors: [color, color.opacity(0.5)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 3, height: 14)

            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
                .accessibilityHidden(true)

            Text(title)
        }
    }

    private func settingSectionHeader(icon: String, title: String, color: Color) -> some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 1.5)
                .fill(
                    LinearGradient(
                        colors: [color, color.opacity(0.5)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 3, height: 14)

            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(color)
                .accessibilityHidden(true)

            Text(title)
        }
    }

    // MARK: - Notification Category Toggle

    private func notificationCategoryToggle(
        title: String,
        caption: String,
        isOn: Binding<Bool>,
        category: NotificationCategory
    ) -> some View {
        Toggle(isOn: isOn) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Text(caption)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .onChange(of: isOn.wrappedValue) { _, enabled in
            FeedbackManager.shared.selection()
            // NotificationManager reads the @AppStorage-backed key on its own,
            // so we only need to notify it to re-apply the scheduling state.
            Task {
                if enabled, !notifications.isAuthorized {
                    _ = await notifications.requestAuthorization()
                }
                notifications.setCategory(category, enabled: enabled)
            }
        }
        .accessibilityLabel(title)
        .accessibilityHint(caption)
    }

    // MARK: - Settings Row Helper

    private func settingsRow(icon: String, title: String, color: Color) -> some View {
        HStack {
            Image(systemName: icon)
                .font(.callout)
                .foregroundStyle(color)
                .frame(width: 24)
                .accessibilityHidden(true)
            Text(title)
                .foregroundStyle(.primary)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color(.tertiaryLabel))
                .accessibilityHidden(true)
        }
    }

    // MARK: - Theme Picker Grid

    private var themePickerGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5), spacing: 12) {
            ForEach(TendrilAppTheme.allCases) { theme in
                let isSelected = themeManager.currentTheme == theme
                let isLocked = theme.isPro && !subscriptions.isPremium

                Button {
                    if isLocked {
                        FeedbackManager.shared.cardPress()
                        // Surface the premium-theme tip the first time a free
                        // user taps any locked swatch.
                        PremiumThemeTip.tappedLocked = true
                        showingPaywall = true
                    } else {
                        FeedbackManager.shared.selection()
                        withAnimation(TendrilSpring.interactive) {
                            themeManager.setTheme(theme)
                        }
                    }
                } label: {
                    VStack(spacing: 5) {
                        ZStack {
                            // Larger swatch with glow
                            Circle()
                                .fill(theme.accent)
                                .frame(width: 52, height: 52)
                                .overlay(
                                    Circle()
                                        .fill(theme.cardLight)
                                        .frame(width: 24, height: 24)
                                )
                                .shadow(
                                    color: isSelected ? theme.accent.opacity(0.6) : .clear,
                                    radius: isSelected ? 10 : 0, x: 0, y: isSelected ? 3 : 0
                                )
                                .scaleEffect(isSelected ? 1.1 : 1.0)

                            // Selected ring
                            if isSelected {
                                Circle()
                                    .strokeBorder(.white, lineWidth: 2.5)
                                    .frame(width: 52, height: 52)
                                    .scaleEffect(1.1)

                                Image(systemName: "checkmark")
                                    .font(.callout.weight(.bold))
                                    .foregroundStyle(.white)
                                    .transition(.scale.combined(with: .opacity))
                                    .accessibilityHidden(true)
                            }

                            // Lock overlay
                            if isLocked {
                                Circle()
                                    .fill(.black.opacity(0.4))
                                    .frame(width: 52, height: 52)

                                Image(systemName: "lock.fill")
                                    .font(.callout)
                                    .foregroundStyle(.white.opacity(0.9))
                                    .accessibilityHidden(true)
                            }
                        }
                        .animation(reduceMotion ? .none : TendrilSpring.bouncy, value: isSelected)

                        Text(theme.displayName)
                            .font(.caption2.weight(isSelected ? .semibold : .medium))
                            .foregroundStyle(isSelected ? theme.accent : .secondary)
                            .lineLimit(1)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(theme.displayName)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
                .accessibilityHint(
                    isLocked
                        ? "Premium theme. Tap to unlock."
                        : "Select \(theme.displayName) theme"
                )
            }
        }
        .padding(.vertical, 6)
        .popoverTip(premiumThemeTip)
    }

    // MARK: - Actions

    private func shareApp() {
        // Real App Store URL for Tendril Habits (App ID 6760949423).
        // Includes a friendly invite message so the share text reads naturally.
        guard let url = URL(string: "https://apps.apple.com/app/tendril-habits/id6760949423") else { return }
        let invite = String(
            localized: "share_tendril_invite",
            defaultValue: "Check out Tendril Habits — a private, ad-free habit tracker that helps you grow 🌱"
        )
        let activityVC = UIActivityViewController(
            activityItems: [invite, url],
            applicationActivities: nil
        )
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootVC = windowScene.windows.first?.rootViewController
        {
            rootVC.present(activityVC, animated: true)
        }
    }

    private func rateApp() {
        // ?action=write-review jumps directly to the App Store review composer.
        if let url = URL(string: "https://apps.apple.com/app/id6760949423?action=write-review") {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    SettingsView()
}
