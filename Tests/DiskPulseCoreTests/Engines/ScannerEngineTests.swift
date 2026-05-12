import XCTest
@testable import DiskPulseCore

@MainActor
final class ScannerEngineTests: XCTestCase {

    func testQuickEstimate() async {
        let engine = ScannerEngine.shared
        let estimate = await engine.quickEstimate()
        XCTAssertGreaterThanOrEqual(estimate, 0)
    }

    func testScanStateInitial() {
        let engine = ScannerEngine.shared
        XCTAssertEqual(engine.state, .idle)
    }
}
