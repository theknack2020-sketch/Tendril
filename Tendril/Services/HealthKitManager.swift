import Foundation
import HealthKit

/// Manages HealthKit data access for automatic habit completion.
///
/// All mutable state is read/written on `@MainActor`. HealthKit queries
/// run on their own internal queue; results are dispatched back to main.
@Observable
final class HealthKitManager: @unchecked Sendable {
    static let shared = HealthKitManager()

    // MARK: - Published State

    var isAvailable: Bool
    var authorizationStatus: [String: Bool] = [:]
    var todayValues: [String: Double] = [:]

    // MARK: - Private

    private let store: HKHealthStore?
    private var observerQueries: [String: HKObserverQuery] = [:]

    private init() {
        let available = HKHealthStore.isHealthDataAvailable()
        self.isAvailable = available
        self.store = available ? HKHealthStore() : nil
    }

    // MARK: - Supported Types

    /// Maps persisted string keys to HealthKit quantity types.
    static let supportedTypes: [String: HKQuantityTypeIdentifier] = [
        "stepCount": .stepCount,
        "dietaryWater": .dietaryWater,
        "mindfulSession": .appleExerciseTime, // placeholder — mindful handled separately
        "activeEnergyBurned": .activeEnergyBurned,
        "appleExerciseTime": .appleExerciseTime
    ]

    /// The category type used for mindfulness sessions.
    private static let mindfulCategoryType = HKCategoryType(.mindfulSession)

    /// Display metadata for the Health linking picker.
    struct HealthMetric: Identifiable, Sendable {
        let id: String         // persisted key
        let displayName: String
        let icon: String
        let unit: String       // display unit
        let defaultGoal: Double
    }

    static let availableMetrics: [HealthMetric] = [
        HealthMetric(id: "stepCount", displayName: "Steps", icon: "figure.walk", unit: "steps", defaultGoal: 10_000),
        HealthMetric(id: "dietaryWater", displayName: "Water", icon: "drop.fill", unit: "mL", defaultGoal: 2_000),
        HealthMetric(id: "mindfulSession", displayName: "Mindful Minutes", icon: "brain.head.profile", unit: "min", defaultGoal: 10),
        HealthMetric(id: "activeEnergyBurned", displayName: "Calories Burned", icon: "flame.fill", unit: "kcal", defaultGoal: 500),
        HealthMetric(id: "appleExerciseTime", displayName: "Exercise", icon: "figure.run", unit: "min", defaultGoal: 30)
    ]

    static func metric(for key: String) -> HealthMetric? {
        availableMetrics.first { $0.id == key }
    }

    // MARK: - Authorization

    /// Requests read authorization for the given metric keys.
    /// Returns `true` if the request completed without error.
    @MainActor
    func requestAuthorization(for keys: [String]) async -> Bool {
        guard let store else { return false }

        var types = Set<HKObjectType>()
        for key in keys {
            if key == "mindfulSession" {
                types.insert(Self.mindfulCategoryType)
            } else if let identifier = Self.supportedTypes[key],
                      let quantityType = HKQuantityType.quantityType(forIdentifier: identifier) {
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
            print("[Tendril] HealthKit authorization failed: \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - Fetch Today's Value

    /// Fetches the cumulative value for today for a given metric key.
    @MainActor
    func fetchTodayValue(for key: String) async -> Double {
        guard let store else { return 0 }

        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: .now)
        let predicate = HKQuery.predicateForSamples(withStart: startOfDay, end: .now, options: .strictStartDate)

        if key == "mindfulSession" {
            return await fetchMindfulMinutes(store: store, predicate: predicate)
        }

        guard let identifier = Self.supportedTypes[key],
              let quantityType = HKQuantityType.quantityType(forIdentifier: identifier) else {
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
                    print("[Tendril] HealthKit fetch error (\(key)): \(error.localizedDescription)")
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
    @MainActor
    func refreshTodayValues(for keys: [String]) async {
        for key in keys {
            let value = await fetchTodayValue(for: key)
            todayValues[key] = value
        }
    }

    // MARK: - Observer Queries (Real-time)

    /// Starts background observer queries for the given keys.
    /// Calls the `onChange` handler whenever new data is available.
    @MainActor
    func observeChanges(for keys: [String], onChange: @Sendable @escaping () -> Void) {
        guard let store else { return }

        for key in keys {
            // Don't double-register
            guard observerQueries[key] == nil else { continue }

            if key == "mindfulSession" {
                let query = HKObserverQuery(sampleType: Self.mindfulCategoryType, predicate: nil) { _, _, error in
                    if let error {
                        print("[Tendril] HealthKit observer error (mindfulSession): \(error.localizedDescription)")
                        return
                    }
                    onChange()
                }
                observerQueries[key] = query
                store.execute(query)
                continue
            }

            guard let identifier = Self.supportedTypes[key],
                  let quantityType = HKQuantityType.quantityType(forIdentifier: identifier) else {
                continue
            }

            let query = HKObserverQuery(sampleType: quantityType, predicate: nil) { _, _, error in
                if let error {
                    print("[Tendril] HealthKit observer error (\(key)): \(error.localizedDescription)")
                    return
                }
                onChange()
            }
            observerQueries[key] = query
            store.execute(query)
        }
    }

    /// Stops all active observer queries.
    @MainActor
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
                    print("[Tendril] HealthKit mindful fetch error: \(error.localizedDescription)")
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
            return .count()
        case .dietaryWater:
            return .literUnit(with: .milli)
        case .activeEnergyBurned:
            return .kilocalorie()
        case .appleExerciseTime:
            return .minute()
        default:
            return .count()
        }
    }
}
