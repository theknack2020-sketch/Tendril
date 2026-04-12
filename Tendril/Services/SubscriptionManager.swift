import OSLog
import StoreKit
import SwiftUI

private let subscriptionLogger = Logger(subsystem: "com.ufuk.tendril", category: "subscription")

@Observable
final class SubscriptionManager: @unchecked Sendable {
    static let shared = SubscriptionManager()
    nonisolated init() {}

    var products: [Product] = []
    var purchasedProductIDs: Set<String> = []
    var isLoading = false

    var isPremium: Bool {
        #if DEBUG
            if CommandLine.arguments.contains("-DEMO_MODE") { return true }
        #endif
        return !purchasedProductIDs.isEmpty
    }

    private let productIDs: Set<String> = [
        "tendril.premium.monthly",
        "tendril.premium.annual",
        "tendril.premium.lifetime",
    ]

    private var transactionListener: Task<Void, Error>?

    func start() {
        transactionListener = listenForTransactions()
        Task { await loadProducts() }
        Task { await updatePurchasedProducts() }
    }

    deinit {
        transactionListener?.cancel()
    }

    // MARK: - Load Products

    @MainActor
    func loadProducts() async {
        isLoading = true
        defer { isLoading = false }

        do {
            let storeProducts = try await Product.products(for: productIDs)
            products = storeProducts.sorted { $0.price < $1.price }
        } catch {
            subscriptionLogger.error("Failed to load products: \(error.localizedDescription, privacy: .public)")
        }
    }

    // MARK: - Purchase

    @MainActor
    func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()

        switch result {
        case let .success(verification):
            let transaction = try checkVerified(verification)
            purchasedProductIDs.insert(transaction.productID)
            await transaction.finish()
            return true

        case .userCancelled:
            return false

        case .pending:
            return false

        @unknown default:
            return false
        }
    }

    // MARK: - Restore

    @MainActor
    func restorePurchases() async {
        try? await AppStore.sync()
        await updatePurchasedProducts()
    }

    // MARK: - Transaction Updates

    @MainActor
    func updatePurchasedProducts() async {
        var purchased: Set<String> = []

        // Check subscriptions
        for await result in Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result) {
                purchased.insert(transaction.productID)
            }
        }

        purchasedProductIDs = purchased
    }

    private func listenForTransactions() -> Task<Void, Error> {
        let manager = self
        return Task.detached {
            for await result in Transaction.updates {
                if case let .verified(transaction) = result {
                    await MainActor.run {
                        _ = manager.purchasedProductIDs.insert(transaction.productID)
                    }
                    await transaction.finish()
                }
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.unverified
        case let .verified(item):
            return item
        }
    }

    // MARK: - Helpers

    func monthlyProduct() -> Product? {
        products.first { $0.id == "tendril.premium.monthly" }
    }

    func annualProduct() -> Product? {
        products.first { $0.id == "tendril.premium.annual" }
    }

    func lifetimeProduct() -> Product? {
        products.first { $0.id == "tendril.premium.lifetime" }
    }
}

enum StoreError: Error {
    case unverified
}
