import StoreKit
import SwiftUI

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.horizontalSizeClass) private var sizeClass
    @State private var subscriptions = SubscriptionManager.shared
    @State private var selectedProduct: Product?
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showingPrivacyPolicy = false
    @State private var showingTerms = false
    @State private var glowPhase: CGFloat = 0
    @ScaledMetric(relativeTo: .largeTitle) private var paywallHeroSize: CGFloat = 52

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: TendrilSpacing.xl) {
                    heroSection
                        .animatedAppear(delay: 0)
                    socialProofBanner
                        .animatedAppear(delay: 0.05)
                    comparisonTable
                        .animatedAppear(delay: 0.1)
                    productsSection
                        .animatedAppear(delay: 0.15)
                    purchaseButton
                        .animatedAppear(delay: 0.2)
                    trustBadges
                        .animatedAppear(delay: 0.22)
                    legalDisclosure
                    footerSection
                }
                .padding()
                .frame(maxWidth: sizeClass == .regular ? 600 : .infinity)
                .frame(maxWidth: .infinity)
            }
            .background(
                ZStack {
                    Color.black
                    // Ambient glow orbs
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.tendrilGreen.opacity(0.25), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 200
                            )
                        )
                        .frame(width: 400, height: 400)
                        .offset(x: -50, y: -120)
                        .blur(radius: 60)
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color(red: 0.2, green: 0.5, blue: 0.3).opacity(0.15), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 180
                            )
                        )
                        .frame(width: 360, height: 360)
                        .offset(x: 80, y: 300)
                        .blur(radius: 50)
                }
                .ignoresSafeArea()
            )
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        FeedbackManager.shared.buttonTap()
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    .accessibilityLabel("Close paywall")
                    .accessibilityHint("Returns to the previous screen")
                }
            }
            .alert("Purchase Error", isPresented: $showError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
            .sheet(isPresented: $showingPrivacyPolicy) {
                PrivacyPolicyView()
            }
            .sheet(isPresented: $showingTerms) {
                TermsOfUseView()
            }
            .onAppear {
                if selectedProduct == nil, let annual = subscriptions.annualProduct() {
                    selectedProduct = annual
                }
            }
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: TendrilSpacing.lg) {
            // Glowing leaf icon with PhaseAnimator
            ZStack {
                // Outer glow rings
                Circle()
                    .fill(Color.tendrilGreen.opacity(0.08))
                    .frame(width: 120, height: 120)
                Circle()
                    .fill(Color.tendrilGreen.opacity(0.05))
                    .frame(width: 160, height: 160)

                if reduceMotion {
                    Image(systemName: "leaf.fill")
                        .font(.system(size: paywallHeroSize, weight: .medium))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.green, Color.tendrilGreen, Color(red: 0.3, green: 0.7, blue: 0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: Color.tendrilGreen.opacity(0.5), radius: 20, x: 0, y: 8)
                } else {
                    PhaseAnimator([false, true]) { phase in
                        Image(systemName: "leaf.fill")
                            .font(.system(size: paywallHeroSize, weight: .medium))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [.green, Color.tendrilGreen, Color(red: 0.3, green: 0.7, blue: 0.4)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: Color.tendrilGreen.opacity(phase ? 0.6 : 0.3), radius: phase ? 24 : 16, x: 0, y: phase ? 10 : 6)
                            .scaleEffect(phase ? 1.05 : 1.0)
                    } animation: { _ in
                        .easeInOut(duration: 2.5)
                    }
                }
            }
            .accessibilityHidden(true)

            VStack(spacing: TendrilSpacing.sm) {
                Text("Tendril Premium")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                    .foregroundStyle(.white)

                Text("unlock_premium")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, TendrilSpacing.xxl)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Tendril Premium — Unlock your full potential")
    }

    // MARK: - Social Proof Banner

    private var socialProofBanner: some View {
        HStack(spacing: 6) {
            HStack(spacing: 2) {
                ForEach(0 ..< 5) { _ in
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                }
            }
            .accessibilityHidden(true)

            Text("4.8")
                .font(.system(.footnote, design: .rounded).weight(.bold))
                .foregroundStyle(.white)

            Text("·")
                .foregroundStyle(.white.opacity(0.3))
                .accessibilityHidden(true)

            Text("Loved by habit builders")
                .font(.footnote.weight(.medium))
                .foregroundStyle(.white.opacity(0.6))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(.white.opacity(0.08))
                .overlay(
                    Capsule()
                        .strokeBorder(.white.opacity(0.1), lineWidth: 0.5)
                )
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Rated 4.8 out of 5 stars. Loved by habit builders.")
    }

    // MARK: - Comparison Table

    private var comparisonTable: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Features")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text("Free")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.5))
                    .frame(width: 56)

                Text("Pro")
                    .font(.system(.footnote, design: .rounded).weight(.bold))
                    .foregroundStyle(Color.tendrilGreen)
                    .frame(width: 56)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)

            Divider().background(.white.opacity(0.1))

            // Rows
            ForEach(Array(comparisonRows.enumerated()), id: \.offset) { index, row in
                comparisonRow(row, isEven: index % 2 == 0)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(.white.opacity(0.08), lineWidth: 0.5)
                )
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Feature comparison table")
    }

    private func comparisonRow(_ row: ComparisonRow, isEven: Bool) -> some View {
        HStack {
            HStack(spacing: 8) {
                Image(systemName: row.icon)
                    .font(.callout)
                    .foregroundStyle(Color.tendrilGreen)
                    .frame(width: 20)
                    .accessibilityHidden(true)

                Text(row.feature)
                    .font(.callout.weight(.medium))
                    .foregroundStyle(.white.opacity(0.9))
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Group {
                if row.freeAvailable {
                    if let freeLimit = row.freeLimit {
                        Text(freeLimit)
                            .font(.system(.footnote, design: .rounded).weight(.medium))
                            .foregroundStyle(.white.opacity(0.5))
                    } else {
                        Image(systemName: "checkmark")
                            .font(.footnote.weight(.bold))
                            .foregroundStyle(.white.opacity(0.4))
                            .accessibilityHidden(true)
                    }
                } else {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white.opacity(0.2))
                        .accessibilityHidden(true)
                }
            }
            .frame(width: 56)

            Image(systemName: "checkmark")
                .font(.footnote.weight(.bold))
                .foregroundStyle(Color.tendrilGreen)
                .frame(width: 56)
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 11)
        .background(isEven ? .white.opacity(0.03) : .clear)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(row.feature): Free \(row.freeAvailable ? (row.freeLimit ?? "included") : "not included"), Pro included")
    }

    private var comparisonRows: [ComparisonRow] {
        [
            ComparisonRow(icon: "leaf.fill", feature: "Active Habits", freeAvailable: true, freeLimit: "3"),
            ComparisonRow(icon: "chart.xyaxis.line", feature: "Advanced Analytics", freeAvailable: false, freeLimit: nil),
            ComparisonRow(icon: "flame.fill", feature: "Streak Freezes", freeAvailable: false, freeLimit: nil),
            ComparisonRow(icon: "paintpalette.fill", feature: "Premium Themes", freeAvailable: false, freeLimit: nil),
            ComparisonRow(icon: "sparkles", feature: "Weekly Review", freeAvailable: false, freeLimit: nil),
            ComparisonRow(icon: "bell.badge.fill", feature: "Smart Reminders", freeAvailable: true, freeLimit: nil),
            ComparisonRow(icon: "square.grid.2x2.fill", feature: "Widget Support", freeAvailable: true, freeLimit: nil),
            ComparisonRow(icon: "tree.fill", feature: "Virtual Garden", freeAvailable: false, freeLimit: nil),
            ComparisonRow(icon: "icloud.fill", feature: "iCloud Sync", freeAvailable: false, freeLimit: nil),
            ComparisonRow(icon: "trophy.fill", feature: "All Achievements", freeAvailable: false, freeLimit: nil),
        ]
    }

    // MARK: - Products

    private var productsSection: some View {
        VStack(spacing: TendrilSpacing.md) {
            if subscriptions.isLoading {
                ProgressView()
                    .tint(.white)
                    .padding()
                    .accessibilityLabel("Loading subscription options")
            } else if subscriptions.products.isEmpty {
                Text("paywall_load_error")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                    .padding()
                    .accessibilityLabel("Unable to load subscription options. Please try again later.")
            } else {
                // Annual — Recommended
                if let annual = subscriptions.annualProduct() {
                    PaywallProductCard(
                        product: annual,
                        label: String(localized: "annual"),
                        badge: "BEST VALUE",
                        trialText: trialText(for: annual),
                        priceDetail: annualPriceDetail(annual),
                        isRecommended: true,
                        isSelected: selectedProduct?.id == annual.id
                    ) {
                        FeedbackManager.shared.selection()
                        withAnimation(TendrilSpring.interactive) {
                            selectedProduct = annual
                        }
                    }
                }

                // Lifetime
                if let lifetime = subscriptions.lifetimeProduct() {
                    PaywallProductCard(
                        product: lifetime,
                        label: String(localized: "lifetime"),
                        badge: nil,
                        trialText: nil,
                        priceDetail: String(localized: "one_time_purchase"),
                        isRecommended: false,
                        isSelected: selectedProduct?.id == lifetime.id
                    ) {
                        FeedbackManager.shared.selection()
                        withAnimation(TendrilSpring.interactive) {
                            selectedProduct = lifetime
                        }
                    }
                }
            }
        }
    }

    // MARK: - Purchase Button

    private var purchaseButton: some View {
        VStack(spacing: 10) {
            Button {
                FeedbackManager.shared.buttonTap()
                Task { await purchase() }
            } label: {
                if isPurchasing {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(purchaseButtonText)
                        .font(.system(.body, design: .rounded).weight(.bold))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                Group {
                    if selectedProduct != nil {
                        LinearGradient(
                            colors: [Color.tendrilGreen, Color(red: 0.3, green: 0.6, blue: 0.35)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        LinearGradient(colors: [.gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                    }
                }
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: selectedProduct != nil ? Color.tendrilGreen.opacity(0.4) : .clear, radius: 16, x: 0, y: 6)
            .disabled(selectedProduct == nil || isPurchasing)
            .buttonStyle(PrimaryCTAButtonStyle())
            .accessibilityLabel(purchaseButtonText)
            .accessibilityHint(selectedProduct != nil ? "Starts the purchase process" : "Select a plan first")

            if let product = selectedProduct, let trial = trialText(for: product) {
                Text(trial)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.5))
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var purchaseButtonText: String {
        guard let product = selectedProduct else {
            return String(localized: "continue")
        }
        if product.subscription?.introductoryOffer != nil {
            return String(localized: "start_free_trial")
        } else if product.type == .nonConsumable {
            return String(localized: "purchase_lifetime")
        } else {
            return String(localized: "subscribe_now")
        }
    }

    // MARK: - Trust Badges

    private var trustBadges: some View {
        HStack(spacing: 20) {
            trustBadge(icon: "lock.shield.fill", text: "Secure")
            trustBadge(icon: "arrow.uturn.left.circle.fill", text: "Cancel Anytime")
            trustBadge(icon: "arrow.clockwise.circle.fill", text: "Restore")
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Secure payment. Cancel anytime. Restore purchases available.")
    }

    private func trustBadge(icon: String, text: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.4))
                .accessibilityHidden(true)
            Text(text)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.white.opacity(0.4))
        }
    }

    // MARK: - Legal Disclosure (Apple Required)

    private var legalDisclosure: some View {
        VStack(spacing: 8) {
            Text(subscriptionDisclosure)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.3))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)

            Text("paywall_cancel_instructions")
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.3))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Subscription terms and cancellation details")
    }

    private var subscriptionDisclosure: String {
        guard let product = selectedProduct else {
            return String(localized: "paywall_general_terms")
        }
        if product.type == .nonConsumable {
            return String(localized: "paywall_lifetime_terms")
        }
        if let offer = product.subscription?.introductoryOffer {
            let trialDuration = formatPeriod(offer.period)
            return String(localized: "paywall_trial_terms \(trialDuration) \(product.displayPrice) \(formatSubscriptionPeriod(product))")
        }
        return String(localized: "paywall_sub_terms \(product.displayPrice) \(formatSubscriptionPeriod(product))")
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(spacing: TendrilSpacing.sm) {
            Button(String(localized: "restore_purchases")) {
                FeedbackManager.shared.buttonTap()
                Task { await subscriptions.restorePurchases() }
            }
            .font(.caption)
            .foregroundStyle(.white.opacity(0.5))
            .accessibilityLabel("Restore purchases")
            .accessibilityHint("Restores previously purchased subscriptions")

            HStack(spacing: 16) {
                Button(String(localized: "terms_of_use")) {
                    FeedbackManager.shared.light()
                    showingTerms = true
                }
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.4))
                .accessibilityLabel("Terms of Use")

                Text("·")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.2))
                    .accessibilityHidden(true)

                Button(String(localized: "privacy_policy")) {
                    FeedbackManager.shared.light()
                    showingPrivacyPolicy = true
                }
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.4))
                .accessibilityLabel("Privacy Policy")
            }
        }
        .padding(.bottom, TendrilSpacing.xl)
    }

    // MARK: - Helpers

    private func trialText(for product: Product) -> String? {
        guard let offer = product.subscription?.introductoryOffer else { return nil }
        let period = formatPeriod(offer.period)
        return String(localized: "free_trial_then \(period) \(product.displayPrice) \(formatSubscriptionPeriod(product))")
    }

    private func annualPriceDetail(_ product: Product) -> String {
        let monthlyEquivalent = product.price / 12
        let currencyCode = product.priceFormatStyle.currencyCode
        let formatted = monthlyEquivalent.formatted(.currency(code: currencyCode))
        return String(localized: "per_month_equivalent \(formatted)")
    }

    private func formatPeriod(_ period: Product.SubscriptionPeriod) -> String {
        switch period.unit {
        case .day:
            return period.value == 1 ? String(localized: "1_day") : String(localized: "n_days \(period.value)")
        case .week:
            return period.value == 1 ? String(localized: "1_week") : String(localized: "n_weeks \(period.value)")
        case .month:
            return period.value == 1 ? String(localized: "1_month") : String(localized: "n_months \(period.value)")
        case .year:
            return period.value == 1 ? String(localized: "1_year") : String(localized: "n_years \(period.value)")
        @unknown default:
            return ""
        }
    }

    private func formatSubscriptionPeriod(_ product: Product) -> String {
        guard let sub = product.subscription else { return "" }
        return formatPeriod(sub.subscriptionPeriod)
    }

    private func purchase() async {
        guard let product = selectedProduct else { return }
        isPurchasing = true
        defer { isPurchasing = false }

        do {
            let success = try await subscriptions.purchase(product)
            if success {
                FeedbackManager.shared.purchaseSuccess()
                SoundManager.shared.playCelebration()
                dismiss()
            }
        } catch {
            FeedbackManager.shared.error()
            SoundManager.shared.playError()
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

// MARK: - Comparison Row Model

private struct ComparisonRow {
    let icon: String
    let feature: String
    let freeAvailable: Bool
    let freeLimit: String?
}

// MARK: - Paywall Product Card

struct PaywallProductCard: View {
    let product: Product
    let label: String
    let badge: String?
    let trialText: String?
    let priceDetail: String?
    let isRecommended: Bool
    let isSelected: Bool
    let onTap: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                // Recommended badge bar
                if isRecommended {
                    HStack(spacing: 4) {
                        Image(systemName: "crown.fill")
                            .font(.caption2)
                            .accessibilityHidden(true)
                        Text(badge ?? "BEST VALUE")
                            .font(.system(.caption, design: .rounded).weight(.bold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 6)
                    .background(
                        LinearGradient(
                            colors: [Color.tendrilGreen, Color(red: 0.3, green: 0.6, blue: 0.35)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                }

                // Content
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(label)
                            .font(.system(.callout, design: .rounded).weight(.semibold))
                            .foregroundStyle(.white)

                        if let trialText {
                            Text(trialText)
                                .font(.footnote.weight(.medium))
                                .foregroundStyle(Color.tendrilGreen)
                        } else if let priceDetail {
                            Text(priceDetail)
                                .font(.footnote)
                                .foregroundStyle(.white.opacity(0.5))
                        }
                    }

                    Spacer()

                    Text(product.displayPrice)
                        .font(.system(.title3, design: .rounded).weight(.bold).monospacedDigit())
                        .foregroundStyle(.white)

                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isSelected ? Color.tendrilGreen : .white.opacity(0.3))
                        .font(.title3)
                        .contentTransition(.symbolEffect(.replace))
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .background(
                RoundedRectangle(cornerRadius: isRecommended ? 14 : 12, style: .continuous)
                    .fill(.white.opacity(isSelected ? 0.1 : 0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: isRecommended ? 14 : 12, style: .continuous)
                            .strokeBorder(
                                isSelected ? Color.tendrilGreen : .white.opacity(0.1),
                                lineWidth: isSelected ? 1.5 : 0.5
                            )
                    )
            )
            .shadow(color: isSelected ? Color.tendrilGreen.opacity(0.2) : .clear, radius: 12, x: 0, y: 4)
            .clipShape(RoundedRectangle(cornerRadius: isRecommended ? 14 : 12, style: .continuous))
        }
        .buttonStyle(CardPressButtonStyle())
        .animation(reduceMotion ? .none : TendrilSpring.interactive, value: isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label) plan, \(product.displayPrice)\(isRecommended ? ", recommended" : "")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(isSelected ? "Currently selected" : "Double tap to select this plan")
    }
}

#Preview {
    PaywallView()
}
