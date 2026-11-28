import Foundation
import Observation

enum NumbersSessionPhase: Equatable {
    case idle
    case presenting
    case revealed
    case finished
    case failed(String)
}

@Observable
final class NumbersExerciseSession {
    private(set) var phase: NumbersSessionPhase = .idle
    private(set) var direction: NumberExerciseDirection = .englishToGerman
    private(set) var prompts: [Int] = []
    private(set) var index = 0
    private(set) var hitCount = 0
    private(set) var statusMessage = "Choose a mode and start a set."

    private let speech: SpeechServices
    private let progress: NumbersProgressStore
    private var speakTask: Task<Void, Never>?
    private var cardStartedAt: Date?

    private static let selfScoreHeardMarker = "self"

    var currentPrompt: Int? {
        guard prompts.indices.contains(index) else { return nil }
        return prompts[index]
    }

    var progressLabel: String {
        guard !prompts.isEmpty else { return "—" }
        let displayIndex = min(index + 1, prompts.count)
        return "\(displayIndex) / \(prompts.count)"
    }

    var germanPhrase: String? {
        guard let value = currentPrompt else { return nil }
        return NumberLexicon.germanPhrase(for: value)
    }

    var isActive: Bool {
        switch phase {
        case .presenting, .revealed:
            return true
        case .idle, .finished, .failed:
            return false
        }
    }

    init(speech: SpeechServices, progress: NumbersProgressStore) {
        self.speech = speech
        self.progress = progress
    }

    func selectDirection(_ direction: NumberExerciseDirection) {
        guard !isActive else { return }
        self.direction = direction
    }

    func startSet(size: Int = 10) {
        guard !isActive else { return }
        stopSpeaking()
        let recent = Set(progress.attempts.suffix(40).map(\.expected))
        prompts = NumberPromptPicker.makeSet(size: size, avoiding: recent)
        index = 0
        hitCount = 0
        statusMessage = direction.isProduceGerman
            ? "Say the German out loud, then reveal."
            : "Listen, then reveal the number."
        phase = .presenting
        beginCardTiming()
        if direction.isRecognizeGerman {
            playCurrentGerman()
        }
    }

    func stop() {
        stopSpeaking()
        cardStartedAt = nil
        if phase != .finished {
            phase = .idle
            statusMessage = "Set stopped."
        }
    }

    func reveal() {
        guard phase == .presenting else { return }
        phase = .revealed
        statusMessage = "Mark hit or miss."
        if direction.isProduceGerman {
            playCurrentGerman()
        }
    }

    func replay() {
        guard phase == .presenting || phase == .revealed else { return }
        if direction.isRecognizeGerman {
            playCurrentGerman()
            return
        }
        // Produce: audio is the answer — only after reveal.
        guard phase == .revealed else { return }
        playCurrentGerman()
    }

    func markHit() {
        score(correct: true)
    }

    func markMiss() {
        score(correct: false)
    }

    private func score(correct: Bool) {
        guard phase == .revealed, let value = currentPrompt else { return }
        if correct { hitCount += 1 }

        let durationSeconds: Double?
        if let started = cardStartedAt {
            durationSeconds = max(0, Date.now.timeIntervalSince(started))
        } else {
            durationSeconds = nil
        }
        cardStartedAt = nil

        progress.recordAttempt(
            direction: direction,
            expected: value,
            heard: Self.selfScoreHeardMarker,
            correct: correct,
            durationSeconds: durationSeconds
        )

        let nextIndex = index + 1
        if nextIndex >= prompts.count {
            let total = prompts.count
            let hits = hitCount
            progress.recordSet(
                direction: direction,
                correctCount: hits,
                total: total
            )
            stopSpeaking()
            prompts = []
            index = 0
            cardStartedAt = nil
            phase = .idle
            statusMessage = "Finished. \(hits) of \(total) hits."
            return
        }

        stopSpeaking()
        index = nextIndex
        phase = .presenting
        statusMessage = direction.isProduceGerman
            ? "Say the German out loud, then reveal."
            : "Listen, then reveal the number."
        beginCardTiming()
        if direction.isRecognizeGerman {
            playCurrentGerman()
        }
    }

    private func beginCardTiming() {
        cardStartedAt = .now
    }

    private func playCurrentGerman() {
        guard let phrase = germanPhrase else { return }
        stopSpeaking()
        speakTask = Task { [weak self] in
            guard let self else { return }
            await self.speech.speak(text: phrase, locale: Locale(identifier: "de-DE"))
            if Task.isCancelled { return }
            if case .failed = self.phase { return }
            if let error = self.speech.lastError, self.speech.phase == .failed {
                self.phase = .failed(error)
                self.statusMessage = error
            }
        }
    }

    private func stopSpeaking() {
        speakTask?.cancel()
        speakTask = nil
        speech.stopSpeaking()
    }
}
