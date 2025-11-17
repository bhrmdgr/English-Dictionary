//
//  SearchPresenter.swift
//  Dictionary
//

import Foundation


protocol SearchPresenterInput: AnyObject {
    func viewDidLoad()
    func didTapSearch(text: String?)
    func didSelectRecent(at index: Int)
    func didTapOpenLearned()               

}



final class SearchPresenter: SearchPresenterInput {
    
    
    private weak var view: SearchViewProtocol?
    private let interactor: SearchInteractorInput
    private let router: SearchRouterInput

    private var recents: [String] = []

    init(view: SearchViewProtocol, interactor: SearchInteractorInput, router: SearchRouterInput) {
        self.view = view
        self.interactor = interactor
        self.router = router
    }

    // MARK: - SearchPresenterInput
    func viewDidLoad() {
        recents = interactor.loadRecents()
        view?.showRecents(recents)
    }
    
    func didTapOpenLearned() {
        router.routeToLearnedList()

    }

    func didTapSearch(text: String?) {
        let query = (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else {
            view?.showEmptyAlert()
            return
        }
        view?.setLoading(true)
        interactor.saveRecent(query)
        recents = interactor.loadRecents()
        view?.showRecents(recents)
        view?.setLoading(false)
        router.routeToDetail(with: query)
    }

    func didSelectRecent(at index: Int) {
        guard recents.indices.contains(index) else { return }
        let word = recents[index]
        router.routeToDetail(with: word)
    }
}
