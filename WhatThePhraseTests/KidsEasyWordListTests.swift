import XCTest
@testable import WhatThePhrase

final class KidsEasyWordListTests: XCTestCase {
    private let manager = RequestManager.shared

    override func setUp() {
        super.setUp()
        manager.setKidsMode(true)
        manager.setKidsDifficulty(.easy)
    }

    override func tearDown() {
        manager.setKidsMode(false)
        manager.setKidsDifficulty(.medium)
        super.tearDown()
    }

    private func bundledKidsWordlists() throws -> [String: [String]] {
        let bundle = Bundle(for: RequestManager.self)
        let url = try XCTUnwrap(bundle.url(forResource: "kids_wordlists", withExtension: "json"))
        return try JSONDecoder().decode([String: [String]].self, from: Data(contentsOf: url))
    }

    func testEasyCategoriesMatchBundledWordlists() throws {
        let bundled = try bundledKidsWordlists()
        let lists = manager.loadLocalWordlists()
        for category in manager.categories where category != "Random" {
            XCTAssertEqual(lists[category], bundled[category], category)
        }
    }

    func testEasyRandomContainsAllOtherCategories() throws {
        let bundled = try bundledKidsWordlists()
        let lists = manager.loadLocalWordlists()
        let expected = Set(bundled.filter { $0.key != "Random" }.values.joined())
        XCTAssertEqual(Set(lists["Random", default: []]), expected)
    }
}
