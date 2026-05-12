import XCTest
@testable import DiskPulseCore

@MainActor
final class FileNodeTests: XCTestCase {

    func testRootNode() {
        let root = FileNode.root(path: URL(fileURLWithPath: "/"), size: 500_000_000_000)
        XCTAssertTrue(root.isDirectory)
        XCTAssertEqual(root.name, "/")
        XCTAssertNotNil(root.children)
        XCTAssertNil(root.lastModified)
    }

    func testDirectoryNode() {
        let dir = FileNode.directory(
            path: URL(fileURLWithPath: "/Users/test/Documents"),
            size: 10_240,
            children: []
        )
        XCTAssertTrue(dir.isDirectory)
        XCTAssertEqual(dir.name, "Documents")
        XCTAssertNotNil(dir.children)
        XCTAssertEqual(dir.size, 10_240)
    }

    func testFileNode() {
        let file = FileNode.file(
            path: URL(fileURLWithPath: "/Users/test/file.txt"),
            size: 1024,
            lastModified: Date(timeIntervalSince1970: 1_700_000_000)
        )
        XCTAssertFalse(file.isDirectory)
        XCTAssertEqual(file.name, "file.txt")
        XCTAssertNil(file.children)
        XCTAssertEqual(file.size, 1024)
        XCTAssertNotNil(file.lastModified)
    }

    func testSizeDescription() {
        let file = FileNode.file(
            path: URL(fileURLWithPath: "/tmp/test/large.dat"),
            size: 1_048_576, // 1 MB
            lastModified: .now
        )
        XCTAssertFalse(file.sizeDescription.isEmpty)
    }

    func testNestedStructure() {
        let childFile = FileNode.file(
            path: URL(fileURLWithPath: "/tmp/parent/child.txt"),
            size: 512,
            lastModified: .now
        )
        let parent = FileNode.directory(
            path: URL(fileURLWithPath: "/tmp/parent"),
            size: 512,
            children: [childFile]
        )
        XCTAssertEqual(parent.children?.count, 1)
        XCTAssertEqual(parent.children?.first?.name, "child.txt")
    }

    func testRootDetection() {
        let root = FileNode.root(path: URL(fileURLWithPath: "/"), size: 0)
        XCTAssertTrue(root.isRoot)

        let notRoot = FileNode.directory(
            path: URL(fileURLWithPath: "/Users"),
            size: 0,
            children: []
        )
        XCTAssertFalse(notRoot.isRoot)
    }

    func testChildrenMutation() {
        let dir = FileNode.directory(
            path: URL(fileURLWithPath: "/tmp/mutable"),
            size: 0,
            children: []
        )
        XCTAssertEqual(dir.children?.count, 0)

        let newFile = FileNode.file(
            path: URL(fileURLWithPath: "/tmp/mutable/new.txt"),
            size: 100,
            lastModified: .now
        )
        dir.children?.append(newFile)
        XCTAssertEqual(dir.children?.count, 1)
    }
}
