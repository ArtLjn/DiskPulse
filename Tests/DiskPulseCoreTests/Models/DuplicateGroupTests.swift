import XCTest
@testable import DiskPulseCore

final class DuplicateGroupTests: XCTestCase {

    private func makeFiles(count: Int) -> [URL] {
        (0..<count).map { URL(fileURLWithPath: "/tmp/dup/file\($0).dat") }
    }

    func testBasicProperties() {
        let files = makeFiles(count: 3)
        let group = DuplicateGroup(
            id: "dup-1",
            fileSize: 2048,
            fileHash: "abc123",
            files: files
        )

        XCTAssertEqual(group.id, "dup-1")
        XCTAssertEqual(group.fileSize, 2048)
        XCTAssertEqual(group.fileHash, "abc123")
        XCTAssertEqual(group.files.count, 3)
        XCTAssertNil(group.keptFile)
    }

    func testIsConfirmed() {
        let confirmed = DuplicateGroup(
            id: "confirmed",
            fileSize: 1024,
            fileHash: "sha256hash",
            files: makeFiles(count: 2)
        )
        XCTAssertTrue(confirmed.isConfirmed)

        let unconfirmed = DuplicateGroup(
            id: "unconfirmed",
            fileSize: 1024,
            fileHash: "",
            files: makeFiles(count: 2)
        )
        XCTAssertFalse(unconfirmed.isConfirmed)
    }

    func testIsReadyForCleanup() {
        let files = makeFiles(count: 3)

        // 未选择保留文件
        let notReady = DuplicateGroup(
            id: "not-ready",
            fileSize: 1024,
            fileHash: "hash",
            files: files,
            keptFile: nil
        )
        XCTAssertFalse(notReady.isReadyForCleanup)

        // 已选择保留文件
        let ready = DuplicateGroup(
            id: "ready",
            fileSize: 1024,
            fileHash: "hash",
            files: files,
            keptFile: files[0]
        )
        XCTAssertTrue(ready.isReadyForCleanup)
    }

    func testDeletableFiles() {
        let files = makeFiles(count: 3)
        let group = DuplicateGroup(
            id: "dup-del",
            fileSize: 1024,
            fileHash: "hash",
            files: files,
            keptFile: files[0]
        )

        let deletable = group.deletableFiles
        XCTAssertEqual(deletable.count, 2)
        XCTAssertFalse(deletable.contains(files[0]))
        XCTAssertTrue(deletable.contains(files[1]))
        XCTAssertTrue(deletable.contains(files[2]))
    }

    func testDeletableFilesWithoutKeptFile() {
        let group = DuplicateGroup(
            id: "dup-no-kept",
            fileSize: 1024,
            fileHash: "hash",
            files: makeFiles(count: 2),
            keptFile: nil
        )
        XCTAssertTrue(group.deletableFiles.isEmpty)
    }

    func testReleasableSize() {
        let files = makeFiles(count: 4)
        let group = DuplicateGroup(
            id: "dup-size",
            fileSize: 5000,
            fileHash: "hash",
            files: files,
            keptFile: files[0]
        )

        // 保留 1 个，删除 3 个
        XCTAssertEqual(group.releasableSize, 15_000)
    }

    func testSizeDescriptions() {
        let group = DuplicateGroup(
            id: "dup-desc",
            fileSize: 1_048_576, // 1 MB
            fileHash: "hash",
            files: makeFiles(count: 3),
            keptFile: makeFiles(count: 3)[0]
        )

        XCTAssertFalse(group.sizeDescription.isEmpty)
        XCTAssertFalse(group.releasableSizeDescription.isEmpty)
    }

    func testHashable() {
        let files = makeFiles(count: 2)
        let group1 = DuplicateGroup(
            id: "same",
            fileSize: 1024,
            fileHash: "hash",
            files: files,
            keptFile: files[0]
        )
        let group2 = DuplicateGroup(
            id: "same",
            fileSize: 1024,
            fileHash: "hash",
            files: files,
            keptFile: files[0]
        )
        XCTAssertEqual(group1, group2)
        XCTAssertEqual(group1.hashValue, group2.hashValue)
    }

    func testCodable() throws {
        let files = makeFiles(count: 2)
        let group = DuplicateGroup(
            id: "dup-codec",
            fileSize: 4096,
            fileHash: "codec-hash",
            files: files,
            keptFile: files[0]
        )

        let data = try JSONEncoder().encode(group)
        let decoded = try JSONDecoder().decode(DuplicateGroup.self, from: data)
        XCTAssertEqual(decoded.id, group.id)
        XCTAssertEqual(decoded.fileSize, group.fileSize)
        XCTAssertEqual(decoded.fileHash, group.fileHash)
        XCTAssertEqual(decoded.files, group.files)
        XCTAssertEqual(decoded.keptFile, group.keptFile)
    }
}
