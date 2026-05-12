import XCTest
@testable import DiskPulseCore

final class CleanupTypeTests: XCTestCase {
    func testCleanupTypes() {
        XCTAssertEqual(CleanupType.trash.description, "移到回收站")
        XCTAssertEqual(CleanupType.delete.description, "永久删除")
        XCTAssertEqual(CleanupType.keep.description, "保留")
    }
}
