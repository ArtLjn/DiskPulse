import XCTest
@testable import DiskPulseCore

final class FileHelpersTests: XCTestCase {

    func testIsDirectory() {
        let tempDir = FileManager.default.temporaryDirectory
        XCTAssertTrue(FileHelpers.isDirectory(tempDir))
    }

    func testFileSize() {
        let tempFile = FileManager.default.temporaryDirectory.appendingPathComponent("test.txt")
        let content = String(repeating: "a", count: 1024)
        try? content.write(to: tempFile, atomically: true, encoding: .utf8)

        let size = FileHelpers.fileSize(at: tempFile)
        XCTAssertEqual(size, 1024)

        try? FileManager.default.removeItem(at: tempFile)
    }

    func testSkipPathRules() {
        let testPaths = [
            "/test/.git/objects",
            "/test/node_modules/lodash",
            "/test/build/output",
            "/test/dist/assets",
            "/test/__pycache__/cache.pyc",
            "/test/.DS_Store",
            "/test/normal/file.txt"
        ]

        let expectedSkips = [true, true, true, true, true, true, false]

        for (index, path) in testPaths.enumerated() {
            let url = URL(fileURLWithPath: path)
            let shouldSkip = FileHelpers.shouldSkipPath(url)
            XCTAssertEqual(shouldSkip, expectedSkips[index], "Failed at path: \(path)")
        }
    }

    func testHasFullDiskAccess() {
        // 仅验证方法可调用，结果取决于运行环境权限
        let _ = FileHelpers.hasFullDiskAccess()
    }
}
