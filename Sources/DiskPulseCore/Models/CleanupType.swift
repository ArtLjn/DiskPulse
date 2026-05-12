// 清理方式枚举 - 定义对脏数据的处理方式
public enum CleanupType: String, Codable, Sendable {
    case trash
    case delete
    case keep

    /// 中文描述
    public var description: String {
        switch self {
        case .trash: return "移到回收站"
        case .delete: return "永久删除"
        case .keep: return "保留"
        }
    }
}
