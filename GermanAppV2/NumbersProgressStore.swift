import Foundation
import Observation
import SwiftData

struct NumbersAttemptRecord: Codable, Identifiable, Equatable {
    var id: UUID
    var timestamp: Date
    var direction: NumberExerciseDirection
    var expected: Int
    var heard: String
    var correct: Bool
    /// Seconds from card present until hit/miss. Nil for older records.
    var durationSeconds: Double?

    init(
        id: UUID = UUID(),
        timestamp: Date = .now,
        direction: NumberExerciseDirection,
        expected: Int,
        heard: String,
        correct: Bool,
        durationSeconds: Double? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.direction = direction
        self.expected = expected
        self.heard = heard
        self.correct = correct
        self.durationSeconds = durationSeconds
    }
}

struct NumbersSetRecord: Codable, Identifiable, Equatable {
    var id: UUID
    var timestamp: Date
    var direction: NumberExerciseDirection
    var correctCount: Int
    var total: Int

    init(
        id: UUID = UUID(),
        timestamp: Date = .now,
        direction: NumberExerciseDirection,
        correctCount: Int,
        total: Int
    ) {
        self.id = id
        self.timestamp = timestamp
        self.direction = direction
        self.correctCount = correctCount
        self.total = total
    }
}

struct NumbersDailySummary: Equatable {
    var setCount: Int
    var correctCount: Int
    var incorrectCount: Int
    /// Mean of today’s attempts with a recorded duration; nil when none.
    var averageDurationSeconds: Double?

    static let empty = NumbersDailySummary(
        setCount: 0,
        correctCount: 0,
        incorrectCount: 0,
        averageDurationSeconds: nil
    )
}

@Observable
final class NumbersProgressStore {
    private(set) var attempts: [NumbersAttemptRecord] = []
    private(set) var sets: [NumbersSetRecord] = []

    private let modelContext: ModelContext
    private let calendar: Calendar
    private let legacyFileURL: URL

    init(
        modelContext: ModelContext,
        calendar: Calendar = .current,
        legacyFileURL: URL? = nil
    ) {
        self.modelContext = modelContext
        self.calendar = calendar
        if let legacyFileURL {
            self.legacyFileURL = legacyFileURL
        } else {
            let support = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            let dir = support.appendingPathComponent("GermanAppV2", isDirectory: true)
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            self.legacyFileURL = dir.appendingPathComponent("numbers-progress.json")
        }
        migrateLegacyJSONIfNeeded()
        reload()
    }

    func recordAttempt(
        direction: NumberExerciseDirection,
        expected: Int,
        heard: String,
        correct: Bool,
        durationSeconds: Double? = nil,
        at date: Date = .now
    ) {
        let model = NumbersAttemptModel(
            timestamp: date,
            directionRaw: direction.rawValue,
            expected: expected,
            heard: heard,
            correct: correct,
            durationSeconds: durationSeconds
        )
        modelContext.insert(model)
        persist()
        reload()
    }

    func recordSet(
        direction: NumberExerciseDirection,
        correctCount: Int,
        total: Int,
        at date: Date = .now
    ) {
        let model = NumbersSetModel(
            timestamp: date,
            directionRaw: direction.rawValue,
            correctCount: correctCount,
            total: total
        )
        modelContext.insert(model)
        persist()
        reload()
    }

    func summary(for day: Date = .now) -> NumbersDailySummary {
        let dayAttempts = attempts.filter { calendar.isDate($0.timestamp, inSameDayAs: day) }
        let daySets = sets.filter { calendar.isDate($0.timestamp, inSameDayAs: day) }
        let correct = dayAttempts.filter(\.correct).count
        let incorrect = dayAttempts.count - correct
        let timed = dayAttempts.compactMap(\.durationSeconds)
        let average: Double?
        if timed.isEmpty {
            average = nil
        } else {
            average = timed.reduce(0, +) / Double(timed.count)
        }
        return NumbersDailySummary(
            setCount: daySets.count,
            correctCount: correct,
            incorrectCount: incorrect,
            averageDurationSeconds: average
        )
    }

    private struct LegacyPayload: Codable {
        var attempts: [NumbersAttemptRecord]
        var sets: [NumbersSetRecord]
    }

    private func migrateLegacyJSONIfNeeded() {
        guard FileManager.default.fileExists(atPath: legacyFileURL.path) else { return }

        let existingAttempts = (try? modelContext.fetch(FetchDescriptor<NumbersAttemptModel>())) ?? []
        let existingSets = (try? modelContext.fetch(FetchDescriptor<NumbersSetModel>())) ?? []
        guard existingAttempts.isEmpty, existingSets.isEmpty else {
            return
        }

        do {
            let data = try Data(contentsOf: legacyFileURL)
            let payload = try JSONDecoder().decode(LegacyPayload.self, from: data)
            for attempt in payload.attempts {
                modelContext.insert(
                    NumbersAttemptModel(
                        id: attempt.id,
                        timestamp: attempt.timestamp,
                        directionRaw: attempt.direction.rawValue,
                        expected: attempt.expected,
                        heard: attempt.heard,
                        correct: attempt.correct,
                        durationSeconds: attempt.durationSeconds
                    )
                )
            }
            for set in payload.sets {
                modelContext.insert(
                    NumbersSetModel(
                        id: set.id,
                        timestamp: set.timestamp,
                        directionRaw: set.direction.rawValue,
                        correctCount: set.correctCount,
                        total: set.total
                    )
                )
            }
            try modelContext.save()

            let migratedURL = legacyFileURL.appendingPathExtension("migrated")
            if FileManager.default.fileExists(atPath: migratedURL.path) {
                try? FileManager.default.removeItem(at: migratedURL)
            }
            try FileManager.default.moveItem(at: legacyFileURL, to: migratedURL)
        } catch {
            // Leave JSON in place; retry on a later launch.
        }
    }

    private func reload() {
        let attemptModels = (try? modelContext.fetch(
            FetchDescriptor<NumbersAttemptModel>(sortBy: [SortDescriptor(\.timestamp)])
        )) ?? []
        let setModels = (try? modelContext.fetch(
            FetchDescriptor<NumbersSetModel>(sortBy: [SortDescriptor(\.timestamp)])
        )) ?? []

        attempts = attemptModels.compactMap { model in
            guard let direction = NumberExerciseDirection(rawValue: model.directionRaw) else { return nil }
            return NumbersAttemptRecord(
                id: model.id,
                timestamp: model.timestamp,
                direction: direction,
                expected: model.expected,
                heard: model.heard,
                correct: model.correct,
                durationSeconds: model.durationSeconds
            )
        }
        sets = setModels.compactMap { model in
            guard let direction = NumberExerciseDirection(rawValue: model.directionRaw) else { return nil }
            return NumbersSetRecord(
                id: model.id,
                timestamp: model.timestamp,
                direction: direction,
                correctCount: model.correctCount,
                total: model.total
            )
        }
    }

    private func persist() {
        do {
            try modelContext.save()
        } catch {
            // Keep in-memory reloadable state; next write may succeed.
        }
    }
}

enum NumbersProgressContainer {
    static func make() -> ModelContainer {
        let schema = Schema([NumbersAttemptModel.self, NumbersSetModel.self])
        let configuration = ModelConfiguration(
            "NumbersProgress",
            schema: schema,
            cloudKitDatabase: .private("iCloud.com.scottrousepersonalteam.GermanAppV2")
        )
        do {
            return try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            // Fall back to local-only so practice still works if CloudKit setup fails.
            let local = ModelConfiguration(
                "NumbersProgressLocal",
                schema: schema,
                cloudKitDatabase: .none
            )
            do {
                return try ModelContainer(for: schema, configurations: [local])
            } catch {
                fatalError("Failed to create NumbersProgress ModelContainer: \(error)")
            }
        }
    }
}
