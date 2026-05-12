// 安全等级枚举 - 用于标识清理操作的风险程度
public enum SafetyLevel: Int, Codable, Comparable, Sendable {
    case safe = 0
    case cautious = 1
    case dangerous = 2

    /// 显示符号
    public var symbol: String {
        switch self {
        case .safe: return "🟢"
        case .cautious: return "🟡"
        case .dangerous: return "🔴"
        }
    }

    /// 中文描述
    public var description: String {
        switch self {
        case .safe: return "安全可删"
        case .cautious: return "谨慎删除"
        case .dangerous: return "禁止删除"
        }
    }

    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}
