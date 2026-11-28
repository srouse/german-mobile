import Foundation
import SwiftData

@Model
final class NumbersAttemptModel {
    var id: UUID
    var timestamp: Date
    var directionRaw: String
    var expected: Int
    var heard: String
    var correct: Bool
    var durationSeconds: Double?

    init(
        id: UUID = UUID(),
        timestamp: Date = .now,
        directionRaw: String,
        expected: Int,
        heard: String,
        correct: Bool,
        durationSeconds: Double? = nil
    ) {
        self.id = id
        self.timestamp = timestamp
        self.directionRaw = directionRaw
        self.expected = expected
        self.heard = heard
        self.correct = correct
        self.durationSeconds = durationSeconds
    }
}

@Model
final class NumbersSetModel {
    var id: UUID
    var timestamp: Date
    var directionRaw: String
    var correctCount: Int
    var total: Int

    init(
        id: UUID = UUID(),
        timestamp: Date = .now,
        directionRaw: String,
        correctCount: Int,
        total: Int
    ) {
        self.id = id
        self.timestamp = timestamp
        self.directionRaw = directionRaw
        self.correctCount = correctCount
        self.total = total
    }
}
