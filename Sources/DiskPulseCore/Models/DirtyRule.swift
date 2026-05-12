import Foundation

// 脏数据清理规则 - 定义匹配路径和处理方式
public struct DirtyRule: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let name: String
    public let category: DirtyCategory
    public let safety: SafetyLevel
    public let description: String
    public let paths: [String]
    public let cleanupType: CleanupType

    public init(
        id: String,
        name: String,
        category: DirtyCategory,
        safety: SafetyLevel,
        description: String,
        paths: [String],
        cleanupType: CleanupType
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.safety = safety
        self.description = description
        self.paths = paths
        self.cleanupType = cleanupType
    }

    /// 判断给定 URL 是否匹配此规则（支持 ~ 展开为用户主目录）
    public func matches(_ url: URL) -> Bool {
        let path = url.path
        let homeDir = FileManager.default.homeDirectoryForCurrentUser.path

        for rulePath in paths {
            let expandedPath = rulePath.replacingOccurrences(of: "~", with: homeDir)
            if path.hasPrefix(expandedPath) {
                return true
            }
        }
        return false
    }
}
