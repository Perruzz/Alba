import Foundation
import HealthKit

struct HealthKitSleepSummary: Sendable {
    let date: Date
    let bedTime: Date
    let wakeTime: Date
    let totalMinutes: Int
    let remMinutes: Int
    let deepMinutes: Int
    let lightMinutes: Int
    let awakeMinutes: Int
}

@MainActor
final class HealthKitService {
    static let shared = HealthKitService()
    private let store = HKHealthStore()

    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    func requestAuthorization() async -> Bool {
        guard isAvailable else { return false }
        let readTypes: Set<HKObjectType> = Set([
            HKObjectType.quantityType(forIdentifier: .stepCount),
            HKObjectType.quantityType(forIdentifier: .distanceWalkingRunning),
            HKObjectType.quantityType(forIdentifier: .heartRate),
            HKObjectType.categoryType(forIdentifier: .sleepAnalysis)
        ].compactMap { $0 })

        do {
            try await store.requestAuthorization(toShare: [], read: readTypes)
            return true
        } catch {
            return false
        }
    }

    func fetchTodayStepsAndDistance() async -> (steps: Int, distanceMeters: Double)? {
        guard isAvailable,
              let stepType = HKQuantityType.quantityType(forIdentifier: .stepCount),
              let distType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) else {
            return nil
        }

        let start = Date().startOfDay
        let predicate = HKQuery.predicateForSamples(withStart: start, end: Date(), options: .strictStartDate)

        async let stepsVal = sumQuantity(type: stepType, unit: .count(), predicate: predicate)
        async let distVal = sumQuantity(type: distType, unit: .meter(), predicate: predicate)
        let (s, d) = await (stepsVal, distVal)
        guard s > 0 || d > 0 else { return nil }
        return (Int(s.rounded()), d)
    }

    func fetchLatestHeartRate() async -> Int? {
        guard isAvailable,
              let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate) else {
            return nil
        }
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: hrType, predicate: nil, limit: 1, sortDescriptors: [sort]) { _, samples, _ in
                if let sample = samples?.first as? HKQuantitySample {
                    let bpm = sample.quantity.doubleValue(for: HKUnit.count().unitDivided(by: .minute()))
                    continuation.resume(returning: Int(bpm.rounded()))
                } else {
                    continuation.resume(returning: nil)
                }
            }
            store.execute(query)
        }
    }

    func fetchLastNightSleep() async -> HealthKitSleepSummary? {
        guard isAvailable,
              let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
            return nil
        }
        let end = Date()
        let start = end.addingTimeInterval(-36 * 3600)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        return await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sort]) { _, samples, _ in
                guard let categorySamples = samples as? [HKCategorySample], !categorySamples.isEmpty else {
                    continuation.resume(returning: nil)
                    return
                }

                var rem = 0
                var deep = 0
                var light = 0
                var awake = 0
                var earliestStart = Date.distantFuture
                var latestEnd = Date.distantPast

                for sample in categorySamples {
                    let mins = Int(sample.endDate.timeIntervalSince(sample.startDate) / 60.0)
                    guard mins > 0 else { continue }
                    earliestStart = min(earliestStart, sample.startDate)
                    latestEnd = max(latestEnd, sample.endDate)

                    switch sample.value {
                    case HKCategoryValueSleepAnalysis.asleepREM.rawValue:
                        rem += mins
                    case HKCategoryValueSleepAnalysis.asleepDeep.rawValue:
                        deep += mins
                    case HKCategoryValueSleepAnalysis.asleepCore.rawValue,
                         HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue:
                        light += mins
                    case HKCategoryValueSleepAnalysis.awake.rawValue:
                        awake += mins
                    default:
                        break
                    }
                }

                let total = rem + deep + light
                guard total > 0 else {
                    continuation.resume(returning: nil)
                    return
                }

                continuation.resume(returning: HealthKitSleepSummary(
                    date: latestEnd.startOfDay,
                    bedTime: earliestStart,
                    wakeTime: latestEnd,
                    totalMinutes: total,
                    remMinutes: rem,
                    deepMinutes: deep,
                    lightMinutes: light,
                    awakeMinutes: awake
                ))
            }
            store.execute(query)
        }
    }

    private func sumQuantity(type: HKQuantityType, unit: HKUnit, predicate: NSPredicate) async -> Double {
        await withCheckedContinuation { continuation in
            let query = HKStatisticsQuery(quantityType: type, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, stats, _ in
                let val = stats?.sumQuantity()?.doubleValue(for: unit) ?? 0
                continuation.resume(returning: val)
            }
            store.execute(query)
        }
    }
}
