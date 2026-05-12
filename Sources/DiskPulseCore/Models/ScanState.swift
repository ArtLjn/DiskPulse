import Foundation

// 扫描状态枚举 - 跟踪扫描引擎的当前阶段
public enum ScanState: Equatable, Sendable {
    case idle
    case estimating
    case scanning(currentPath: String, progress: Double)
    case detectingDuplicates(progress: Double)
    case completed(totalSize: Int64, dirtySize: Int64, duplicateSize: Int64)
    case failed(error: String)
    case cancelled
}
