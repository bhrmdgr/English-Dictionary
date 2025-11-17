//
//  DictionaryUITests.swift
//


import XCTest

final class DictionaryUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["UI-Testing"]
        app.launch()
    }
    
    override func tearDown() {
        app = nil
        super.tearDown()
    }
    
    func test1_SearchWord_ShowsDetailPage() {
        let searchField = app.textFields["Search"]
        XCTAssertTrue(searchField.exists, "Search field bulunamadı")
        
        searchField.tap()
        searchField.typeText("apple")
        
        let searchButton = app.buttons["searchButton"]
        XCTAssertTrue(searchButton.exists, "Search button bulunamadı")
        searchButton.tap()
        
        let titleLabel = app.staticTexts["apple"]
        let exists = titleLabel.waitForExistence(timeout: 5)
        XCTAssertTrue(exists, "Detail sayfası 'apple' başlığını gösteremiyor")
        
        let tableView = app.tables.firstMatch
        XCTAssertTrue(tableView.exists, "Definitions tablosu bulunamadı")
        XCTAssertGreaterThan(tableView.cells.count, 0, "En az bir definition olmalı")
    }
    
    func test2_SearchWord_AppearsInRecents() {
        let searchField = app.textFields["Search"]
        searchField.tap()
        searchField.typeText("hello")
        
        let searchButton = app.buttons["searchButton"]
        searchButton.tap()
        
        _ = app.staticTexts["hello"].waitForExistence(timeout: 5)
        
        app.navigationBars.buttons.element(boundBy: 0).tap()
        
        let recentCell = app.tables.cells.staticTexts["hello"]
        XCTAssertTrue(recentCell.exists, "'hello' recent listesinde görünmüyor")
    }
    
    func test3_SearchWithEmptyText_ShowsAlert() {
        let searchField = app.textFields["Search"]
        XCTAssertTrue(searchField.exists, "Search field bulunamadı")
        
        let searchButton = app.buttons["searchButton"]
        searchButton.tap()
        
        let alert = app.alerts["Warning"]
        let exists = alert.waitForExistence(timeout: 2)
        XCTAssertTrue(exists, "Warning alert görünmedi")
        
        let alertMessage = alert.staticTexts["Please enter a word."]
        XCTAssertTrue(alertMessage.exists, "Alert mesajı doğru değil")
        
        alert.buttons["OK"].tap()
        XCTAssertFalse(alert.exists, "Alert kapatılamadı")
    }
    
    func test4_AddWordToLearned_AppearsInLearnedList() {
        let searchField = app.textFields["Search"]
        searchField.tap()
        searchField.typeText("book")
        
        let searchButton = app.buttons["searchButton"]
        searchButton.tap()
        
        let titleExists = app.staticTexts["book"].waitForExistence(timeout: 5)
        XCTAssertTrue(titleExists, "Detail sayfası yüklenemedi")
        
        let learnedToggle = app.buttons["learnedToggle"]
        XCTAssertTrue(learnedToggle.exists, "Learned toggle button bulunamadı")
        learnedToggle.tap()
        
        Thread.sleep(forTimeInterval: 0.5)
        
        let learnedListButton = app.buttons["learnedListButton"]
        XCTAssertTrue(learnedListButton.exists, "Learned list button bulunamadı")
        learnedListButton.tap()
        
        let learnedTitle = app.navigationBars["Learned List"]
        XCTAssertTrue(learnedTitle.waitForExistence(timeout: 2), "Öğrendim sayfasına gidilemedi")
        
        let learnedCell = app.tables.cells.staticTexts["book"]
        XCTAssertTrue(learnedCell.exists, "'book' kelimesi öğrendim listesinde görünmüyor")
        
        let cell = app.tables.cells.containing(.staticText, identifier: "book").firstMatch
        if cell.exists {
            cell.swipeLeft()
            let deleteButton = app.buttons["Sil"]
            if deleteButton.waitForExistence(timeout: 1) {
                deleteButton.tap()
            }
        }
    }
}
