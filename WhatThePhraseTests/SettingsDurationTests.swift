import XCTest
@testable import WhatThePhrase

@MainActor
final class SettingsDurationTests: XCTestCase {
    func testWholeNumbersAreAccepted() {
        XCTAssertEqual(SettingsView.duration(from: "5"), 5)
        XCTAssertEqual(SettingsView.duration(from: "90"), 90)
    }

    func testLargeNumbersAreCapped() {
        XCTAssertEqual(SettingsView.duration(from: "3601"), RoundClock.maxDuration)
    }

    func testInvalidInputIsIgnored() {
        XCTAssertNil(SettingsView.duration(from: ""))
        XCTAssertNil(SettingsView.duration(from: "0"))
        XCTAssertNil(SettingsView.duration(from: "-5"))
        XCTAssertNil(SettingsView.duration(from: "1.5"))
        XCTAssertNil(SettingsView.duration(from: "abc"))
    }
}
