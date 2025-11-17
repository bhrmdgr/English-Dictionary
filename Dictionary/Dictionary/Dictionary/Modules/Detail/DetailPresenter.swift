//
//  DetailPresenter.swift
//  Dictionary
//

import Foundation
import DictionaryAPI
import UIKit

// MARK: - Protocols

protocol DetailPresenterInput: AnyObject {
    func viewDidLoad()
    func didTapChip(title: String)
    func didTapSynonym(word: String)
    func didTapToggleLearned()
    func didTapOpenLearned()
}


// MARK: - Presenter

final class DetailPresenter: DetailPresenterInput, DetailInteractorOutput {

    private weak var view: DetailViewProtocol?
    private let interactor: DetailInteractorInput
    private let router: DetailRouterProtocol
    private let store: LearnedStore

    private var word: String
    private var meanings: [Meaning] = []
    private var chips: [String] = ["All"]
    private var selectedChip = "All"

    init(view: DetailViewProtocol,
         interactor: DetailInteractorInput,
         router: DetailRouterProtocol,
         store: LearnedStore,
         word: String) {
        self.view = view
        self.interactor = interactor
        self.router = router
        self.store = store
        self.word = word
    }

    // MARK: - View lifecycle

    func viewDidLoad() {
        view?.setLoading(true)
        interactor.fetch(word: word)
    }

    // MARK: - Interactor Output

    func didLoad(meanings: [Meaning], word: String, phonetic: String?, audio: String?) {
        view?.setLoading(false)
        self.word = word
        self.meanings = meanings

        let set = Set(meanings.map { $0.partOfSpeech.capitalized })
        chips = ["All"] + Array(set).sorted()

        view?.showHeader(title: word, phonetic: phonetic, chips: chips, audio: audio)
        selectedChip = "All"
        view?.setSelectedChip(selectedChip)
        view?.setLearned(isSaved: store.contains(word))
        pushRows()
    }

    func didLoadSynonyms(_ words: [String]) {
        let filtered = words
            .filter { !$0.caseInsensitiveCompare(word).rawValue.isZero }
            .uniqued()
            .prefix(15)
        view?.showSynonyms(Array(filtered))
    }

    func didFail(_ error: Error) {
        view?.setLoading(false)
        view?.showError(error.localizedDescription)
    }

    // MARK: - User actions

    func didTapChip(title: String) {
        selectedChip = title
        view?.setSelectedChip(title)
        pushRows()
    }

    func didTapSynonym(word: String) {
        view?.setLoading(true)
        selectedChip = "All"
        view?.setSelectedChip(selectedChip)
        interactor.fetch(word: word)
    }

    func didTapToggleLearned() {
        if store.contains(word) {
            store.remove(word: word)
            view?.setLearned(isSaved: false)
        } else {
            store.add(word: word)
            view?.setLearned(isSaved: true)
        }
    }

    func didTapOpenLearned() {
        guard let vc = view as? UIViewController else { return }
        router.showLearnedList(from: vc)
    }

    // MARK: - Helpers

    private func pushRows() {
        let filtered = (selectedChip == "All")
            ? meanings
            : meanings.filter { $0.partOfSpeech.capitalized == selectedChip }

        var rows: [(Int, String, Definition)] = []
        var i = 1
        for m in filtered {
            for d in m.definitions {
                rows.append((i, m.partOfSpeech.capitalized, d))
                i += 1
            }
        }
        view?.showRows(rows)
    }
}


private extension Int { var isZero: Bool { self == 0 } }

private extension Array where Element: Hashable {
    func uniqued() -> [Element] {
        var set = Set<Element>()
        var result: [Element] = []
        for e in self where set.insert(e).inserted { result.append(e) }
        return result
    }
}
