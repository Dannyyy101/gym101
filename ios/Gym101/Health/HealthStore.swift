import HealthKit
import OSLog

/// Reads Apple Health (decision 0038) and writes the values the user logs in the app (decision 0080).
final class HealthStore: @unchecked Sendable {
    private let store = HKHealthStore()
    private let logger = Logger(subsystem: "com.gym101.Gym101", category: "Health")

    /// Whether this device has Apple Health (not every iPad has).
    var isAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    /// The running or finished request for read access, so every caller waits for the same one.
    @MainActor private var accessRequest: Task<Void, Never>?

    /// Asks for read access to every type the app reads, the date of birth, and the biological sex.
    /// HealthKit only shows its sheet for types it hasn't asked about yet: on the first launch, and
    /// again when a new type is added. Returns once the user has answered; callers at the same time
    /// wait for the same request. Failures are logged; the app works without Apple Health.
    @MainActor
    func requestReadAccess() async {
        if accessRequest == nil {
            accessRequest = Task { await askForReadAccess() }
        }
        await accessRequest?.value
    }

    private func askForReadAccess() async {
        guard isAvailable else { return }
        do {
            try await store.requestAuthorization(toShare: [], read: Self.readTypes)
        } catch {
            logger.error("Asking for Apple Health access failed: \(error.localizedDescription)")
        }
    }

    /// Asks for write access to the types. HealthKit only shows its sheet for types it hasn't asked
    /// about yet. Returns once the user has answered.
    func requestWriteAccess(to types: [HealthDataType]) async throws {
        try await store.requestAuthorization(toShare: Set(types.map(\.sampleType)), read: [])
    }

    /// Saves `value` of a quantity type at `date`, in the type's unit. Throws if the user denied
    /// write access to the type.
    func save(_ value: Double, of type: HealthDataType, at date: Date) async throws {
        guard let quantityType = type.sampleType as? HKQuantityType, let unit = type.unit else {
            throw HealthStoreError.notAQuantityType
        }
        let quantity = HKQuantity(unit: unit, doubleValue: value)
        try await store.save(HKQuantitySample(type: quantityType, quantity: quantity, start: date, end: date))
    }

    /// The user's age in whole years today, `nil` if it isn't in Apple Health or access was denied.
    func age() -> Int? {
        guard let birthday = try? store.dateOfBirthComponents().date else { return nil }
        return Calendar.current.dateComponents([.year], from: birthday, to: .now).year
    }

    /// The user's birthday, `nil` if it isn't in Apple Health or access was denied.
    func birthday() -> Date? {
        try? store.dateOfBirthComponents().date
    }

    /// The sex to compare the user's values by, `nil` if Apple Health has neither male nor female
    /// or access was denied.
    func referenceSex() -> ReferenceSex? {
        switch try? store.biologicalSex().biologicalSex {
        case .male: .male
        case .female: .female
        default: nil
        }
    }

    /// The samples of a type that start in `interval`, oldest first. Empty if the user denied
    /// access: HealthKit doesn't tell apps whether read access was denied.
    func samples(of type: HealthDataType, in interval: DateInterval) async throws -> [HKSample] {
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.sample(type: type.sampleType, predicate: Self.startPredicate(for: interval))],
            sortDescriptors: [SortDescriptor(\.startDate, order: .forward)]
        )
        return try await descriptor.result(for: store)
    }

    /// The samples of a type that match `predicate` and were added since `anchor`, the ids of
    /// those deleted since, and the anchor to pass next time. `nil` reads from the beginning.
    func changes(
        of type: HealthDataType,
        matching predicate: NSPredicate,
        since anchor: HKQueryAnchor?
    ) async throws -> (added: [HKSample], deleted: [UUID], anchor: HKQueryAnchor) {
        let descriptor = HKAnchoredObjectQueryDescriptor(
            predicates: [.sample(type: type.sampleType, predicate: predicate)],
            anchor: anchor
        )
        let result = try await descriptor.result(for: store)
        return (result.addedSamples, result.deletedObjects.map(\.uuid), result.newAnchor)
    }

    /// The daily totals of a cumulative quantity type (steps, energy, distance, …) in `days`, by
    /// start of day, in the type's unit. They match Apple Health: HealthKit removes the overlap of
    /// samples from several sources (e.g. iPhone and Apple Watch). Days without samples are
    /// missing; other types have no totals.
    func dailyTotals(of type: HealthDataType, in days: DayRange) async throws -> [(day: Date, value: Double)] {
        guard let quantityType = type.sampleType as? HKQuantityType, quantityType.aggregationStyle == .cumulative,
              let unit = type.unit else { return [] }
        let interval = days.interval
        let descriptor = HKStatisticsCollectionQueryDescriptor(
            predicate: .quantitySample(type: quantityType, predicate: Self.overlapPredicate(for: interval)),
            options: .cumulativeSum,
            anchorDate: days.first,
            intervalComponents: DateComponents(day: 1)
        )
        let collection = try await descriptor.result(for: store)
        var totals: [(day: Date, value: Double)] = []
        collection.enumerateStatistics(from: interval.start, to: interval.end) { statistics, _ in
            if let sum = statistics.sumQuantity() {
                totals.append((statistics.startDate, sum.doubleValue(for: unit)))
            }
        }
        return totals
    }

    /// Calls `onChange` whenever samples of the type are added or deleted, also while the app isn't
    /// running: HealthKit launches it in the background for this (background delivery). Must be
    /// called at every launch. `onChange` returns whether it handled the change; if it didn't,
    /// HealthKit calls it again later.
    func observeChanges(of type: HealthDataType, onChange: @escaping @Sendable () async -> Bool) {
        guard isAvailable else { return }
        let query = HKObserverQuery(sampleType: type.sampleType, predicate: nil) { [logger] _, completionHandler, error in
            if let error {
                logger.error("Observing Apple Health failed: \(error.localizedDescription)")
                completionHandler()
                return
            }
            Task {
                if await onChange() {
                    completionHandler()
                }
            }
        }
        store.execute(query)
        store.enableBackgroundDelivery(for: type.sampleType, frequency: .immediate) { [logger] _, error in
            if let error {
                logger.error("Enabling background delivery failed: \(error.localizedDescription)")
            }
        }
    }

    private static var readTypes: Set<HKObjectType> {
        Set(HealthDataType.all.map(\.sampleType)).union([
            HKCharacteristicType(.dateOfBirth), HKCharacteristicType(.biologicalSex),
        ])
    }

    /// Samples that start in the interval.
    private static func startPredicate(for interval: DateInterval) -> NSPredicate {
        HKQuery.predicateForSamples(withStart: interval.start, end: interval.end, options: .strictStartDate)
    }

    /// Samples that overlap the interval. Statistics split a sample that spans two days between
    /// them, like Apple Health does.
    private static func overlapPredicate(for interval: DateInterval) -> NSPredicate {
        HKQuery.predicateForSamples(withStart: interval.start, end: interval.end)
    }
}
