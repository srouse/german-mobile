import Foundation

struct VocabularyDocument: Codable, Equatable {
    var schemaVersion: Int
    var source: VocabularySource
    var entries: [VocabularyEntry]
}

struct VocabularySource: Codable, Equatable {
    var filename: String
    var noteCount: Int
}

struct VocabularyEntry: Codable, Identifiable, Equatable {
    var id: String
    var kind: String
    var pos: String
    var posSource: String
    var english: VocabularyEnglish
    var german: VocabularyGerman
    var formality: String?
    var topics: [String]
    var examples: [VocabularyExample]?
    var details: [VocabularyDetail]?
    var tags: [String]
    var noun: VocabularyNoun?
    var verb: VocabularyVerb?
    var preposition: VocabularyPreposition?
    var conjunction: VocabularyConjunction?
    var paradigm: VocabularyParadigm?
}

struct VocabularyEnglish: Codable, Equatable {
    var prompt: String
    var glosses: [String]
}

struct VocabularyGerman: Codable, Equatable {
    var display: String
}

struct VocabularyExample: Codable, Equatable {
    var de: String?
    var en: String?
}

struct VocabularyDetail: Codable, Equatable {
    var label: String
    var value: String
}

struct VocabularyNoun: Codable, Equatable {
    var gender: String?
    var article: String?
    var lemma: String?
    var plural: String?
    var usage: String?
}

struct VocabularyVerb: Codable, Equatable {
    var verbClass: String?
    var present: [String]?
    var pastPerfect: String?
    var auxiliary: String?
    var participle: String?
    var prefix: String?
}

struct VocabularyPreposition: Codable, Equatable {
    var objectCase: String?
    var directionExample: VocabularyExample?
}

struct VocabularyConjunction: Codable, Equatable {
    var wordOrder: String?
}

struct VocabularyParadigm: Codable, Equatable {
    var `case`: String?
    var rows: [VocabularyParadigmRow]?
}

struct VocabularyParadigmRow: Codable, Equatable {
    var label: String
    var forms: [String]
}
