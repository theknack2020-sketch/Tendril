import Foundation
import HealthKit
import OSLog

private let healthLogger = Logger(subsystem: "com.ufuk.tendril", category: "health")

/// Manages HealthKit data access for automatic habit completion.
///
/// All mutable state is read/written on the main actor. HealthKit queries
/// run on their own internal queue; completion handlers hop back to main
/// before touching any instance state.
@Observable
@MainActor
final class HealthKitManager {
    static let shared = HealthKitManager()

    // MARK: - Published State

    var isAvailable: Bool
    var authorizationStatus: [String: Bool] = [:]
    var todayValues: [String: Double] = [:]

    // MARK: - Private

    /// Immutable reference; marked `nonisolated` so HKHealthStore can be
    /// captured safely inside HealthKit completion blocks that run off
    /// the main actor.
    private nonisolated let store: HKHealthStore?
    private var observerQueries: [String: HKObserverQuery] = [:]

    private init() {
        let available = HKHealthStore.isHealthDataAvailable()
        isAvailable = available
        store = available ? HKHealthStore() : nil
    }

    // MARK: - Supported Types

    /// Maps persisted string keys to HealthKit quantity types.
    nonisolated static let supportedTypes: [String: HKQuantityTypeIdentifier] = [
        "stepCount": .stepCount,
        "dietaryWater": .dietaryWater,
        "mindfulSession": .appleExerciseTime, // placeholder — mindful handled separately
        "activeEnergyBurned": .activeEnergyBurned,
        "appleExerciseTime": .appleExerciseTime,
    ]

    /// The category type used for mindfulness sessions.
    private nonisolated static let mindfulCategoryType = HKCategoryType(.mindfulSession)

    /// Display metadata for the Health linking picker.
    struct HealthMetric: Identifiable {
        let id: String // persisted key
        let displayName: String
        let icon: String
        let unit: String // display unit
        let defaultGoal: Double
    }

    nonisolated static let availableMetrics: [HealthMetric] = [
        HealthMetric(id: "stepCount", displayName: "Steps", icon: "figure.walk", unit: "steps", defaultGoal: 10000),
        HealthMetric(id: "dietaryWater", displayName: "Water", icon: "drop.fill", unit: "mL", defaultGoal: 2000),
        HealthMetric(id: "mindfulSession", displayName: "Mindful Minutes", icon: "brain.head.profile", unit: "min", defaultGoal: 10),
        HealthMetric(id: "activeEnergyBurned", displayName: "Calories Burned", icon: "flame.fill", unit: "kcal", defaultGoal: 500),
        HealthMetric(id: "appleExerciseTime", displayName: "Exercise", icon: "figure.run", unit: "min", defaultGoal: 30),
    ]

    nonisolated static func metric(for key: String) -> HealthMetric? {
        availableMetrics.first { $0.id == key }
    }

    // MARK: - Authorization

    /// Requests read authorization for the given metric keys.
    /// Returns `true` if the request completed without error.
    func requestAuthorization(for keys: [String]) async -> Bool {
        guard let store else { return false }

        var types = Set<HKObjectType>()
        for key in keys {
            if key == "mindfulSession" {
                types.insert(Self.mindfulCategoryType)
            } else if let identifier = Self.supportedTypes[key],
                      let quantityType = HKQuantityType.quantityType(forIdentifier: identifier)
            {
                types.insert(quantityType)
            }
        }

        guard !types.isEmpty else { return false }

        do {
            try await store.requestAuthorization(toShare: [], read: types)
            for key in keys {
                authorizationStatus[key] = true
            }
            return true
        } catch {
            healthLogger.error("Authorization failed: \(error.localizedDescription, privacy: .public)")
            return false
        }
    }

    // MARK: - Fetch Today's Value

    /// Fetches the cumulative value for today for a given metric key.
    func fetchTodayValue(for key: String) async -> Double {
        guard let store else { return 0 }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: .now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: .now, options: .strictStartDate)

        if key == "mindfulSession" {
            return await fetchMindfulMinutes(store: store, predicate: predicate)
        }

        guard let identifier = Self.supportedTypes[key],
              let quantityType = HKQuantityType.quantityType(forIdentifier: identifier)
        else {
            return 0
        }

        let unit = Self.unit(for: identifier)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(
                quantityType: quantityType,
                quantitySamplePredicate: predicate,
                options: .cumulativeSum
            ) { _, statistics, error in
                if let error {
                    let message = error.localizedDescription
                    healthLogger.error("Fetch error [\(key, privacy: .public)]: \(message, privacy: .public)")
                    continuation.resume(returning: 0)
                    return
                }
                let value = statistics?.sumQuantity()?.doubleValue(for: unit) ?? 0
                continuation.resume(returning: value)
            }
            store.execute(query)
        }
    }

    /// Fetches all today values for the given keys and updates `todayValues`.
    func refreshTodayValues(for keys: [String]) async {
        for key in keys {
            let value = await fetchTodayValue(for: key)
            todayValues[key] = value
        }
    }

    // MARK: - Observer Queries (Real-time)

    /// Starts background observer queries for the given keys.
    /// Calls the `onChange` handler whenever new data is available.
    func observeChanges(for keys: [String], onChange: @Sendable @escaping () -> Void) {
        guard let store else { return }

        for key in keys {
            // Don't double-register
            guard observerQueries[key] == nil else { continue }

            if key == "mindfulSession" {
                let query = HKObserverQuery(
                    sampleType: Self.mindfulCategoryType,
                    predicate: nil
                ) { _, _, error in
                    if let error {
                        let message = error.localizedDescription
                        healthLogger.error("Mindful observer error: \(message, privacy: .public)")
                        return
                    }
                    onChange()
                }
                observerQueries[key] = query
                store.execute(query)
                continue
            }

            guard let identifier = Self.supportedTypes[key],
                  let quantityType = HKQuantityType.quantityType(forIdentifier: identifier)
            else {
                continue
            }

            let query = HKObserverQuery(
                sampleType: quantityType,
                predicate: nil
            ) { _, _, error in
                if let error {
                    let message = error.localizedDescription
                    healthLogger.error("Observer error [\(key, privacy: .public)]: \(message, privacy: .public)")
                    return
                }
                onChange()
            }
            observerQueries[key] = query
            store.execute(query)
        }
    }

    /// Stops all active observer queries.
    func stopObserving() {
        guard let store else { return }
        for (_, query) in observerQueries {
            store.stop(query)
        }
        observerQueries.removeAll()
    }

    // MARK: - Private Helpers

    private func fetchMindfulMinutes(store: HKHealthStore, predicate: NSPredicate) async -> Double {
        await withCheckedContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: Self.mindfulCategoryType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: nil
            ) { _, samples, error in
                if let error {
                    healthLogger.error("Mindful fetch error: \(error.localizedDescription, privacy: .public)")
                    continuation.resume(returning: 0)
                    return
                }
                let totalSeconds = (samples ?? []).reduce(0.0) { total, sample in
                    total + sample.endDate.timeIntervalSince(sample.startDate)
                }
                continuation.resume(returning: totalSeconds / 60.0)
            }
            store.execute(query)
        }
    }

    private static func unit(for identifier: HKQuantityTypeIdentifier) -> HKUnit {
        switch identifier {
        case .stepCount:
            .count()
        case .dietaryWater:
            .literUnit(with: .milli)
        case .activeEnergyBurned:
            .kilocalorie()
        case .appleExerciseTime:
            .minute()
        default:
            .count()
        }
    }
}
