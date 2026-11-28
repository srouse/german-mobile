import Foundation
import Observation

enum LexiconLoadState: Equatable {
    case loaded(VocabularyDocument)
    case failed
}

@Observable
final class LexiconStore {
    private(set) var state: LexiconLoadState

    init(bundle: Bundle = .main) {
        self.state = Self.load(from: bundle)
    }

    var document: VocabularyDocument? {
        if case .loaded(let document) = state {
            return document
        }
        return nil
    }

    var entryCount: Int? {
        document?.entries.count
    }

    private static func load(from bundle: Bundle) -> LexiconLoadState {
        guard let url = bundle.url(forResource: "vocabulary", withExtension: "json") else {
            return .failed
        }

        do {
            let data = try Data(contentsOf: url)
            let document = try JSONDecoder().decode(VocabularyDocument.self, from: data)
            guard document.schemaVersion == 1 else {
                return .failed
            }
            return .loaded(document)
        } catch {
            return .failed
        }
    }
}
