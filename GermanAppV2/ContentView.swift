import SwiftUI
import Playgrounds

struct ContentView: View {
    let store: LexiconStore
    @Environment(SpeechServices.self) private var speech
    @Environment(ExampleSentenceStore.self) private var exampleSentences
    @State private var showHelloAlert = false
    @State private var dictatedText = ""
    @FocusState private var isDictationFocused: Bool

    var body: some View {
        VStack(spacing: 16) {
            Text("Hello, world!")

            lexiconStatus
            exampleSentenceStatus
            speechStatus

            TextField("Speech to text", text: $dictatedText, axis: .vertical)
                .textFieldStyle(.roundedBorder)
                .lineLimit(2...4)
                .focused($isDictationFocused)

            Button(speech.phase == .recording ? "Stop Recording" : "Record German") {
                isDictationFocused = false
                Task {
                    if speech.phase == .recording {
                        if let text = await speech.stopRecordingAndTranscribe() {
                            dictatedText = text
                        }
                    } else {
                        await speech.startRecording()
                    }
                }
            }
            .disabled(speech.isPreparing || speech.phase == .busy)

            NavigationLink("Vocabulary") {
                VocabularyListView(store: store)
            }

            NavigationLink("Numbers") {
                NumbersExerciseView()
            }

            Button("Say Hello") {
                isDictationFocused = false
                showHelloAlert = true
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .contentShape(Rectangle())
        .onTapGesture {
            isDictationFocused = false
        }
        .navigationTitle("Home")
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    isDictationFocused = false
                }
            }
        }
        .alert("Hello, world!", isPresented: $showHelloAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This is a hello-world alert.")
        }
    }

    @ViewBuilder
    private var lexiconStatus: some View {
        if let count = store.entryCount {
            Text("\(count) vocabulary entries loaded")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        } else {
            Text("Lexicon failed to load")
                .font(.subheadline)
                .foregroundStyle(.red)
        }
    }

    @ViewBuilder
    private var exampleSentenceStatus: some View {
        if let count = exampleSentences.sentenceCount {
            Text("\(count) example sentences loaded")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        } else {
            Text("Example sentences failed to load")
                .font(.subheadline)
                .foregroundStyle(.red)
        }
    }

    @ViewBuilder
    private var speechStatus: some View {
        switch speech.phase {
        case .preparing:
            Text("Preparing speech…")
                .font(.footnote)
                .foregroundStyle(.secondary)
        case .failed:
            Text(speech.lastError ?? "Speech failed")
                .font(.footnote)
                .foregroundStyle(.red)
        case .recording:
            Text("Recording…")
                .font(.footnote)
                .foregroundStyle(.secondary)
        case .busy:
            Text("Working…")
                .font(.footnote)
                .foregroundStyle(.secondary)
        case .ready, .idle:
            EmptyView()
        }
    }
}

#Preview {
    NavigationStack {
        ContentView(store: LexiconStore())
            .environment(SpeechServices())
            .environment(ExampleSentenceStore())
    }
}

#Playground {
    _ = 1 + 2
}
