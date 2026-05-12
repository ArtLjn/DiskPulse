import Foundation

// 重复文件视图模型 - 提供重复文件检测与保留文件选择功能
@MainActor
public class DuplicateVM: ObservableObject {
    @Published public var duplicateGroups: [DuplicateGroup] = []
    @Published public var isDetecting: Bool = false
    @Published public var minimumFileSize: Int64 = 1_048_576

    private let detector = DuplicateDetector.shared

    public init() {}

    /// 执行重复文件检测
    public func detect(from files: [URL]) async {
        isDetecting = true
        defer { isDetecting = false }

        detector.minimumFileSize = minimumFileSize
        let groups = await detector.detect(from: files)
        duplicateGroups = groups
    }

    /// 为指定重复组设置保留文件
    public func setKeptFile(groupId: String, file: URL) {
        guard let index = duplicateGroups.firstIndex(where: { $0.id == groupId }) else { return }

        let group = duplicateGroups[index]
        duplicateGroups[index] = DuplicateGroup(
            id: group.id,
            fileSize: group.fileSize,
            fileHash: group.fileHash,
            files: group.files,
            keptFile: file
        )
    }

    // MARK: - 统计属性

    /// 已准备好清理的组可释放的总空间
    public var totalReleasableSize: Int64 {
        duplicateGroups.filter { $0.isReadyForCleanup }.reduce(0) { $0 + $1.releasableSize }
    }

    /// 已准备好清理的组数量
    public var readyForCleanupCount: Int {
        duplicateGroups.filter { $0.isReadyForCleanup }.count
    }

    /// 已准备好清理的组可释放空间的格式化描述
    public var totalReleasableDescription: String {
        ByteCountFormatter.string(fromByteCount: totalReleasableSize, countStyle: .file)
    }

    /// 已准备好清理的组列表
    public var groupsReadyForCleanup: [DuplicateGroup] {
        duplicateGroups.filter { $0.isReadyForCleanup }
    }
}
