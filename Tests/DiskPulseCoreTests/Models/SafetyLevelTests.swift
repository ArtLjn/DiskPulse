import XCTest
@testable import DiskPulseCore

final class SafetyLevelTests: XCTestCase {
    func testSafetyLevelOrder() {
        XCTAssertEqual(SafetyLevel.safe.rawValue, 0)
        XCTAssertEqual(SafetyLevel.cautious.rawValue, 1)
        XCTAssertEqual(SafetyLevel.dangerous.rawValue, 2)
    }

    func testSafetyLevelSymbol() {
        XCTAssertEqual(SafetyLevel.safe.symbol, "🟢")
        XCTAssertEqual(SafetyLevel.cautious.symbol, "🟡")
        XCTAssertEqual(SafetyLevel.dangerous.symbol, "🔴")
    }

    func testSafetyLevelDescription() {
        XCTAssertEqual(SafetyLevel.safe.description, "安全可删")
        XCTAssertEqual(SafetyLevel.cautious.description, "谨慎删除")
        XCTAssertEqual(SafetyLevel.dangerous.description, "禁止删除")
    }

    func testSafetyLevelComparable() {
        XCTAssertLessThan(SafetyLevel.safe, SafetyLevel.cautious)
        XCTAssertLessThan(SafetyLevel.cautious, SafetyLevel.dangerous)
        XCTAssertLessThan(SafetyLevel.safe, SafetyLevel.dangerous)
    }
}
