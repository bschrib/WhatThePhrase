import XCTest
@testable import WhatThePhrase

final class CaseDuplicateWordTests: XCTestCase {
    private let manager = RequestManager.shared

    override func tearDown() {
        manager.setKidsMode(false)
        manager.setKidsDifficulty(.medium)
        super.tearDown()
    }

    func testNoCategoryRepeatsAWordInAnyModeOrDifficulty() {
        for kidsMode in [false, true] {
            manager.setKidsMode(kidsMode)
            for difficulty in KidsDifficulty.allCases {
                manager.setKidsDifficulty(difficulty)
                for (category, words) in manager.loadLocalWordlists() {
                    let unique = Set(words.map { $0.lowercased() })
                    XCTAssertEqual(unique.count, words.count, "\(kidsMode) \(difficulty) \(category)")
                }
            }
        }
    }

    func testRemovalKeepsOneSpellingRegardlessOfOrder() {
        let first = RequestManager.removingCaseDuplicates(from: ["A": ["renaissance", "castle", "Renaissance"]])
        let second = RequestManager.removingCaseDuplicates(from: ["A": ["Renaissance", "castle", "renaissance"]])
        XCTAssertEqual(first["A"], ["castle", "Renaissance"])
        XCTAssertEqual(second["A"], ["Renaissance", "castle"])
    }
}
