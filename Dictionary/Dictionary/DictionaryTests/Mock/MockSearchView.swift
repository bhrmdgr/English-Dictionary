//
//  MockSearchView.swift
//  Dictionary
//

import UIKit
@testable import Dictionary
@testable import DictionaryAPI


class MockSearchView: SearchViewProtocol {
    var showRecentsCalled = false
    var showEmptyAlertCalled = false
    var setLoadingCalled = false
    var recentsShown: [String] = []
    
    func showRecents(_ items: [String]) {
        showRecentsCalled = true
        recentsShown = items
    }
    
    func showEmptyAlert() {
        showEmptyAlertCalled = true
    }
    
    func setLoading(_ loading: Bool) {
        setLoadingCalled = true
    }
}

class MockSearchInteractor: SearchInteractorInput {
    var recentsToReturn: [String] = []
    var saveRecentCalled = false
    var savedWord: String?
    
    func loadRecents() -> [String] {
        return recentsToReturn
    }
    
    func saveRecent(_ word: String) {
        saveRecentCalled = true
        savedWord = word
    }
}

class MockSearchRouter: SearchRouterInput {
    var routeToDetailCalled = false
    var routeToLearnedListCalled = false
    var routedWord: String?
    
    func routeToDetail(with word: String) {
        routeToDetailCalled = true
        routedWord = word
    }
    
    func routeToLearnedList() {
        routeToLearnedListCalled = true
    }
}

class MockDetailView: DetailViewProtocol {
    var showHeaderCalled = false
    var showRowsCalled = false
    var showSynonymsCalled = false
    var setLoadingCalled = false
    var showErrorCalled = false
    var setSelectedChipCalled = false
    var setLearnedCalled = false
    
    var headerTitle: String?
    var headerPhonetic: String?
    var learnedState: Bool?
    
    func showHeader(title: String, phonetic: String?, chips: [String], audio: String?) {
        showHeaderCalled = true
        headerTitle = title
        headerPhonetic = phonetic
    }
    
    func showRows(_ rows: [(Int, String, Definition)]) {
        showRowsCalled = true
    }
    
    func showSynonyms(_ words: [String]) {
        showSynonymsCalled = true
    }
    
    func setLoading(_ loading: Bool) {
        setLoadingCalled = true
    }
    
    func showError(_ message: String) {
        showErrorCalled = true
    }
    
    func setSelectedChip(_ title: String) {
        setSelectedChipCalled = true
    }
    
    func setLearned(isSaved: Bool) {
        setLearnedCalled = true
        learnedState = isSaved
    }
}

class MockDetailInteractor: DetailInteractorInput {
    var fetchCalled = false
    
    func fetch(word: String) {
        fetchCalled = true
    }
}

class MockDetailRouter: DetailRouterProtocol {
    var showLearnedListCalled = false
    
    func showLearnedList(from: UIViewController) {
        showLearnedListCalled = true
    }
}

class MockLearnedStore: LearnedStore {
    var wordsStored: [String] = []
    var addCalled = false
    var removeCalled = false
    
    func add(word: String) {
        addCalled = true
        wordsStored.append(word.lowercased())
    }
    
    func remove(word: String) {
        removeCalled = true
        wordsStored.removeAll { $0.caseInsensitiveCompare(word) == .orderedSame }
    }
    
    func all() -> [String] {
        return wordsStored
    }
    
    func contains(_ word: String) -> Bool {
        return wordsStored.contains { $0.caseInsensitiveCompare(word) == .orderedSame }
    }
}

class MockLearnedListView: UIViewController, LearnedListViewProtocol {
    var showWordsCalled = false
    var wordsShown: [LearnedListItem] = []
    
    func showWords(_ rows: [LearnedListItem]) {
        showWordsCalled = true
        wordsShown = rows
    }
}

class MockLearnedListInteractor: LearnedListInteractorInput {
    var loadCalled = false
    var deleteCalled = false
    var deletedWord: String?
    weak var output: LearnedListInteractorOutput?
    
    func load() {
        loadCalled = true
    }
    
    func delete(word: String) {
        deleteCalled = true
        deletedWord = word
    }
}

class MockLearnedListRouter: LearnedListRouterProtocol {
    var showDetailCalled = false
    var detailWord: String?
    
    func showDetail(from viewController: UIViewController, word: String) {
        showDetailCalled = true
        detailWord = word
    }
}
