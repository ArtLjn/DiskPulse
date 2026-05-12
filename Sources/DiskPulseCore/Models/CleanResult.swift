import Foundation

// 清理结果 - 记录一次清理操作的统计数据
public struct CleanResult: Sendable {
    public let totalItems: Int
    public let successCount: Int
    public let failureCount: Int
    public let totalSize: Int64
    public let errors: [CleanError]

    public init(totalItems: Int, successCount: Int, failureCount: Int, totalSize: Int64, errors: [CleanError] = []) {
        self.totalItems = totalItems
        self.successCount = successCount
        self.failureCount = failureCount
        self.totalSize = totalSize
        self.errors = errors
    }

    /// 是否全部成功（无失败项）
    public var isComplete: Bool { failureCount == 0 }

    /// 格式化的释放空间描述
    public var sizeDescription: String {
        ByteCountFormatter.string(fromByteCount: totalSize, countStyle: .file)
    }
}

// 清理错误 - 记录单个文件清理失败的信息
public struct CleanError: Sendable, Identifiable {
    public let id = UUID()
    public let path: URL
    public let message: String

    public init(path: URL, message: String) {
        self.path = path
        self.message = message
    }
}
