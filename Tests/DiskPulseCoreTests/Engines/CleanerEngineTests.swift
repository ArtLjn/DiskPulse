import XCTest
@testable import DiskPulseCore

@MainActor
final class CleanerEngineTests: XCTestCase {

    func testCleanEmptyItems() async {
        let engine = CleanerEngine.shared
        let result = await engine.clean(items: [])
        XCTAssertEqual(result.totalItems, 0)
        XCTAssertEqual(result.successCount, 0)
        XCTAssertTrue(result.isComplete)
    }

    func testCleanFiltersDangerousItems() async {
        let engine = CleanerEngine.shared

        // dangerous 项会被自动过滤，不应被删除
        let dangerousRule = DirtyRule(
            id: "test-dangerous",
            name: "测试危险项",
            category: .cache,
            safety: .dangerous,
            description: "危险项",
            paths: [],
            cleanupType: .keep
        )
        let dangerousItem = DirtyItem(
            id: "dangerous-1",
            rule: dangerousRule,
            path: URL(fileURLWithPath: "/System/test"),
            size: 1024,
            lastModified: Date()
        )

        let result = await engine.clean(items: [dangerousItem])
        // dangerous 项被过滤后列表为空
        XCTAssertEqual(result.totalItems, 0)
    }

    func testCleanSafeItems() async {
        let engine = CleanerEngine.shared
        let result = await engine.cleanSafeItems(from: [])
        XCTAssertEqual(result.totalItems, 0)
    }

    func testCleanResultProperties() {
        // 测试 CleanResult 的计算属性
        let result = CleanResult(totalItems: 3, successCount: 2, failureCount: 1, totalSize: 2048)
        XCTAssertFalse(result.isComplete)
        XCTAssertEqual(result.totalItems, 3)
        XCTAssertEqual(result.successCount, 2)
        XCTAssertEqual(result.failureCount, 1)

        let completeResult = CleanResult(totalItems: 1, successCount: 1, failureCount: 0, totalSize: 1024)
        XCTAssertTrue(completeResult.isComplete)
    }

    func testCleanErrorIdentifiable() {
        let error = CleanError(path: URL(fileURLWithPath: "/tmp/test"), message: "测试错误")
        // CleanError 遵循 Identifiable，id 应为唯一 UUID
        XCTAssertFalse(error.id.uuidString.isEmpty)
        XCTAssertEqual(error.path.path, "/tmp/test")
        XCTAssertEqual(error.message, "测试错误")
    }
}
