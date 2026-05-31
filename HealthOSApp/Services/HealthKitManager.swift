import Foundation
import HealthKit

@MainActor
class HealthKitManager: ObservableObject {
    private let store = HKHealthStore()
    private let defaults = UserDefaults.standard
    private let lastSyncKey = "hk_last_sync_date"

    private let readTypes: Set<HKObjectType> = {
        var types: Set<HKObjectType> = []
        let quantities: [HKQuantityTypeIdentifier] = [
            .bodyMass, .restingHeartRate, .activeEnergyBurned, .stepCount
        ]
        quantities.compactMap { HKQuantityType.quantityType(forIdentifier: $0) }.forEach { types.insert($0) }
        if let sleep = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) {
            types.insert(sleep)
        }
        return types
    }()

    private let writeTypes: Set<HKSampleType> = {
        [HKWorkoutType.workoutType()]
    }()

    // MARK: - Authorization

    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        try? await store.requestAuthorization(toShare: writeTypes, read: readTypes)
    }

    // MARK: - Sync today's data → server

    func syncToday() async {
        let today = Calendar.current.startOfDay(for: Date())
        let lastSync = defaults.object(forKey: lastSyncKey) as? Date ?? .distantPast

        // Only run once per day
        guard lastSync < today else { return }

        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.syncWeight() }
            group.addTask { await self.syncRestingHR() }
            group.addTask { await self.syncSteps() }
            group.addTask { await self.syncSleep() }
            group.addTask { await self.syncActiveEnergy() }
        }

        defaults.set(Date(), forKey: lastSyncKey)
    }

    // MARK: - Individual metric syncs

    private func syncWeight() async {
        guard let type = HKQuantityType.quantityType(forIdentifier: .bodyMass),
              let sample = await latestSample(type: type, within: 7) else { return }
        let kg = sample.quantity.doubleValue(for: .gramUnit(with: .kilo))
        try? await APIClient.shared.logMetric(type: "weight", value: kg, unit: "kg")
    }

    private func syncRestingHR() async {
        guard let type = HKQuantityType.quantityType(forIdentifier: .restingHeartRate),
              let sample = await latestSample(type: type, within: 1) else { return }
        let bpm = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
        try? await APIClient.shared.logMetric(type: "resting_hr", value: bpm, unit: "bpm")
    }

    private func syncSteps() async {
        guard let type = HKQuantityType.quantityType(forIdentifier: .stepCount) else { return }
        let steps = await sumToday(type: type, unit: .count())
        if steps > 0 {
            try? await APIClient.shared.logMetric(type: "steps", value: steps, unit: "steps")
        }
    }

    private func syncActiveEnergy() async {
        guard let type = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) else { return }
        let kcal = await sumToday(type: type, unit: .kilocalorie())
        if kcal > 0 {
            try? await APIClient.shared.logMetric(type: "active_energy", value: kcal, unit: "kcal")
        }
    }

    private func syncSleep() async {
        guard let type = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else { return }
        let (start, end) = todayRange()

        return await withCheckedContinuation { continuation in
            let predicate = HKQuery.predicateForSamples(withStart: start, end: end)
            let query = HKSampleQuery(sampleType: type, predicate: predicate,
                                      limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, samples, _ in
                guard let samples = samples as? [HKCategorySample] else {
                    continuation.resume(); return
                }
                let asleepStates: Set<Int> = [
                    HKCategoryValueSleepAnalysis.asleepCore.rawValue,
                    HKCategoryValueSleepAnalysis.asleepREM.rawValue,
                    HKCategoryValueSleepAnalysis.asleepDeep.rawValue,
                    HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue,
                ]
                let totalSecs = samples
                    .filter { asleepStates.contains($0.value) }
                    .reduce(0.0) { $0 + $1.endDate.timeIntervalSince($1.startDate) }
                let hours = totalSecs / 3600
                if hours > 0 {
                    Task {
                        try? await APIClient.shared.logMetric(type: "sleep_hrs", value: hours, unit: "hrs")
                        continuation.resume()
                    }
                } else {
                    continuation.resume()
                }
            }
            self.store.execute(query)
        }
    }

    // MARK: - Write workout to HealthKit

    func writeWorkout(activityType: HKWorkoutActivityType = .traditionalStrengthTraining,
                      start: Date, end: Date, kcal: Double? = nil) async {
        var metadata: [String: Any] = ["Source": "HealthOS"]
        var energyBurned: HKQuantity? = nil
        if let kcal {
            energyBurned = HKQuantity(unit: .kilocalorie(), doubleValue: kcal)
        }

        let workout = HKWorkout(activityType: activityType, start: start, end: end,
                                duration: end.timeIntervalSince(start),
                                totalEnergyBurned: energyBurned,
                                totalDistance: nil, device: nil, metadata: metadata)
        try? await store.save(workout)
    }

    // MARK: - Helpers

    private func latestSample(type: HKQuantityType, within days: Int) async -> HKQuantitySample? {
        let (start, _) = rangeFrom(daysAgo: days)
        let predicate  = HKQuery.predicateForSamples(withStart: start, end: Date())
        let sort       = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate,
                                      limit: 1, sortDescriptors: [sort]) { _, samples, _ in
                continuation.resume(returning: samples?.first as? HKQuantitySample)
            }
            store.execute(query)
        }
    }

    private func sumToday(type: HKQuantityType, unit: HKUnit) async -> Double {
        let (start, end) = todayRange()
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end)

        return await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate,
                                          options: .cumulativeSum) { _, stats, _ in
                continuation.resume(returning: stats?.sumQuantity()?.doubleValue(for: unit) ?? 0)
            }
            store.execute(query)
        }
    }

    private func todayRange() -> (Date, Date) { rangeFrom(daysAgo: 0) }

    private func rangeFrom(daysAgo: Int) -> (Date, Date) {
        let cal   = Calendar.current
        let start = cal.startOfDay(for: cal.date(byAdding: .day, value: -daysAgo, to: Date())!)
        let end   = cal.date(byAdding: .day, value: 1, to: start)!
        return (start, end)
    }
}
