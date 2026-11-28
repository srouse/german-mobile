import Foundation
import Observation

enum ExampleSentenceLoadState: Equatable {
    case loaded(ExampleSentenceDocument)
    case failed
}

@Observable
final class ExampleSentenceStore {
    private(set) var state: ExampleSentenceLoadState

    init(bundle: Bundle = .main) {
        self.state = Self.load(from: bundle)
    }

    /// Testing / tooling: build from an already-decoded document or a forced failure.
    init(state: ExampleSentenceLoadState) {
        self.state = state
    }

    var document: ExampleSentenceDocument? {
        if case .loaded(let document) = state {
            return document
        }
        return nil
    }

    var sentenceCount: Int? {
        document?.sentences.count
    }

    func sentences(withCategory category: String) -> [ExampleSentence] {
        document?.sentences(withCategory: category) ?? []
    }

    func sentences(forLexiconEntryId entryId: String) -> [ExampleSentence] {
        document?.sentences(forLexiconEntryId: entryId) ?? []
    }

    func sentences(forLexiconEntryId entryId: String, category: String) -> [ExampleSentence] {
        document?.sentences(forLexiconEntryId: entryId, category: category) ?? []
    }

    private static func load(from bundle: Bundle) -> ExampleSentenceLoadState {
        guard let url = bundle.url(forResource: "example-sentences", withExtension: "json") else {
            return .failed
        }

        do {
            let data = try Data(contentsOf: url)
            let document = try JSONDecoder().decode(ExampleSentenceDocument.self, from: data)
            guard document.schemaVersion == 1 else {
                return .failed
            }
            return .loaded(document)
        } catch {
            return .failed
        }
    }
}
