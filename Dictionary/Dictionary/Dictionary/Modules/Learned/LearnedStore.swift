//
//  LearnedStore.swift
//  Dictionary
//


import Foundation

protocol LearnedStore {
    func add(word: String)
    func remove(word: String)
    func all() -> [String]
    func contains(_ word: String) -> Bool
}


final class UserDefaultsLearnedStore: LearnedStore {
    private let key = "learned_words"
    private let ud = UserDefaults.standard

    func add(word: String) {
        var set = Set(all().map { $0.lowercased() })
        set.insert(word.lowercased())
        ud.set(Array(set), forKey: key)
    }
    func remove(word: String) {
        var set = Set(all().map { $0.lowercased() })
        set.remove(word.lowercased())
        ud.set(Array(set), forKey: key)
    }
    func all() -> [String] { (ud.array(forKey: key) as? [String]) ?? [] }
    func contains(_ word: String) -> Bool {
        all().contains { $0.caseInsensitiveCompare(word) == .orderedSame }
    }
}
