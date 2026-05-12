import Foundation

// 概览视图模型 - 提供磁盘容量信息与可释放空间统计
@MainActor
public class OverviewVM: ObservableObject {
    @Published public var totalCapacity: Int64 = 0
    @Published public var usedSpace: Int64 = 0
    @Published public var freeSpace: Int64 = 0
    @Published public var usagePercentage: Double = 0
    @Published public var safeReleasableSize: Int64 = 0
    @Published public var cautiousReleasableSize: Int64 = 0
    @Published public var isRefreshing: Bool = false

    public init() {}

    /// 仅刷新磁盘容量信息（不触发脏数据检测）
    public func refreshDiskInfo() async {
        isRefreshing = true
        defer { isRefreshing = false }

        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        let values = try? homeDir.resourceValues(
            forKeys: [.volumeTotalCapacityKey, .volumeAvailableCapacityForImportantUsageKey]
        )

        if let total = values?.volumeTotalCapacity {
            totalCapacity = Int64(total)
        }
        if let available = values?.volumeAvailableCapacityForImportantUsage {
            freeSpace = Int64(available)
        }

        usedSpace = totalCapacity - freeSpace
        usagePercentage = totalCapacity > 0 ? Double(usedSpace) / Double(totalCapacity) : 0
    }

    /// 刷新全部数据（磁盘容量 + 可释放空间，由扫描流程调用）
    public func refresh() async {
        await refreshDiskInfo()

        // 从 DirtyDetector 读取已检测的结果
        let detector = DirtyDetector.shared
        safeReleasableSize = detector.safeReleasableSize
        cautiousReleasableSize = detector.cautiousReleasableSize
    }

    // MARK: - 格式化描述

    public var totalCapacityDescription: String {
        ByteCountFormatter.string(fromByteCount: totalCapacity, countStyle: .file)
    }

    public var usedSpaceDescription: String {
        ByteCountFormatter.string(fromByteCount: usedSpace, countStyle: .file)
    }

    public var freeSpaceDescription: String {
        ByteCountFormatter.string(fromByteCount: freeSpace, countStyle: .file)
    }

    public var safeReleasableDescription: String {
        ByteCountFormatter.string(fromByteCount: safeReleasableSize, countStyle: .file)
    }

    public var cautiousReleasableDescription: String {
        ByteCountFormatter.string(fromByteCount: cautiousReleasableSize, countStyle: .file)
    }
}
