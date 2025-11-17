//
//  LearnedListInteractor.swift
//  Dictionary
//

import Foundation


protocol LearnedListInteractorInput: AnyObject {
    func load()
    func delete(word: String)
}
protocol LearnedListInteractorOutput: AnyObject {
    func didLoad(words: [String])
}

final class LearnedListInteractor: LearnedListInteractorInput {
    weak var output: LearnedListInteractorOutput?
    private let store: LearnedStore
    init(store: LearnedStore) { self.store = store }

    func load()  { output?.didLoad(words: store.all().sorted()) }
    func delete(word: String) { store.remove(word: word); load() }
}
