//
//  SearchInteractorTests.swift
//  Dictionary
//


import XCTest
@testable import Dictionary
@testable import DictionaryAPI

final class SearchInteractorTests: XCTestCase {
    
    var sut: SearchInteractor!
    
    override func setUp() {
        super.setUp()
        sut = SearchInteractor()
        UserDefaults.standard.removeObject(forKey: "recentSearches")
    }
    
    override func tearDown() {
        sut = nil
        UserDefaults.standard.removeObject(forKey: "recentSearches")
        super.tearDown()
    }
    
    func testSaveRecent_AddsNewWord() {
        let word = "apple"
        
        sut.saveRecent(word)
        let recents = sut.loadRecents()
        
        XCTAssertEqual(recents.count, 1)
        XCTAssertEqual(recents.first, word)
    }
    
    func testSaveRecent_RemovesDuplicates() {
        sut.saveRecent("apple")
        sut.saveRecent("banana")
        
        sut.saveRecent("apple")
        let recents = sut.loadRecents()
        
        XCTAssertEqual(recents.count, 2)
        XCTAssertEqual(recents.first, "apple")
    }
    
    func testSaveRecent_LimitsToMaxCount() {
        let words = ["one", "two", "three", "four", "five", "six"]
        
        words.forEach { sut.saveRecent($0) }
        let recents = sut.loadRecents()
        
        XCTAssertEqual(recents.count, 5)
        XCTAssertFalse(recents.contains("one"))
    }
    
    func testSaveRecent_IgnoresEmptyString() {
        let emptyWord = "   "
        
        sut.saveRecent(emptyWord)
        let recents = sut.loadRecents()
        
        XCTAssertEqual(recents.count, 0)
    }
}
