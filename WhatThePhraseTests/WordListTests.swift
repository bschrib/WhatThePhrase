import XCTest
@testable import WhatThePhrase

final class WordListTests: XCTestCase {
    func testEveryRegularCategoryHasWords() {
        let manager = RequestManager.shared
        manager.setKidsMode(false)
        let lists = manager.loadLocalWordlists()
        for category in manager.categories {
            XCTAssertFalse(lists[category, default: []].isEmpty, category)
        }
    }
}
