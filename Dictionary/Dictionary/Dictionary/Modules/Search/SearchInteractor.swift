//
//  SearchInteractor.swift
//  Dictionary
//
import Foundation

// MARK: - Protocols
protocol SearchInteractorInput: AnyObject {
    func loadRecents() -> [String]
    func saveRecent(_ word: String)
}

final class SearchInteractor: SearchInteractorInput {
    private let key = "recentSearches"
    private let maxCount = 5
    private let ud = UserDefaults.standard

    func loadRecents() -> [String] {
        (ud.stringArray(forKey: key) ?? []).reversed()
    }

    func saveRecent(_ word: String) {
        let trimmed = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        var array = ud.stringArray(forKey: key) ?? []
        if let i = array.firstIndex(where: { $0.caseInsensitiveCompare(trimmed) == .orderedSame }) {
            array.remove(at: i)
        }
        array.append(trimmed)
        if array.count > maxCount { array.removeFirst(array.count - maxCount) }
        ud.set(array, forKey: key)
    }
}
