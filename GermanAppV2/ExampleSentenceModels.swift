import Foundation

struct ExampleSentenceDocument: Codable, Equatable {
    var schemaVersion: Int
    var sentences: [ExampleSentence]
}

struct ExampleSentence: Codable, Equatable, Identifiable {
    var id: String
    var de: String
    var en: String
    var categories: [String]
    var lexiconEntryIds: [String]
}

extension ExampleSentenceDocument {
    func sentences(withCategory category: String) -> [ExampleSentence] {
        sentences.filter { $0.categories.contains(category) }
    }

    func sentences(forLexiconEntryId entryId: String) -> [ExampleSentence] {
        sentences.filter { $0.lexiconEntryIds.contains(entryId) }
    }

    func sentences(forLexiconEntryId entryId: String, category: String) -> [ExampleSentence] {
        sentences.filter {
            $0.lexiconEntryIds.contains(entryId) && $0.categories.contains(category)
        }
    }
}
