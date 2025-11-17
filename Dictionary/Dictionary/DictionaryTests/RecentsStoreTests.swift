//
//  RecentsStoreTests.swift
//  Dictionary
//

import XCTest
@testable import Dictionary
@testable import DictionaryAPI

final class RecentsStoreTests: XCTestCase {
    
    var sut: RecentsStore!
    
    override func setUp() {
        super.setUp()
        sut = RecentsStore()
        UserDefaults.standard.removeObject(forKey: "search.recents.words")
    }
    
    override func tearDown() {
        sut = nil
        UserDefaults.standard.removeObject(forKey: "search.recents.words")
        super.tearDown()
    }
    
    func testAdd_AddsWord() {
        sut.add("hello")
        let items = sut.load()
        
        XCTAssertEqual(items.count, 1)
        XCTAssertEqual(items.first?.word, "hello")
    }
    
    func testAdd_MovesExistingWordToEnd() {
        sut.add("first")
        sut.add("second")
        
        sut.add("first")
        let items = sut.load()
        
        XCTAssertEqual(items.count, 2)
        XCTAssertEqual(items.last?.word, "first")
    }
    
    func testAdd_LimitsToMaxCount() {
        for i in 1...10 {
            sut.add("word\(i)")
        }
        
        let items = sut.load()
        
        XCTAssertEqual(items.count, 5)
    }
    
    func testClear_RemovesAllWords() {
        sut.add("word1")
        sut.add("word2")
        
        sut.clear()
        let items = sut.load()
        
        XCTAssertEqual(items.count, 0)
    }
}
