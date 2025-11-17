//
//  LearnedListPresenterTests.swift
//  Dictionary
//

import XCTest
@testable import Dictionary
@testable import DictionaryAPI

final class LearnedListPresenterTests: XCTestCase {
    
    var sut: LearnedListPresenter!
    var mockView: MockLearnedListView!
    var mockInteractor: MockLearnedListInteractor!
    var mockRouter: MockLearnedListRouter!
    
    override func setUp() {
        super.setUp()
        mockView = MockLearnedListView()
        mockInteractor = MockLearnedListInteractor()
        mockRouter = MockLearnedListRouter()
        sut = LearnedListPresenter(view: mockView, interactor: mockInteractor, router: mockRouter)
    }
    
    override func tearDown() {
        sut = nil
        super.tearDown()
    }
    
    func testViewWillAppear_LoadsWords() {
        sut.viewWillAppear()
        
        XCTAssertTrue(mockInteractor.loadCalled)
    }
    
    func testDidLoad_ShowsWords() {
        let words = ["apple", "banana", "cherry"]
        
        sut.didLoad(words: words)
        
        XCTAssertTrue(mockView.showWordsCalled)
        XCTAssertEqual(mockView.wordsShown.count, 3)
        XCTAssertEqual(mockView.wordsShown[0].word, "apple")
    }
    
    func testDidSelect_RoutesToDetail() {
        sut.didLoad(words: ["test"])
        
        sut.didSelect(row: 0)
        
        XCTAssertTrue(mockRouter.showDetailCalled)
        XCTAssertEqual(mockRouter.detailWord, "test")
    }
    
    func testDidDelete_DeletesWord() {
        sut.didLoad(words: ["apple", "banana"])
        
        sut.didDelete(row: 0)
        
        XCTAssertTrue(mockInteractor.deleteCalled)
        XCTAssertEqual(mockInteractor.deletedWord, "apple")
    }
}
