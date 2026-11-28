import SwiftData
import SwiftUI

struct NumbersExerciseView: View {
    @Environment(SpeechServices.self) private var speech
    @Environment(NumbersProgressStore.self) private var progressStore
    @State private var session: NumbersExerciseSession?
    @State private var selectedDirection: NumberExerciseDirection = .englishToGerman

    /// Reserved height so reveal doesn’t jump prompt/actions.
    private let answerSlotMinHeight: CGFloat = 56
    private let primaryButtonMinHeight: CGFloat = 56

    var body: some View {
        let active = session
        let daily = progressStore.summary()
        let presenting = active?.phase == .presenting
        let scoring = active?.phase == .revealed
        let showAnswer = scoring || active?.phase == .finished

        VStack(alignment: .leading, spacing: 16) {
            Text("Numbers")
                .font(.title2.weight(.semibold))

            Picker("Mode", selection: $selectedDirection) {
                ForEach(NumberExerciseDirection.allCases) { direction in
                    Text(direction.title).tag(direction)
                }
            }
            .pickerStyle(.segmented)
            .disabled(active?.isActive == true)
            .onChange(of: selectedDirection) { _, newValue in
                session?.selectDirection(newValue)
            }

            Text(todaySummaryLine(daily))
                .font(.subheadline)
                .foregroundStyle(.secondary)

            if let active, active.phase != .idle {
                Text(active.progressLabel)
                    .font(.headline)

                cardContent(session: active, showAnswer: showAnswer)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)

                actionChrome(session: active, presenting: presenting, scoring: scoring)

                Text(active.statusMessage)
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .frame(minHeight: 44, alignment: .topLeading)
            } else {
                if let active, active.statusMessage.hasPrefix("Finished") {
                    Text(active.statusMessage)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
                Text("Sets of 10, mostly three-digit. Produce: say the German, then reveal. Recognize: listen, then reveal the number. Score yourself hit or miss.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                Button(active?.isActive == true ? "In set…" : "Start Set") {
                    startSet()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(active?.isActive == true || speech.isPreparing)

                if active?.isActive == true {
                    Button("Stop", role: .destructive) {
                        session?.stop()
                    }
                    .controlSize(.large)
                }
            }
            .padding(.top, 4)

            if case .failed(let message) = active?.phase {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Spacer(minLength: 0)
        }
        .padding()
        .navigationTitle("Numbers")
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onDisappear {
            session?.stop()
        }
    }

    @ViewBuilder
    private func cardContent(session: NumbersExerciseSession, showAnswer: Bool) -> some View {
        VStack(spacing: 16) {
            if session.direction.isProduceGerman {
                Text(session.currentPrompt.map(String.init) ?? "—")
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                    .frame(maxWidth: .infinity)
                    .accessibilityLabel("Number \(session.currentPrompt.map(String.init) ?? "")")

                answerSlot {
                    if showAnswer {
                        Text(session.germanPhrase ?? "—")
                            .font(.title.weight(.semibold))
                            .multilineTextAlignment(.center)
                    } else {
                        Text(" ")
                            .font(.title.weight(.semibold))
                            .accessibilityHidden(true)
                    }
                }
            } else {
                Text("Listen")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(.secondary)

                answerSlot {
                    if showAnswer {
                        Text(session.currentPrompt.map(String.init) ?? "—")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .minimumScaleFactor(0.5)
                            .lineLimit(1)
                    } else {
                        Text(" ")
                            .font(.system(size: 56, weight: .bold, design: .rounded))
                            .accessibilityHidden(true)
                    }
                }
            }
        }
    }

    private func answerSlot<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .frame(maxWidth: .infinity, minHeight: answerSlotMinHeight)
            .padding(.horizontal, 8)
    }

    @ViewBuilder
    private func actionChrome(
        session: NumbersExerciseSession,
        presenting: Bool,
        scoring: Bool
    ) -> some View {
        VStack(spacing: 14) {
            // Recognize: replay anytime on the card. Produce: only after reveal (answer audio).
            if (session.direction.isRecognizeGerman && (presenting || scoring))
                || (session.direction.isProduceGerman && scoring) {
                Button {
                    session.replay()
                } label: {
                    Label("Replay", systemImage: "speaker.wave.2.fill")
                        .frame(maxWidth: .infinity, minHeight: primaryButtonMinHeight)
                }
                .buttonStyle(.bordered)
                .controlSize(.large)
            }

            if presenting {
                Button {
                    session.reveal()
                } label: {
                    Text("Reveal")
                        .font(.headline)
                        .frame(maxWidth: .infinity, minHeight: primaryButtonMinHeight)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
            }

            if scoring {
                HStack(spacing: 16) {
                    Button {
                        session.markMiss()
                    } label: {
                        Text("Miss")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: primaryButtonMinHeight)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.large)
                    .tint(.orange)

                    Button {
                        session.markHit()
                    } label: {
                        Text("Hit")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: primaryButtonMinHeight)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .tint(.green)
                }
            }
        }
        // Keep action region tall enough that swapping Reveal ↔ Hit/Miss doesn’t jump the chrome much.
        .frame(minHeight: primaryButtonMinHeight * 2 + 28, alignment: .top)
    }

    private func startSet() {
        let runner: NumbersExerciseSession
        if let session {
            runner = session
        } else {
            let created = NumbersExerciseSession(speech: speech, progress: progressStore)
            session = created
            runner = created
        }
        runner.selectDirection(selectedDirection)
        runner.startSet()
    }

    private func todaySummaryLine(_ daily: NumbersDailySummary) -> String {
        var parts = [
            "Today: \(daily.setCount) sets",
            "\(daily.correctCount) right",
            "\(daily.incorrectCount) wrong"
        ]
        if let avg = daily.averageDurationSeconds {
            parts.append("avg \(Int(avg.rounded()))s")
        }
        return parts.joined(separator: " · ")
    }
}

#Preview {
    let container = NumbersProgressContainer.make()
    let progress = NumbersProgressStore(modelContext: container.mainContext)
    return NavigationStack {
        NumbersExerciseView()
            .environment(SpeechServices())
            .environment(progress)
            .modelContainer(container)
    }
}
