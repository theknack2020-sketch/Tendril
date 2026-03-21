import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var subscriptions = SubscriptionManager.shared
    @State private var selectedProduct: Product?
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: TendrilSpacing.xl) {
                    // Hero
                    heroSection

                    // Features
                    featuresSection

                    // Products
                    productsSection

                    // Restore + Terms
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
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: TendrilSpacing.md) {
            Image(systemName: "leaf.fill")
                .font(.system(size: 48))
                .foregroundStyle(.green)

            Text("Unlock Tendril Premium")
                .font(TendrilFont.title(.bold))
                .multilineTextAlignment(.center)

            Text("Grow without limits. Track every habit,\nsee deeper insights, never lose a streak.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(.top, TendrilSpacing.xl)
    }

    // MARK: - Features

    private var featuresSection: some View {
        VStack(alignment: .leading, spacing: TendrilSpacing.md) {
            FeatureRow(icon: "infinity", title: "Unlimited Habits", description: "Track as many habits as you want")
            FeatureRow(icon: "chart.xyaxis.line", title: "Deep Analytics", description: "Weekly & monthly reviews with insights")
            FeatureRow(icon: "flame.fill", title: "Streak Freeze", description: "Protect your streaks when life gets busy")
            FeatureRow(icon: "paintpalette.fill", title: "Premium Themes", description: "Customize your experience")
            FeatureRow(icon: "lock.shield.fill", title: "Privacy First", description: "No ads, no tracking — ever")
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
                Text("Unable to load products. Please try again later.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding()
            } else {
                // Annual — highlighted
                if let annual = subscriptions.annualProduct() {
                    PricingCard(
                        product: annual,
                        label: "Annual",
                        detail: "Save 50%",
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
                        label: "Monthly",
                        detail: nil,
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
                        label: "Lifetime",
                        detail: "One-time purchase",
                        isHighlighted: false,
                        isSelected: selectedProduct?.id == lifetime.id
                    ) {
                        selectedProduct = lifetime
                    }
                }

                // Purchase button
                Button {
                    Task { await purchase() }
                } label: {
                    if isPurchasing {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Continue")
                            .font(TendrilFont.headline())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(selectedProduct != nil ? Color.green : Color.gray)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .disabled(selectedProduct == nil || isPurchasing)
                .padding(.top, TendrilSpacing.sm)
            }
        }
    }

    // MARK: - Footer

    private var footerSection: some View {
        VStack(spacing: TendrilSpacing.sm) {
            Button("Restore Purchases") {
                Task { await subscriptions.restorePurchases() }
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            Text("Payment will be charged to your Apple ID account. Subscriptions auto-renew unless cancelled at least 24 hours before the end of the current period.")
                .font(.caption2)
                .foregroundStyle(.tertiary)
                .multilineTextAlignment(.center)
        }
        .padding(.bottom, TendrilSpacing.xl)
    }

    // MARK: - Purchase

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
    let detail: String?
    let isHighlighted: Bool
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(label)
                            .font(.subheadline.weight(.semibold))
                        if isHighlighted {
                            Text("BEST VALUE")
                                .font(.system(size: 9, weight: .bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(.green)
                                .foregroundStyle(.white)
                                .clipShape(Capsule())
                        }
                    }
                    if let detail {
                        Text(detail)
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
