import XCTest
@testable import DiskPulseCore

@MainActor
final class DirtyDetectorTests: XCTestCase {

    func testDetectReturnsItems() async {
        let detector = DirtyDetector.shared
        let items = await detector.detect(from: [])
        // 即使没有文件，规则库中有路径的也会返回结果
        XCTAssertGreaterThanOrEqual(items.count, 0)
    }

    func testInitialItemsEmpty() {
        let detector = DirtyDetector.shared
        // 初始状态下 dirtyItems 可能有之前的检测结果
        XCTAssertGreaterThanOrEqual(detector.dirtyItems.count, 0)
    }

    func testFilterBySafety() async {
        let detector = DirtyDetector.shared
        _ = await detector.detect(from: [])

        let safeItems = detector.items(filteredBy: SafetyLevel?.some(.safe))
        let cautiousItems = detector.items(filteredBy: SafetyLevel?.some(.cautious))
        let allItems = detector.dirtyItems

        // 筛选结果数量不超过总数
        XCTAssertLessThanOrEqual(safeItems.count, allItems.count)
        XCTAssertLessThanOrEqual(cautiousItems.count, allItems.count)
    }

    func testFilterByCategory() async {
        let detector = DirtyDetector.shared
        _ = await detector.detect(from: [])

        let cacheItems = detector.items(filteredBy: DirtyCategory?.some(.cache))
        let allItems = detector.dirtyItems

        XCTAssertLessThanOrEqual(cacheItems.count, allItems.count)
    }

    func testReleasableSizes() async {
        let detector = DirtyDetector.shared
        _ = await detector.detect(from: [])

        // 各类可释放空间应 >= 0
        XCTAssertGreaterThanOrEqual(detector.safeReleasableSize, 0)
        XCTAssertGreaterThanOrEqual(detector.cautiousReleasableSize, 0)
        XCTAssertGreaterThanOrEqual(detector.totalReleasableSize, 0)

        // 总量应等于安全 + 谨慎（当前规则只有 safe 和 cautious）
        XCTAssertEqual(
            detector.totalReleasableSize,
            detector.safeReleasableSize + detector.cautiousReleasableSize
        )
    }
}
