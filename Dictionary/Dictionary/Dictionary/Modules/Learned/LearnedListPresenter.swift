//
//  LearnedListPresenter.swift
//  Dictionary
//

import Foundation
import UIKit



protocol LearnedListPresenterInput: AnyObject {
    func viewWillAppear()
    func didSelect(row: Int)
    func didDelete(row: Int)
}

final class LearnedListPresenter: LearnedListPresenterInput, LearnedListInteractorOutput {
    private weak var view: LearnedListViewProtocol?
    private let interactor: LearnedListInteractorInput
    private let router: LearnedListRouterProtocol
    private var rows: [LearnedListItem] = []

    init(view: LearnedListViewProtocol,
         interactor: LearnedListInteractorInput,
         router: LearnedListRouterProtocol) {
        self.view = view; self.interactor = interactor; self.router = router
    }

    func viewWillAppear() { interactor.load() }

    func didLoad(words: [String]) {
        rows = words.map { LearnedListItem(word: $0) }
        view?.showWords(rows)
    }

    func didSelect(row: Int) {
        guard row < rows.count, let vc = view as? UIViewController else { return }
        router.showDetail(from: vc, word: rows[row].word)
    }

    func didDelete(row: Int) {
        guard row < rows.count else { return }
        interactor.delete(word: rows[row].word)
    }
}
