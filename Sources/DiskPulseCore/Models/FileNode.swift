import Foundation

// 文件树节点 - 用于构建磁盘目录的可视化树形结构
@MainActor
public final class FileNode: ObservableObject {
    public let id = UUID()
    public let path: URL
    public let isDirectory: Bool
    @Published public var size: Int64
    @Published public var children: [FileNode]?
    public let lastModified: Date?

    private init(
        path: URL,
        isDirectory: Bool,
        size: Int64,
        children: [FileNode]?,
        lastModified: Date?
    ) {
        self.path = path
        self.isDirectory = isDirectory
        self.size = size
        self.children = children
        self.lastModified = lastModified
    }

    /// 创建根节点
    public static func root(path: URL, size: Int64) -> FileNode {
        FileNode(path: path, isDirectory: true, size: size, children: [], lastModified: nil)
    }

    /// 创建目录节点
    public static func directory(path: URL, size: Int64, children: [FileNode]) -> FileNode {
        FileNode(path: path, isDirectory: true, size: size, children: children, lastModified: nil)
    }

    /// 创建文件节点
    public static func file(path: URL, size: Int64, lastModified: Date) -> FileNode {
        FileNode(path: path, isDirectory: false, size: size, children: nil, lastModified: lastModified)
    }

    /// 文件/目录名称
    public var name: String { path.lastPathComponent }

    /// 是否为根目录
    public var isRoot: Bool { path.pathComponents.count == 1 && path.path == "/" }

    /// 格式化的文件大小描述
    public var sizeDescription: String {
        ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
}
