import XCTest
@testable import DiskPulseCore

final class DirtyItemTests: XCTestCase {

    private func makeRule(
        category: DirtyCategory = .cache,
        safety: SafetyLevel = .safe
    ) -> DirtyRule {
        DirtyRule(
            id: "rule-1",
            name: "测试规则",
            category: category,
            safety: safety,
            description: "测试",
            paths: ["/tmp/test/"],
            cleanupType: .trash
        )
    }

    func testItemProperties() {
        let rule = makeRule()
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let item = DirtyItem(
            id: "item-1",
            rule: rule,
            path: URL(fileURLWithPath: "/tmp/test/cache.dat"),
            size: 1024,
            lastModified: date
        )

        XCTAssertEqual(item.id, "item-1")
        XCTAssertEqual(item.path.lastPathComponent, "cache.dat")
        XCTAssertEqual(item.size, 1024)
        XCTAssertEqual(item.lastModified, date)
        XCTAssertEqual(item.safety, .safe)
        XCTAssertEqual(item.category, .cache)
    }

    func testSafetyAndCategoryFromRule() {
        let cautiousRule = makeRule(category: .buildArtifact, safety: .cautious)
        let item = DirtyItem(
            id: "item-2",
            rule: cautiousRule,
            path: URL(fileURLWithPath: "/derived/data/"),
            size: 2048,
            lastModified: .now
        )

        XCTAssertEqual(item.safety, .cautious)
        XCTAssertEqual(item.category, .buildArtifact)
    }

    func testSizeDescription() {
        let item = DirtyItem(
            id: "item-3",
            rule: makeRule(),
            path: URL(fileURLWithPath: "/tmp/test/big.dat"),
            size: 1_048_576, // 1 MB
            lastModified: .now
        )

        XCTAssertFalse(item.sizeDescription.isEmpty)
    }

    func testLastModifiedDescription() {
        let item = DirtyItem(
            id: "item-4",
            rule: makeRule(),
            path: URL(fileURLWithPath: "/tmp/test/old.dat"),
            size: 512,
            lastModified: Date(timeIntervalSince1970: 1_600_000_000)
        )

        XCTAssertFalse(item.lastModifiedDescription.isEmpty)
    }

    func testHashable() {
        let rule = makeRule()
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let item1 = DirtyItem(
            id: "same",
            rule: rule,
            path: URL(fileURLWithPath: "/tmp/test/file.dat"),
            size: 256,
            lastModified: date
        )
        let item2 = DirtyItem(
            id: "same",
            rule: rule,
            path: URL(fileURLWithPath: "/tmp/test/file.dat"),
            size: 256,
            lastModified: date
        )
        XCTAssertEqual(item1, item2)
        XCTAssertEqual(item1.hashValue, item2.hashValue)
    }

    func testCodable() throws {
        let rule = makeRule()
        let date = Date(timeIntervalSince1970: 1_700_000_000)
        let item = DirtyItem(
            id: "item-codec",
            rule: rule,
            path: URL(fileURLWithPath: "/tmp/test/codec.dat"),
            size: 4096,
            lastModified: date
        )

        let data = try JSONEncoder().encode(item)
        let decoded = try JSONDecoder().decode(DirtyItem.self, from: data)
        XCTAssertEqual(decoded.id, item.id)
        XCTAssertEqual(decoded.path, item.path)
        XCTAssertEqual(decoded.size, item.size)
        XCTAssertEqual(decoded.category, item.category)
        XCTAssertEqual(decoded.safety, item.safety)
    }
}
