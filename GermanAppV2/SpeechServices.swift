import AudioToolbox
import AVFoundation
import Foundation
import Observation
import Speech

enum SpeechPhase: Equatable {
    case idle
    case preparing
    case ready
    case recording
    case busy
    case failed
}

@Observable
final class SpeechServices {
    private(set) var phase: SpeechPhase = .idle
    private(set) var lastError: String?
    private(set) var practiceSessionActive = false
    /// Live STT text while recording (partial results).
    private(set) var partialTranscript = ""
    /// Locale currently used for recognition, e.g. `de-DE`.
    private(set) var recognitionLocaleID = ""

    private let synthesizer = AVSpeechSynthesizer()
    private let synthesizerBridge = SpeechSynthesizerBridge()
    private let levelMeter = InputLevelMeter()
    private var germanVoice: AVSpeechSynthesisVoice?
    private var englishVoice: AVSpeechSynthesisVoice?
    private var germanRecognizer: SFSpeechRecognizer?
    private var englishRecognizer: SFSpeechRecognizer?
    private var audioEngine: AVAudioEngine?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var latestTranscript = ""
    private var prepareTask: Task<Void, Never>?

    var isReady: Bool { phase == .ready }
    var isPreparing: Bool { phase == .preparing }
    var isBusy: Bool { phase == .busy || phase == .recording }

    init() {
        synthesizer.delegate = synthesizerBridge
    }

    func ensurePrepared() {
        if prepareTask != nil { return }
        if phase == .ready || phase == .preparing { return }
        prepareTask = Task { await prepare() }
    }

    func prepare() async {
        if phase == .ready || phase == .preparing { return }
        phase = .preparing
        lastError = nil
        do {
            germanVoice = Self.resolveVoice(languagePrefix: "de", fallbackIdentifier: "de-DE")
            englishVoice = Self.resolveVoice(languagePrefix: "en", fallbackIdentifier: "en-US")
            guard germanVoice != nil else {
                throw SpeechServiceError.voiceUnavailable(language: "German")
            }
            guard englishVoice != nil else {
                throw SpeechServiceError.voiceUnavailable(language: "English")
            }

            germanRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "de-DE"))
            englishRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))
            guard let germanRecognizer, germanRecognizer.isAvailable else {
                throw SpeechServiceError.recognizerUnavailable(language: "German")
            }
            guard let englishRecognizer, englishRecognizer.isAvailable else {
                throw SpeechServiceError.recognizerUnavailable(language: "English")
            }

            try await Self.requestSpeechRecognitionAccess()
            phase = .ready
        } catch {
            phase = .failed
            lastError = error.localizedDescription
            prepareTask = nil
        }
    }

    func beginPracticeSession() async {
        await ensureReadyForWork()
        guard phase == .ready || phase == .failed else { return }
        do {
            try await Self.requestMicrophoneAccess()
            try await Self.requestSpeechRecognitionAccess()
            practiceSessionActive = true
            try configureSession(forRecording: true)
            lastError = nil
            phase = .ready
        } catch {
            practiceSessionActive = false
            phase = .failed
            lastError = error.localizedDescription
        }
    }

    func endPracticeSession() {
        if phase == .recording {
            _ = stopRecognition()
        }
        stopSpeaking()
        practiceSessionActive = false
        partialTranscript = ""
        recognitionLocaleID = ""
        #if !os(macOS)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        #endif
        if phase != .failed {
            phase = .ready
        }
    }

    /// Stops in-progress TTS immediately (safe if nothing is speaking).
    func stopSpeaking() {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        if phase == .busy {
            phase = .ready
        }
    }

    /// Non-speech “your turn” cue so English TTS doesn’t poison German recognition.
    func playSpeakCue() async {
        await settleAudioGraphForPlayback()
        #if !os(macOS)
        try? configureSession(forRecording: practiceSessionActive)
        #endif
        AudioServicesPlaySystemSound(1113)
        try? await Task.sleep(for: .milliseconds(280))
    }

    func speak(text: String, locale: Locale = Locale(identifier: "de-DE")) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            phase = .failed
            lastError = "Nothing to speak."
            return
        }

        await ensureReadyForWork()
        guard phase == .ready || phase == .failed else { return }

        do {
            if phase == .recording {
                _ = stopRecognition()
            }
            await settleAudioGraphForPlayback()

            if synthesizer.isSpeaking {
                synthesizer.stopSpeaking(at: .immediate)
            }
            try configureSession(forRecording: practiceSessionActive)
            phase = .busy
            lastError = nil

            let utterance = AVSpeechUtterance(string: trimmed)
            utterance.voice = voice(for: locale) ?? AVSpeechSynthesisVoice(language: locale.identifier)
            utterance.rate = AVSpeechUtteranceDefaultSpeechRate

            try await synthesizerBridge.speak(utterance, using: synthesizer)
            phase = .ready
        } catch {
            phase = .failed
            lastError = error.localizedDescription
        }
    }

    func startRecording(locale: Locale = Locale(identifier: "de-DE")) async {
        await ensureReadyForWork()
        guard phase == .ready || phase == .failed else { return }

        do {
            try await Self.requestMicrophoneAccess()
            try await Self.requestSpeechRecognitionAccess()
            try configureSession(forRecording: true)
            try startRecognition(locale: locale)
            phase = .recording
            lastError = nil
        } catch {
            cleanupRecognition()
            phase = .failed
            lastError = error.localizedDescription
        }
    }

    func stopRecordingAndTranscribe(locale: Locale = Locale(identifier: "de-DE")) async -> String? {
        _ = locale
        guard phase == .recording else { return nil }
        phase = .busy
        let text = stopRecognition().trimmingCharacters(in: .whitespacesAndNewlines)
        await settleAudioGraphForPlayback()
        if text.isEmpty {
            lastError = "No speech recognized."
            phase = .ready
            return nil
        }
        lastError = nil
        phase = .ready
        return text
    }

    /// Records until real mic silence after speech, or `timeout`. Live text updates `partialTranscript`.
    func recordAnswer(
        locale: Locale,
        timeout: Duration = .seconds(10),
        minimum: Duration = .seconds(1),
        silenceAfterSpeech: Duration = .milliseconds(900)
    ) async -> String? {
        partialTranscript = ""
        recognitionLocaleID = locale.identifier
        levelMeter.reset()

        await startRecording(locale: locale)
        guard phase == .recording else { return nil }

        let started = ContinuousClock.now
        let deadline = started + timeout
        let calibrateUntil = started + .milliseconds(350)
        var noiseFloor: Float = 0.004
        var sawSpeech = false
        var quietSince: ContinuousClock.Instant?

        while ContinuousClock.now < deadline, phase == .recording {
            try? await Task.sleep(for: .milliseconds(50))
            let level = levelMeter.rms

            if ContinuousClock.now < calibrateUntil {
                // Learn ambient floor before treating energy as speech.
                noiseFloor = max(noiseFloor, min(level, 0.05))
                continue
            }

            let speechThreshold = max(0.012, noiseFloor * 3.5)
            let silenceThreshold = max(0.006, noiseFloor * 1.8)

            if level >= speechThreshold {
                sawSpeech = true
                quietSince = nil
            } else if sawSpeech, level <= silenceThreshold {
                if quietSince == nil {
                    quietSince = ContinuousClock.now
                } else if ContinuousClock.now - started >= minimum,
                          ContinuousClock.now - quietSince! >= silenceAfterSpeech {
                    break
                }
            } else if sawSpeech {
                // Mid-level / still speaking — keep waiting.
                quietSince = nil
            }
        }

        return await stopRecordingAndTranscribe(locale: locale)
    }

    private func ensureReadyForWork() async {
        if phase == .ready { return }
        if phase == .preparing, let prepareTask {
            await prepareTask.value
            return
        }
        await prepare()
    }

    private func voice(for locale: Locale) -> AVSpeechSynthesisVoice? {
        let id = locale.identifier.lowercased()
        if id.hasPrefix("de") { return germanVoice }
        if id.hasPrefix("en") { return englishVoice }
        return AVSpeechSynthesisVoice(language: locale.identifier)
    }

    private func recognizer(for locale: Locale) -> SFSpeechRecognizer? {
        let id = locale.identifier.lowercased()
        if id.hasPrefix("de") { return germanRecognizer }
        if id.hasPrefix("en") { return englishRecognizer }
        return SFSpeechRecognizer(locale: locale)
    }

    private func startRecognition(locale: Locale) throws {
        cleanupRecognition()
        latestTranscript = ""
        partialTranscript = ""
        recognitionLocaleID = locale.identifier
        levelMeter.reset()

        guard let recognizer = recognizer(for: locale), recognizer.isAvailable else {
            throw SpeechServiceError.recognizerUnavailable(language: locale.identifier)
        }

        let engine = AVAudioEngine()
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        if #available(iOS 13, *) {
            request.requiresOnDeviceRecognition = false
        }

        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        let meter = levelMeter
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            meter.ingest(buffer)
            request.append(buffer)
        }

        engine.prepare()
        try engine.start()

        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let result {
                let text = result.bestTranscription.formattedString
                Task { @MainActor in
                    self.latestTranscript = text
                    self.partialTranscript = text
                }
            }
            if error != nil {
                // Keep whatever partial text we have; stop path reports empty if needed.
            }
        }

        audioEngine = engine
        recognitionRequest = request
    }

    private func stopRecognition() -> String {
        recognitionRequest?.endAudio()
        if let engine = audioEngine {
            if engine.isRunning {
                engine.stop()
            }
            engine.inputNode.removeTap(onBus: 0)
            engine.reset()
        }
        recognitionTask?.cancel()

        let text = latestTranscript.isEmpty ? partialTranscript : latestTranscript
        cleanupRecognition()
        return text
    }

    private func cleanupRecognition() {
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        if let engine = audioEngine {
            if engine.isRunning {
                engine.stop()
            }
            engine.inputNode.removeTap(onBus: 0)
            engine.reset()
        }
        audioEngine = nil
    }

    private func settleAudioGraphForPlayback() async {
        cleanupRecognition()
        #if !os(macOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setActive(false, options: .notifyOthersOnDeactivation)
        try? configureSession(forRecording: practiceSessionActive)
        #endif
        try? await Task.sleep(for: .milliseconds(180))
    }

    private func configureSession(forRecording: Bool) throws {
        #if !os(macOS)
        let session = AVAudioSession.sharedInstance()
        if practiceSessionActive || forRecording {
            try session.setCategory(
                .playAndRecord,
                mode: .spokenAudio,
                options: [.defaultToSpeaker, .allowBluetoothHFP]
            )
        } else {
            try session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        }
        try session.setActive(true)
        #endif
    }

    private static func resolveVoice(languagePrefix: String, fallbackIdentifier: String) -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language.lowercased().hasPrefix(languagePrefix.lowercased())
        }
        if let enhanced = voices.first(where: { $0.quality == .enhanced || $0.quality == .premium }) {
            return enhanced
        }
        return AVSpeechSynthesisVoice(language: fallbackIdentifier) ?? voices.first
    }

    private static func requestSpeechRecognitionAccess() async throws {
        switch SFSpeechRecognizer.authorizationStatus() {
        case .authorized:
            return
        case .denied, .restricted:
            throw SpeechServiceError.speechRecognitionDenied
        case .notDetermined:
            let newStatus: SFSpeechRecognizerAuthorizationStatus = await withCheckedContinuation { continuation in
                SFSpeechRecognizer.requestAuthorization { continuation.resume(returning: $0) }
            }
            guard newStatus == .authorized else {
                throw SpeechServiceError.speechRecognitionDenied
            }
        @unknown default:
            throw SpeechServiceError.speechRecognitionDenied
        }
    }

    private static func requestMicrophoneAccess() async throws {
        #if os(macOS)
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            return
        case .notDetermined:
            let granted = await AVCaptureDevice.requestAccess(for: .audio)
            if !granted {
                throw SpeechServiceError.microphoneDenied
            }
        default:
            throw SpeechServiceError.microphoneDenied
        }
        #else
        switch AVAudioApplication.shared.recordPermission {
        case .granted:
            return
        case .denied:
            throw SpeechServiceError.microphoneDenied
        case .undetermined:
            let granted = await AVAudioApplication.requestRecordPermission()
            if !granted {
                throw SpeechServiceError.microphoneDenied
            }
        @unknown default:
            throw SpeechServiceError.microphoneDenied
        }
        #endif
    }
}

enum SpeechServiceError: LocalizedError {
    case notReady
    case microphoneDenied
    case speechRecognitionDenied
    case voiceUnavailable(language: String)
    case recognizerUnavailable(language: String)
    case emptyRecording

    var errorDescription: String? {
        switch self {
        case .notReady:
            return "Speech is not ready."
        case .microphoneDenied:
            return "Microphone access is denied."
        case .speechRecognitionDenied:
            return "Speech recognition access is denied."
        case .voiceUnavailable(let language):
            return "No \(language) system voice is available."
        case .recognizerUnavailable(let language):
            return "\(language) speech recognition is unavailable."
        case .emptyRecording:
            return "No audio was recorded."
        }
    }
}

/// Thread-safe RMS meter for the recognition audio tap.
private final class InputLevelMeter: @unchecked Sendable {
    private let lock = NSLock()
    private var _rms: Float = 0

    var rms: Float {
        lock.lock()
        defer { lock.unlock() }
        return _rms
    }

    func reset() {
        lock.lock()
        _rms = 0
        lock.unlock()
    }

    func ingest(_ buffer: AVAudioPCMBuffer) {
        guard let channels = buffer.floatChannelData else { return }
        let frames = Int(buffer.frameLength)
        guard frames > 0 else { return }

        var sum: Float = 0
        let samples = channels[0]
        for i in 0..<frames {
            let sample = samples[i]
            sum += sample * sample
        }
        let value = sqrt(sum / Float(frames))
        lock.lock()
        _rms = value
        lock.unlock()
    }
}

private final class SpeechSynthesizerBridge: NSObject, AVSpeechSynthesizerDelegate, @unchecked Sendable {
    private var continuation: CheckedContinuation<Void, Error>?

    func speak(_ utterance: AVSpeechUtterance, using synthesizer: AVSpeechSynthesizer) async throws {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
            continuation?.resume(returning: ())
            continuation = nil
        }

        try await withCheckedThrowingContinuation { (cont: CheckedContinuation<Void, Error>) in
            self.continuation = cont
            synthesizer.speak(utterance)
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        continuation?.resume(returning: ())
        continuation = nil
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        continuation?.resume(returning: ())
        continuation = nil
    }
}
