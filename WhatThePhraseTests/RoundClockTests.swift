import XCTest
@testable import WhatThePhrase

final class RoundClockTests: XCTestCase {
    private let start = Date(timeIntervalSinceReferenceDate: 1_000)

    func testRemainingRoundsUpAndStaysInRange() {
        let clock = RoundClock(duration: 90, now: start)
        XCTAssertEqual(clock.remaining(at: start.addingTimeInterval(-5)), 90)
        XCTAssertEqual(clock.remaining(at: start), 90)
        XCTAssertEqual(clock.remaining(at: start.addingTimeInterval(0.5)), 90)
        XCTAssertEqual(clock.remaining(at: start.addingTimeInterval(89.5)), 1)
        XCTAssertEqual(clock.remaining(at: start.addingTimeInterval(500)), 0)
    }

    func testIsOverAtDeadline() {
        let clock = RoundClock(duration: 30, now: start)
        XCTAssertFalse(clock.isOver(at: start.addingTimeInterval(29.5)))
        XCTAssertTrue(clock.isOver(at: start.addingTimeInterval(30)))
    }

    func testHugeDurationIsCapped() {
        let clock = RoundClock(duration: Int.max, now: start)
        XCTAssertEqual(clock.remaining(at: start), 3600)
        XCTAssertFalse(clock.isOver(at: start))
        XCTAssertTrue(clock.isOver(at: start.addingTimeInterval(3600)))
        XCTAssertEqual(RoundClock(duration: 3601, now: start).remaining(at: start), 3600)
    }

    func testNonPositiveDurationUsesDefault() {
        XCTAssertEqual(RoundClock(duration: 0, now: start).remaining(at: start), 60)
        XCTAssertEqual(RoundClock(duration: -5, now: start).remaining(at: start), 60)
    }
}
