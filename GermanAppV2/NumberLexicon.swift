import Foundation

enum NumberAnswerLanguage: String, Codable, CaseIterable {
    case english
    case german
}

enum NumberExerciseDirection: String, Codable, CaseIterable, Identifiable {
    case englishToGerman
    case germanToEnglish

    var id: String { rawValue }

    var title: String {
        switch self {
        case .englishToGerman: return "Produce German"
        case .germanToEnglish: return "Recognize German"
        }
    }

    var isProduceGerman: Bool { self == .englishToGerman }
    var isRecognizeGerman: Bool { self == .germanToEnglish }

    var promptLanguage: NumberAnswerLanguage {
        switch self {
        case .englishToGerman: return .english
        case .germanToEnglish: return .german
        }
    }

    var answerLanguage: NumberAnswerLanguage {
        switch self {
        case .englishToGerman: return .german
        case .germanToEnglish: return .english
        }
    }

    var promptLocale: Locale {
        switch self {
        case .englishToGerman: return Locale(identifier: "en-US")
        case .germanToEnglish: return Locale(identifier: "de-DE")
        }
    }

    var answerLocale: Locale {
        switch self {
        case .englishToGerman: return Locale(identifier: "de-DE")
        case .germanToEnglish: return Locale(identifier: "en-US")
        }
    }
}

struct NumberLexicon {
    static let range = 0...999

    private static let englishOnes = [
        "zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine",
        "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen",
        "seventeen", "eighteen", "nineteen"
    ]

    private static let englishTens = [
        "", "", "twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety"
    ]

    private static let germanOnes = [
        "null", "eins", "zwei", "drei", "vier", "fünf", "sechs", "sieben", "acht", "neun",
        "zehn", "elf", "zwölf", "dreizehn", "vierzehn", "fünfzehn", "sechzehn",
        "siebzehn", "achtzehn", "neunzehn"
    ]

    private static let germanTens = [
        "", "", "zwanzig", "dreißig", "vierzig", "fünfzig", "sechzig", "siebzig", "achtzig", "neunzig"
    ]

    private static let germanHundreds = [
        "", "hundert", "zweihundert", "dreihundert", "vierhundert", "fünfhundert",
        "sechshundert", "siebenhundert", "achthundert", "neunhundert"
    ]

    private static let englishLookup: [String: Int] = buildLookup(language: .english)
    private static let germanLookup: [String: Int] = buildLookup(language: .german)

    static func englishPhrase(for value: Int) -> String? {
        guard range.contains(value) else { return nil }
        if value < 20 { return englishOnes[value] }
        if value < 100 {
            let tens = value / 10
            let ones = value % 10
            if ones == 0 { return englishTens[tens] }
            return "\(englishTens[tens])-\(englishOnes[ones])"
        }

        let hundreds = value / 100
        let rest = value % 100
        let hundredWord = hundreds == 1 ? "one hundred" : "\(englishOnes[hundreds]) hundred"
        guard rest > 0, let restPhrase = englishPhrase(for: rest) else {
            return hundredWord
        }
        return "\(hundredWord) \(restPhrase)"
    }

    static func germanPhrase(for value: Int) -> String? {
        guard range.contains(value) else { return nil }
        if value < 20 { return germanOnes[value] }
        if value < 100 {
            let tens = value / 10
            let ones = value % 10
            if ones == 0 { return germanTens[tens] }
            let onesWord = ones == 1 ? "ein" : germanOnes[ones]
            return "\(onesWord)und\(germanTens[tens])"
        }

        let hundreds = value / 100
        let rest = value % 100
        let hundredWord = germanHundreds[hundreds]
        guard rest > 0, let restPhrase = germanPhrase(for: rest) else {
            return hundredWord
        }
        // 101 → hunderteins (not hundert eins); keep compound glued for TTS clarity.
        return "\(hundredWord)\(restPhrase)"
    }

    static func phrase(for value: Int, language: NumberAnswerLanguage) -> String? {
        switch language {
        case .english: return englishPhrase(for: value)
        case .german: return germanPhrase(for: value)
        }
    }

    static func acceptedForms(for value: Int, language: NumberAnswerLanguage) -> Set<String> {
        guard range.contains(value) else { return [] }
        return Set(forms(for: value, language: language))
    }

    private static func forms(for value: Int, language: NumberAnswerLanguage) -> [String] {
        var forms: [String] = [String(value), NumberAnswerNormalizer.compact(String(value))]

        switch language {
        case .english:
            if let phrase = englishPhrase(for: value) {
                forms.append(NumberAnswerNormalizer.compact(phrase))
                forms.append(NumberAnswerNormalizer.compact(phrase.replacingOccurrences(of: "-", with: " ")))
                if value >= 100, value % 100 != 0 {
                    forms.append(NumberAnswerNormalizer.compact(phrase.replacingOccurrences(of: " hundred ", with: " hundred and ")))
                }
            }
            if value == 100 {
                forms.append(contentsOf: ["ahundred", "hundred", "onehundred"].map(NumberAnswerNormalizer.compact))
            }
            if value == 0 {
                forms.append(contentsOf: ["oh", "nought"].map(NumberAnswerNormalizer.compact))
            }
        case .german:
            if let phrase = germanPhrase(for: value) {
                forms.append(NumberAnswerNormalizer.compact(phrase))
                forms.append(NumberAnswerNormalizer.compact(phrase.replacingOccurrences(of: "ß", with: "ss")))
            }
            if value >= 100 {
                let hundreds = value / 100
                let rest = value % 100
                if hundreds == 1 {
                    forms.append(NumberAnswerNormalizer.compact("einhundert"))
                    if rest > 0, let restPhrase = germanPhrase(for: rest) {
                        forms.append(NumberAnswerNormalizer.compact("einhundert\(restPhrase)"))
                        forms.append(NumberAnswerNormalizer.compact("ein hundert \(restPhrase)"))
                    }
                }
            }
            if value == 1 {
                forms.append(NumberAnswerNormalizer.compact("ein"))
            }
        }

        return forms
    }

    private static func buildLookup(language: NumberAnswerLanguage) -> [String: Int] {
        var map: [String: Int] = [:]
        for value in range {
            for form in forms(for: value, language: language) {
                map[form] = value
            }
        }
        return map
    }

    static func lookup(_ compacted: String, language: NumberAnswerLanguage) -> Int? {
        switch language {
        case .english: return englishLookup[compacted]
        case .german: return germanLookup[compacted]
        }
    }
}

enum NumberAnswerNormalizer {
    static func compact(_ raw: String) -> String {
        let lowered = raw.lowercased()
        let scalars = lowered.unicodeScalars.map { scalar -> Character in
            if CharacterSet.alphanumerics.contains(scalar) {
                return Character(scalar)
            }
            return Character(" ")
        }
        return String(scalars)
            .split(whereSeparator: \.isWhitespace)
            .joined()
    }

    static func parseInt(_ raw: String, language: NumberAnswerLanguage) -> Int? {
        let key = compact(raw)
        guard !key.isEmpty else { return nil }

        if let direct = Int(key), NumberLexicon.range.contains(direct) {
            return direct
        }

        let digitsOnly = key.filter(\.isNumber)
        if !digitsOnly.isEmpty, digitsOnly.count == key.count,
           let value = Int(digitsOnly), NumberLexicon.range.contains(value) {
            return value
        }

        return NumberLexicon.lookup(key, language: language)
    }

    static func isCorrect(heard: String, expected: Int, language: NumberAnswerLanguage) -> Bool {
        guard NumberLexicon.range.contains(expected) else { return false }
        return parseInt(heard, language: language) == expected
    }
}

enum NumberPromptPicker {
    /// Practice pool excludes trivial single digits (0–9); sets skew heavily to three-digit values.
    private static let practiceRange = 10...999

    /// Builds a set skewed toward three-digit numbers (at least 7 of 10 from 100–999; none from 0–9).
    static func makeSet(size: Int = 10, avoiding recent: Set<Int> = []) -> [Int] {
        precondition(size > 0)

        let threeDigitCount = min(size, max(7, Int((Double(size) * 0.8).rounded())))
        let twoDigitCount = max(0, size - threeDigitCount)

        let bands: [(ClosedRange<Int>, Int)] = [
            (21...99, twoDigitCount),
            (100...999, threeDigitCount)
        ]

        var chosen: [Int] = []
        var used = recent

        for (band, count) in bands where count > 0 {
            let picks = pick(count: count, from: band, excluding: used)
            chosen.append(contentsOf: picks)
            used.formUnion(picks)
        }

        // Top up if bands couldn't fill (e.g. huge avoid set) or size differs.
        if chosen.count < size {
            let filler = pick(count: size - chosen.count, from: practiceRange, excluding: used)
            chosen.append(contentsOf: filler)
            used.formUnion(filler)
        }

        if chosen.count > size {
            chosen = Array(chosen.shuffled().prefix(size))
        } else {
            chosen.shuffle()
        }

        // Final uniqueness guard — never introduce 0–9.
        var unique: [Int] = []
        var seen = Set<Int>()
        for value in chosen where practiceRange.contains(value) && seen.insert(value).inserted {
            unique.append(value)
        }
        while unique.count < size {
            let pool = Array(practiceRange).filter { !seen.contains($0) }
            guard let next = pool.randomElement() else { break }
            seen.insert(next)
            unique.append(next)
        }
        return unique.shuffled()
    }

    private static func pick(count: Int, from range: ClosedRange<Int>, excluding: Set<Int>) -> [Int] {
        var pool = Array(range).filter { !excluding.contains($0) }
        if pool.isEmpty {
            pool = Array(range)
        }
        pool.shuffle()
        return Array(pool.prefix(count))
    }
}
