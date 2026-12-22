import XCTest
@testable import WhatThePhrase

final class KidsAlcoholFilterTests: XCTestCase {
    private let manager = RequestManager.shared
    private let alcohol: Set<String> = ["beer", "wine", "rum", "whiskey"]

    override func tearDown() {
        manager.setKidsMode(false)
        manager.setKidsDifficulty(.medium)
        super.tearDown()
    }

    func testKidsCategoriesHaveNoAlcoholOnAnyDifficulty() {
        manager.setKidsMode(true)
        for difficulty in KidsDifficulty.allCases {
            manager.setKidsDifficulty(difficulty)
            let lists = manager.loadLocalWordlists()
            for category in manager.categories {
                let words = Set(lists[category, default: []].map { $0.lowercased() })
                XCTAssertFalse(words.isEmpty, "\(difficulty) \(category)")
                XCTAssertTrue(words.isDisjoint(with: alcohol), "\(difficulty) \(category)")
            }
        }
    }

    func testRemovalIgnoresLetterCase() {
        let lists = RequestManager.removingAlcohol(from: ["Food": ["BEER", "Wine", "rUm", "Whiskey", "root beer", "drum"]])
        XCTAssertEqual(lists["Food"], ["root beer", "drum"])
    }

    func testRegularModeKeepsAlcohol() {
        manager.setKidsMode(false)
        let lists = manager.loadLocalWordlists()
        for category in ["Cuisine & Beverages", "Random"] {
            XCTAssertTrue(alcohol.isSubset(of: lists[category, default: []]), category)
        }
    }
}
