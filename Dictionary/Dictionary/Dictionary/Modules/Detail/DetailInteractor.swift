//
//  DetailInteractor.swift
//  Dictionary
//

import Foundation
import DictionaryAPI

protocol DetailInteractorInput: AnyObject {
    func fetch(word: String)
}
protocol DetailInteractorOutput: AnyObject {
    func didLoad(meanings: [Meaning], word: String, phonetic: String?, audio: String?)
    func didLoadSynonyms(_ words: [String])
    func didFail(_ error: Error)
}

final class DetailInteractor: DetailInteractorInput {

    weak var output: DetailInteractorOutput?

    private let searchService: SearchServiceProtocol
    private let synonymsService: SynonymsServiceProtocol
    private let dispatchToMain: (@escaping () -> Void) -> Void

    private var generation: UInt64 = 0
    private let lock = NSLock()

    init(searchService: SearchServiceProtocol = SearchService(),
         synonymsService: SynonymsServiceProtocol = SynonymsService(),
         dispatchToMain: @escaping (@escaping () -> Void) -> Void = { block in
             DispatchQueue.main.async(execute: block)
         }) {
        self.searchService = searchService
        self.synonymsService = synonymsService
        self.dispatchToMain = dispatchToMain
    }

    func fetch(word: String) {
        let currentGen: UInt64 = {
            lock.lock(); defer { lock.unlock() }
            generation &+= 1
            return generation
        }()

        searchService.searchEntries(word: word) { [weak self] result in
            guard let self else { return }
            guard self.isCurrent(gen: currentGen) else { return }

            switch result {
            case .failure(let err):
                self.dispatchToMain { [weak self] in
                    guard let self, self.isCurrent(gen: currentGen) else { return }
                    self.output?.didFail(err)
                }

            case .success(let entries):
                let (meanings, phonetic, audio) = Self.map(entries: entries)
                self.dispatchToMain { [weak self] in
                    guard let self, self.isCurrent(gen: currentGen) else { return }
                    self.output?.didLoad(meanings: meanings,
                                         word: word,
                                         phonetic: phonetic,
                                         audio: audio)
                }

                let base = word.lowercased()
                self.synonymsService.synonymsRaw(of: base, max: 20) { [weak self] synRes in
                    guard let self else { return }
                    guard self.isCurrent(gen: currentGen) else { return }

                    let words: [String]
                    switch synRes {
                    case .failure:
                        words = []
                    case .success(let raw):
                        var uniques = LinkedHashSet<String>()
                        for w in raw.map(\.word) {
                            let t = w.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
                            if t.isEmpty || t == base { continue }
                            uniques.insert(t)
                        }
                        words = Array(uniques.prefix(5))
                    }

                    self.dispatchToMain { [weak self] in
                        guard let self, self.isCurrent(gen: currentGen) else { return }
                        self.output?.didLoadSynonyms(words)
                    }
                }
            }
        }
    }

    private func isCurrent(gen: UInt64) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return gen == generation
    }

    private struct LinkedHashSet<Element: Hashable>: Sequence {
        private var set = Set<Element>()
        private var order: [Element] = []
        mutating func insert(_ e: Element) {
            if set.insert(e).inserted { order.append(e) }
        }
        func prefix(_ n: Int) -> ArraySlice<Element> { order.prefix(n) }
        func makeIterator() -> IndexingIterator<[Element]> { order.makeIterator() }
    }

    private static func map(entries: [SearchEntry]) -> ([Meaning], String?, String?) {
        let meanings = entries.first?.meanings ?? []
        let phonetic = entries.first?.phonetic ?? entries.first?.phonetics?.first(where: { $0.text != nil })?.text
        let audioRaw = entries.first?.phonetics?.first(where: { ($0.audio ?? "").isEmpty == false })?.audio
        let audio = normalizeAudio(audioRaw)
        return (meanings, phonetic, audio)
    }

    private static func normalizeAudio(_ s: String?) -> String? {
        guard let t = s?.trimmingCharacters(in: .whitespacesAndNewlines), !t.isEmpty else { return nil }
        if t.hasPrefix("//") { return "https:" + t }
        return t
    }
}
