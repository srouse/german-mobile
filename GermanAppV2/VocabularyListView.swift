import SwiftUI

struct VocabularyListView: View {
    let store: LexiconStore
    @Environment(SpeechServices.self) private var speech
    @State private var selectedTag = "All"
    @State private var speakError: String?

    private var tags: [String] {
        guard let document = store.document else { return [] }
        let unique = Set(document.entries.flatMap(\.tags))
        return ["All"] + unique.sorted()
    }

    private var filteredEntries: [VocabularyEntry] {
        guard let document = store.document else { return [] }
        if selectedTag == "All" {
            return document.entries
        }
        return document.entries.filter { $0.tags.contains(selectedTag) }
    }

    var body: some View {
        Group {
            switch store.state {
            case .failed:
                ContentUnavailableView(
                    "Lexicon unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: Text("The bundled vocabulary lexicon could not be loaded.")
                )
            case .loaded:
                listContent
            }
        }
        .navigationTitle("Vocabulary")
        .alert("Speech", isPresented: Binding(
            get: { speakError != nil },
            set: { if !$0 { speakError = nil } }
        )) {
            Button("OK", role: .cancel) { speakError = nil }
        } message: {
            Text(speakError ?? "")
        }
    }

    @ViewBuilder
    private var listContent: some View {
        VStack(spacing: 0) {
            Picker("Tag", selection: $selectedTag) {
                ForEach(tags, id: \.self) { tag in
                    Text(tag).tag(tag)
                }
            }
            .pickerStyle(.menu)
            .padding(.horizontal)
            .padding(.vertical, 8)

            if speech.isPreparing {
                Text("Preparing speech…")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
                    .padding(.bottom, 4)
            }

            if filteredEntries.isEmpty {
                ContentUnavailableView(
                    "No entries matched",
                    systemImage: "line.3.horizontal.decrease.circle",
                    description: Text("Nothing carries the selected tag.")
                )
            } else {
                List(filteredEntries) { entry in
                    HStack(alignment: .center, spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.german.display)
                                .font(.body)
                            Text(entry.english.prompt)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        Spacer(minLength: 8)

                        Button {
                            Task {
                                await speech.speak(text: entry.german.display)
                                if speech.phase == .failed {
                                    speakError = speech.lastError ?? "Could not speak."
                                }
                            }
                        } label: {
                            Image(systemName: "speaker.wave.2.fill")
                        }
                        .buttonStyle(.borderless)
                        .disabled(speech.isPreparing || speech.isBusy)
                        .accessibilityLabel("Speak \(entry.german.display)")
                    }
                    .padding(.vertical, 2)
                }
                .listStyle(.plain)
            }
        }
        .onChange(of: tags) { _, newTags in
            if !newTags.contains(selectedTag) {
                selectedTag = "All"
            }
        }
    }
}
