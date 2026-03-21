import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var subscriptions = SubscriptionManager.shared
    @State private var selectedProduct: Product?
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""
    @State private var showingPrivacyPolicy = false
    @State private var showingTerms = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: TendrilSpacing.xl) {
                    heroSection
                    featuresSection
                    productsSection
                    purchaseButton
                    legalDisclosure
                    footerSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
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
                // Pre-select annual (best value) — Apple best practice for conversion
                if selectedProduct == nil, let annual = subscriptions.annualProduct() {
                    selectedProduct = annual
                }
            }
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: TendrilSpacing.md) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)

            Text("unlock_premium")
                .font(TendrilFont.title(.bold))
                .multilineTextAlignment(.center)

            Text("premium_subtitle")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, TendrilSpacing.xl)
    }

    // MARK: - Features

    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.md) {
            FeatureRow(icon: "infinity", title: String(localized: "feature_unlimited"), description: String(localized: "feature_unlimited_desc"))
            FeatureRow(icon: "chart.xyaxis.line", title: String(localized: "feature_analytics"), description: String(localized: "feature_analytics_desc"))
            FeatureRow(icon: "flame.fill", title: String(localized: "feature_freeze"), description: String(localized: "feature_freeze_desc"))
            FeatureRow(icon: "leaf.fill", title: String(localized: "feature_garden"), description: String(localized: "feature_garden_desc"))
            FeatureRow(icon: "lock.shield.fill", title: String(localized: "feature_privacy"), description: String(localized: "feature_privacy_desc"))
        }
        .tendrilCard()
    }

    // MARK: - Products

    private var productsSection: some View {
        VStack(spacing: TendrilSpacing.md) {
            if subscriptions.isLoading {
                ProgressView()
                    .padding()
            } else if subscriptions.products.isEmpty {
                Text("paywall_load_error")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                // Annual — highlighted, pre-selected
                if let annual = subscriptions.annualProduct() {
                    PricingCard(
                        product: annual,
                        label: String(localized: "annual"),
                        badge: String(localized: "best_value"),
                        trialText: trialText(for: annual),
                        priceDetail: annualPriceDetail(annual),
                        isHighlighted: true,
                        isSelected: selectedProduct?.id == annual.id
                    ) {
                        selectedProduct = annual
                    }
                }

                // Monthly
                if let monthly = subscriptions.monthlyProduct() {
                    PricingCard(
                        product: monthly,
                        label: String(localized: "monthly"),
                        badge: nil,
                        trialText: trialText(for: monthly),
                        priceDetail: String(localized: "per_month"),
                        isHighlighted: false,
                        isSelected: selectedProduct?.id == monthly.id
                    ) {
                        selectedProduct = monthly
                    }
                }

                // Lifetime
                if let lifetime = subscriptions.lifetimeProduct() {
                    PricingCard(
                        product: lifetime,
                        label: String(localized: "lifetime"),
                        badge: nil,
                        trialText: nil,
                        priceDetail: String(localized: "one_time_purchase"),
                        isHighlighted: false,
                        isSelected: selectedProduct?.id == lifetime.id
                    ) {
                        selectedProduct = lifetime
                    }
                }
            }
        }
    }

    // MARK: - Purchase Button

    private var purchaseButton: some View {
        VStack(spacing: 8) {
            Button {
                Task { await purchase() }
            } label: {
                if isPurchasing {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(purchaseButtonText)
                        .font(TendrilFont.headline())
                }
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(selectedProduct != nil ? Color.green : Color.gray)
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .disabled(selectedProduct == nil || isPurchasing)

            // Show what happens after trial ends — Apple requires this
            if let product = selectedProduct, let trial = trialText(for: product) {
                Text(trial)
                    .font(.caption)
                    .foregroundStyle(.secondary)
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

    // MARK: - Legal Disclosure (Apple Required)

    private var legalDisclosure: some View {
        VStack(spacing: 8) {
            // Full subscription disclosure — Apple requirement
            Text(subscriptionDisclosure)
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)

            // Cancellation instructions — Apple requirement
            Text("paywall_cancel_instructions")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 8)
        }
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
                Task { await subscriptions.restorePurchases() }
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            // Terms + Privacy links — Apple requires both on paywall
            HStack(spacing: 16) {
                Button(String(localized: "terms_of_use")) {
                    showingTerms = true
                }
                .font(.caption2)
                .foregroundStyle(.secondary)

                Text("·")
                    .font(.caption2)
                    .foregroundStyle(.quaternary)

                Button(String(localized: "privacy_policy")) {
                    showingPrivacyPolicy = true
                }
                .font(.caption2)
                .foregroundStyle(.secondary)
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
        let formatted = monthlyEquivalent.formatted(.currency(code: product.priceFormatStyle.currencyCode ?? "USD"))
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
            if success { dismiss() }
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }
    }
}

// MARK: - Feature Row

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: TendrilSpacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(.green)
                .frame(width: 28)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                Text(description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }
}

// MARK: - Pricing Card

struct PricingCard: View {
    let product: Product
    let label: String
    let badge: String?
    let trialText: String?
    let priceDetail: String?
    let isHighlighted: Bool
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(label)
                            .font(.subheadline.weight(.semibold))
                        if let badge {
                            Text(badge.uppercased())
                                .font(.system(size: 9, weight: .bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.green)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }

                    if let trialText {
                        Text(trialText)
                            .font(.caption)
                            .foregroundStyle(Color.tendrilGreen)
                    } else if let priceDetail {
                        Text(priceDetail)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Text(product.displayPrice)
                    .font(.headline.monospacedDigit())

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isSelected ? .green : .secondary)
                    .font(.title3)
            }
            .padding()
            .background {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color(.secondarySystemGroupedBackground))
                    .overlay {
                        if isSelected {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .strokeBorder(.green, lineWidth: 2)
                        }
                    }
            }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    PaywallView()
}
