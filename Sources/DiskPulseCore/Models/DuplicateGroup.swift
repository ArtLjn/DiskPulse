import Foundation

// 重复文件组 - 表示一组内容相同（哈希一致）的文件
public struct DuplicateGroup: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let fileSize: Int64
    public let fileHash: String
    public let files: [URL]
    public var keptFile: URL?

    public init(
        id: String,
        fileSize: Int64,
        fileHash: String,
        files: [URL],
        keptFile: URL? = nil
    ) {
        self.id = id
        self.fileSize = fileSize
        self.fileHash = fileHash
        self.files = files
        self.keptFile = keptFile
    }

    /// 哈希是否已确认（非空哈希表示已通过内容校验）
    public var isConfirmed: Bool { !fileHash.isEmpty }

    /// 是否已准备好执行清理（已选择保留文件且至少有 2 个文件）
    public var isReadyForCleanup: Bool { keptFile != nil && files.count >= 2 }

    /// 可删除的文件列表（排除保留文件）
    public var deletableFiles: [URL] {
        guard let keptFile else { return [] }
        return files.filter { $0 != keptFile }
    }

    /// 可释放的空间大小
    public var releasableSize: Int64 { Int64(deletableFiles.count) * fileSize }

    /// 格式化的单个文件大小描述
    public var sizeDescription: String {
        ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
    }

    /// 格式化的可释放空间描述
    public var releasableSizeDescription: String {
        ByteCountFormatter.string(fromByteCount: releasableSize, countStyle: .file)
    }
}
