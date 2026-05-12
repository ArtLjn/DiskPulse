import Foundation

// 脏数据项 - 表示一个被规则匹配到的具体文件
public struct DirtyItem: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let rule: DirtyRule
    public let path: URL
    public let size: Int64
    public let lastModified: Date

    public init(
        id: String,
        rule: DirtyRule,
        path: URL,
        size: Int64,
        lastModified: Date
    ) {
        self.id = id
        self.rule = rule
        self.path = path
        self.size = size
        self.lastModified = lastModified
    }

    /// 安全等级（来自关联规则）
    public var safety: SafetyLevel { rule.safety }

    /// 脏数据分类（来自关联规则）
    public var category: DirtyCategory { rule.category }

    /// 格式化的文件大小描述
    public var sizeDescription: String {
        ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }

    /// 相对时间描述（如 "3 天前"）
    public var lastModifiedDescription: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: lastModified, relativeTo: Date())
    }
}
