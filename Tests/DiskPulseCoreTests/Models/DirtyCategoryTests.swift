import XCTest
@testable import DiskPulseCore

final class DirtyCategoryTests: XCTestCase {
    func testCategoryDescriptions() {
        XCTAssertEqual(DirtyCategory.cache.description, "缓存文件")
        XCTAssertEqual(DirtyCategory.buildArtifact.description, "构建产物")
        XCTAssertEqual(DirtyCategory.devDependency.description, "开发依赖")
        XCTAssertEqual(DirtyCategory.systemLog.description, "系统日志")
        XCTAssertEqual(DirtyCategory.appLeftover.description, "应用残留")
        XCTAssertEqual(DirtyCategory.packageCache.description, "包管理器缓存")
        XCTAssertEqual(DirtyCategory.duplicate.description, "重复文件")
    }

    func testCategoryAllCases() {
        // 确保所有 case 都存在
        XCTAssertEqual(DirtyCategory.allCases.count, 7)
        XCTAssertTrue(DirtyCategory.allCases.contains(.cache))
        XCTAssertTrue(DirtyCategory.allCases.contains(.buildArtifact))
        XCTAssertTrue(DirtyCategory.allCases.contains(.devDependency))
        XCTAssertTrue(DirtyCategory.allCases.contains(.systemLog))
        XCTAssertTrue(DirtyCategory.allCases.contains(.appLeftover))
        XCTAssertTrue(DirtyCategory.allCases.contains(.packageCache))
        XCTAssertTrue(DirtyCategory.allCases.contains(.duplicate))
    }
}
