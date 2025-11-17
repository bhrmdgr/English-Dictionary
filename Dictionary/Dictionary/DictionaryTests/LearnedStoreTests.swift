//
//  LearnedStoreTests.swift
//  Dictionary
//

import XCTest
@testable import Dictionary
@testable import DictionaryAPI

final class LearnedStoreTests: XCTestCase {
    
    var sut: UserDefaultsLearnedStore!
    
    override func setUp() {
        super.setUp()
        sut = UserDefaultsLearnedStore()
        UserDefaults.standard.removeObject(forKey: "learned_words")
    }
    
    override func tearDown() {
        sut = nil
        UserDefaults.standard.removeObject(forKey: "learned_words")
        super.tearDown()
    }
    
    func testAdd_AddsWord() {
        sut.add(word: "apple")
        
        XCTAssertTrue(sut.contains("apple"))
        XCTAssertEqual(sut.all().count, 1)
    }
    
    func testAdd_IgnoresDuplicates() {
        sut.add(word: "apple")
        sut.add(word: "Apple")
        
        XCTAssertEqual(sut.all().count, 1)
    }
    
    func testRemove_RemovesWord() {
        sut.add(word: "apple")
        
        sut.remove(word: "apple")
        
        XCTAssertFalse(sut.contains("apple"))
        XCTAssertEqual(sut.all().count, 0)
    }
    
    func testContains_CaseInsensitive() {
        sut.add(word: "Apple")
        
        XCTAssertTrue(sut.contains("apple"))
        XCTAssertTrue(sut.contains("APPLE"))
        XCTAssertTrue(sut.contains("ApPlE"))
    }
}
