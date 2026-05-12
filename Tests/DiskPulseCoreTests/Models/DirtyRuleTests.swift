import XCTest
@testable import DiskPulseCore

final class DirtyRuleTests: XCTestCase {
    func testRuleMatching() {
        let rule = DirtyRule(
            id: "test-rule",
            name: "测试规则",
            category: .cache,
            safety: .safe,
            description: "测试",
            paths: ["/tmp/test/", "~/Library/Caches/test/"],
            cleanupType: .trash
        )

        let homeDir = FileManager.default.homeDirectoryForCurrentUser.path
        let testPath1 = URL(fileURLWithPath: "/tmp/test/file.txt")
        let testPath2 = URL(fileURLWithPath: "\(homeDir)/Library/Caches/test/file.txt")
        let testPath3 = URL(fileURLWithPath: "/tmp/other/file.txt")

        XCTAssertTrue(rule.matches(testPath1))
        XCTAssertTrue(rule.matches(testPath2))
        XCTAssertFalse(rule.matches(testPath3))
    }

    func testRuleProperties() {
        let rule = DirtyRule(
            id: "rule-1",
            name: "Xcode DerivedData",
            category: .buildArtifact,
            safety: .safe,
            description: "清理 Xcode 构建缓存",
            paths: ["~/Library/Developer/Xcode/DerivedData/"],
            cleanupType: .trash
        )

        XCTAssertEqual(rule.id, "rule-1")
        XCTAssertEqual(rule.name, "Xcode DerivedData")
        XCTAssertEqual(rule.category, .buildArtifact)
        XCTAssertEqual(rule.safety, .safe)
        XCTAssertEqual(rule.description, "清理 Xcode 构建缓存")
        XCTAssertEqual(rule.paths, ["~/Library/Developer/Xcode/DerivedData/"])
        XCTAssertEqual(rule.cleanupType, .trash)
    }

    func testRuleHashable() {
        let rule1 = DirtyRule(
            id: "same",
            name: "名称",
            category: .cache,
            safety: .safe,
            description: "描述",
            paths: ["/path/"],
            cleanupType: .trash
        )
        let rule2 = DirtyRule(
            id: "same",
            name: "名称",
            category: .cache,
            safety: .safe,
            description: "描述",
            paths: ["/path/"],
            cleanupType: .trash
        )
        XCTAssertEqual(rule1, rule2)
        XCTAssertEqual(rule1.hashValue, rule2.hashValue)
    }
}
