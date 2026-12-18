import Foundation

public nonisolated enum Search {
    public static func fold(_ text: String) -> String {
        text.lowercased()
            .replacing("ı", with: "i")
            .replacing("ə", with: "e")
            .folding(options: .diacriticInsensitive, locale: nil)
    }

    static func score(_ query: String, in terms: [String]) -> Int? {
        let query = fold(query).trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty, let name = terms.first else { return nil }

        let asked = query.split(separator: " ")
        let best = terms.dropFirst().compactMap { phrase(query, asked, $0) }.max().map { $0 - 150 }

        return [phrase(query, asked, name), initials(query, name), best, subsequence(query, name)].compactMap { $0 }.max()
    }

    private static func phrase(_ query: String, _ asked: [Substring], _ text: String) -> Int? {
        if text == query { return 1000 }
        if text.hasPrefix(query) { return 900 }

        let words = text.split(separator: " ")

        if starts(asked, words, inOrder: true) { return 800 - words.count }
        if starts(asked, words, inOrder: false) { return 760 - words.count }
        if text.contains(query) { return 500 }

        return nil
    }

    private static func starts(_ asked: [Substring], _ words: [Substring], inOrder: Bool) -> Bool {
        var free = words[...]

        for part in asked {
            guard let index = free.firstIndex(where: { $0.hasPrefix(part) }) else { return false }

            if inOrder {
                free = free[(index + 1)...]
            } else {
                free.remove(at: index)
            }
        }

        return true
    }

    private static func initials(_ query: String, _ name: String) -> Int? {
        let letters = String(name.split(separator: " ").compactMap(\.first))
        guard query.count > 1, letters.hasPrefix(query) else { return nil }

        return letters == query ? 880 : 840
    }

    private static func subsequence(_ query: String, _ name: String) -> Int? {
        guard query.count > 2 else { return nil }

        var rest = name[...]
        var first: String.Index?

        for character in query where character != " " {
            guard let index = rest.firstIndex(of: character) else { return nil }

            first = first ?? index
            rest = rest[name.index(after: index)...]
        }

        guard let first else { return nil }

        let spread = name.distance(from: first, to: rest.startIndex)

        return spread <= query.count * 2 ? 300 - spread : nil
    }
}

public extension Array {
    func matching(_ query: String, by terms: (Element) -> [String]) -> [Element] {
        enumerated()
            .compactMap { index, element in Search.score(query, in: terms(element)).map { (element, $0, index) } }
            .sorted { ($0.1, $1.2) > ($1.1, $0.2) }
            .map(\.0)
    }
}
