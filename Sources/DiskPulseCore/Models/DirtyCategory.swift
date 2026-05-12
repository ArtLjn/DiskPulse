// 脏数据分类枚举 - 标识磁盘垃圾文件的类型
public enum DirtyCategory: String, Codable, CaseIterable, Sendable {
    case cache
    case buildArtifact
    case devDependency
    case systemLog
    case appLeftover
    case packageCache
    case duplicate

    /// 中文描述
    public var description: String {
        switch self {
        case .cache: return "缓存文件"
        case .buildArtifact: return "构建产物"
        case .devDependency: return "开发依赖"
        case .systemLog: return "系统日志"
        case .appLeftover: return "应用残留"
        case .packageCache: return "包管理器缓存"
        case .duplicate: return "重复文件"
        }
    }
}
