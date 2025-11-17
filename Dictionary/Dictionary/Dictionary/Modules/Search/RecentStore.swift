//
//  RecentStore.swift
//  Dictionary

import Foundation


protocol RecentsStoreType {
    func load() -> [RecentItem]
    func add(_ word: String)
    func clear()
}

final class RecentsStore: RecentsStoreType {
    private let key = "search.recents.words"
    private let maxCount = 5
    private let ud: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.ud = userDefaults
    }

    func load() -> [RecentItem] {
        let array = ud.stringArray(forKey: key) ?? []
        return array.map { RecentItem(word: $0) }
    }

    func add(_ word: String) {
        let trimmed = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var array = ud.stringArray(forKey: key) ?? []
        array.removeAll { $0.caseInsensitiveCompare(trimmed) == .orderedSame }
        array.append(trimmed)
        if array.count > maxCount { array = Array(array.suffix(maxCount)) }
        ud.set(array, forKey: key)
    }

    func clear() {
        ud.removeObject(forKey: key)
    }
}
