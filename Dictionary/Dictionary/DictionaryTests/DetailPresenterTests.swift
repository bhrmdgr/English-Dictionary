//
//  DetailPresenterTests.swift
//  Dictionary
//

import XCTest
@testable import Dictionary
@testable import DictionaryAPI

final class DetailPresenterTests: XCTestCase {
    
    var sut: DetailPresenter!
    var mockView: MockDetailView!
    var mockInteractor: MockDetailInteractor!
    var mockRouter: MockDetailRouter!
    var mockStore: MockLearnedStore!
    
    override func setUp() {
        super.setUp()
        mockView = MockDetailView()
        mockInteractor = MockDetailInteractor()
        mockRouter = MockDetailRouter()
        mockStore = MockLearnedStore()
        sut = DetailPresenter(
            view: mockView,
            interactor: mockInteractor,
            router: mockRouter,
            store: mockStore,
            word: "test"
        )
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    func testViewDidLoad_FetchesWord() {
        sut.viewDidLoad()
        
        XCTAssertTrue(mockView.setLoadingCalled)
        XCTAssertTrue(mockInteractor.fetchCalled)
    }
    
    func testDidLoad_ShowsHeaderAndRows() {
        let meanings = [
            Meaning(partOfSpeech: "noun", definitions: [
                Definition(definition: "A fruit", example: nil, synonyms: nil, antonyms: nil)
            ], synonyms: nil, antonyms: nil)
        ]
        
        sut.didLoad(meanings: meanings, word: "apple", phonetic: "/ˈæp.əl/", audio: nil)
        
        XCTAssertTrue(mockView.showHeaderCalled)
        XCTAssertTrue(mockView.showRowsCalled)
        XCTAssertEqual(mockView.headerTitle, "apple")
        XCTAssertEqual(mockView.headerPhonetic, "/ˈæp.əl/")
    }
    
    func testDidTapToggleLearned_AddsWord() {
        mockStore.wordsStored = []
        sut.didLoad(meanings: [], word: "test", phonetic: nil, audio: nil)
        
        sut.didTapToggleLearned()
        
        XCTAssertTrue(mockStore.addCalled)
        XCTAssertTrue(mockView.setLearnedCalled)
        XCTAssertTrue(mockView.learnedState!)
    }
    
    func testDidTapToggleLearned_RemovesWord() {
        mockStore.wordsStored = ["test"]
        sut.didLoad(meanings: [], word: "test", phonetic: nil, audio: nil)
        
        sut.didTapToggleLearned()
        
        XCTAssertTrue(mockStore.removeCalled)
        XCTAssertTrue(mockView.setLearnedCalled)
        XCTAssertFalse(mockView.learnedState!)
    }
    
    func testDidFail_ShowsError() {
        let error = NSError(domain: "test", code: 404)
        
        sut.didFail(error)
        
        XCTAssertTrue(mockView.showErrorCalled)
        XCTAssertTrue(mockView.setLoadingCalled)
    }
}
