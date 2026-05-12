import XCTest
@testable import DiskPulseCore

@MainActor
final class RuleLibraryTests: XCTestCase {
    func testBuiltInRulesCount() {
        let library = RuleLibrary.shared
        XCTAssertGreaterThanOrEqual(library.builtInRules.count, 30)
    }

    func testRuleCategoriesCoverAll() {
        let library = RuleLibrary.shared
        let categories = Set(library.builtInRules.map { $0.category })

        XCTAssertTrue(categories.contains(.cache))
        XCTAssertTrue(categories.contains(.buildArtifact))
        XCTAssertTrue(categories.contains(.devDependency))
        XCTAssertTrue(categories.contains(.systemLog))
        XCTAssertTrue(categories.contains(.appLeftover))
        XCTAssertTrue(categories.contains(.packageCache))
    }

    func testXcodeDerivedDataRule() {
        let rule = RuleLibrary.shared.rule(withId: "xcode-derived-data")
        XCTAssertNotNil(rule)
        XCTAssertEqual(rule?.name, "Xcode 构建缓存")
        XCTAssertEqual(rule?.category, .buildArtifact)
        XCTAssertEqual(rule?.safety, .safe)

        let path = URL(fileURLWithPath: NSString(string: "~/Library/Developer/Xcode/DerivedData/Project").expandingTildeInPath)
        XCTAssertTrue(rule?.matches(path) ?? false)
    }

    func testHomebrewCacheRule() {
        let rule = RuleLibrary.shared.rule(withId: "homebrew-cache")
        XCTAssertNotNil(rule)
        XCTAssertEqual(rule?.name, "Homebrew 缓存")
        XCTAssertEqual(rule?.category, .packageCache)
        XCTAssertEqual(rule?.safety, .safe)

        let path = URL(fileURLWithPath: NSString(string: "~/Library/Caches/Homebrew/downloads").expandingTildeInPath)
        XCTAssertTrue(rule?.matches(path) ?? false)
    }
}
