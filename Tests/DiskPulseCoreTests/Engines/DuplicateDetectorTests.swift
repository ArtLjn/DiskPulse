import XCTest
@testable import DiskPulseCore

@MainActor
final class DuplicateDetectorTests: XCTestCase {

    func testMinimumFileSizeDefault() {
        let detector = DuplicateDetector.shared
        XCTAssertEqual(detector.minimumFileSize, 1_048_576)
    }

    func testDetectWithEmptyFiles() async {
        let detector = DuplicateDetector.shared
        let groups = await detector.detect(from: [])
        XCTAssertEqual(groups.count, 0)
    }

    func testTotalReleasableSizeInitial() {
        let detector = DuplicateDetector.shared
        XCTAssertGreaterThanOrEqual(detector.totalReleasableSize, 0)
    }
}
