//
//  SearchPresenterTests.swift
//  Dictionary
//

import XCTest
@testable import Dictionary
@testable import DictionaryAPI

final class SearchPresenterTests: XCTestCase {
    
    var sut: SearchPresenter!
    var mockView: MockSearchView!
    var mockInteractor: MockSearchInteractor!
    var mockRouter: MockSearchRouter!
    
    override func setUp() {
        super.setUp()
        mockView = MockSearchView()
        mockInteractor = MockSearchInteractor()
        mockRouter = MockSearchRouter()
        sut = SearchPresenter(view: mockView, interactor: mockInteractor, router: mockRouter)
    }
    
    override func tearDown() {
        sut = nil
        mockView = nil
        mockInteractor = nil
        mockRouter = nil
        super.tearDown()
    }
    
    func testViewDidLoad_LoadsRecents() {
        mockInteractor.recentsToReturn = ["hello", "world"]
        
        sut.viewDidLoad()
        
        XCTAssertTrue(mockView.showRecentsCalled)
        XCTAssertEqual(mockView.recentsShown, ["hello", "world"])
    }
    
    func testDidTapSearch_WithEmptyText_ShowsAlert() {
        let emptyText = "   "
        
        sut.didTapSearch(text: emptyText)
        
        XCTAssertTrue(mockView.showEmptyAlertCalled)
        XCTAssertFalse(mockRouter.routeToDetailCalled)
    }
    
    func testDidTapSearch_WithValidText_SavesAndRoutes() {
        let word = "apple"
        
        sut.didTapSearch(text: word)
        
        XCTAssertTrue(mockInteractor.saveRecentCalled)
        XCTAssertEqual(mockInteractor.savedWord, word)
        XCTAssertTrue(mockRouter.routeToDetailCalled)
        XCTAssertEqual(mockRouter.routedWord, word)
    }
    
    func testDidSelectRecent_RoutesToDetail() {
        mockInteractor.recentsToReturn = ["test", "word"]
        sut.viewDidLoad()
        
        sut.didSelectRecent(at: 1)
        
        XCTAssertTrue(mockRouter.routeToDetailCalled)
        XCTAssertEqual(mockRouter.routedWord, "word")
    }
}
