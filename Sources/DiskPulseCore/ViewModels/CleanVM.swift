import Foundation

// 清理视图模型 - 封装清理引擎，管理进度与结果展示
@MainActor
public class CleanVM: ObservableObject {
    @Published public var isCleaning: Bool = false
    @Published public var progress: Double = 0
    @Published public var currentItemPath: String = ""
    @Published public var completedCount: Int = 0
    @Published public var totalCount: Int = 0
    @Published public var lastResult: CleanResult? = nil
    @Published public var showError: Bool = false
    @Published public var errorMessage: String = ""

    private let cleaner = CleanerEngine.shared

    public init() {}

    /// 清理指定的脏数据项（自动过滤 dangerous 项）
    public func clean(items: [DirtyItem]) async {
        isCleaning = true
        defer { isCleaning = false }

        // 同步引擎进度到视图模型
        progress = cleaner.progress
        currentItemPath = cleaner.currentItemPath
        completedCount = cleaner.completedCount
        totalCount = cleaner.totalCount

        let result = await cleaner.clean(items: items)
        lastResult = result

        if !result.errors.isEmpty {
            errorMessage = result.errors
                .map { "\($0.path.lastPathComponent): \($0.message)" }
                .joined(separator: "\n")
            showError = true
        }
    }

    /// 一键清理安全项（仅清理 safety == .safe 的项）
    public func cleanSafeItems(from items: [DirtyItem]) async {
        isCleaning = true
        defer { isCleaning = false }

        let result = await cleaner.cleanSafeItems(from: items)
        lastResult = result
    }

    /// 清理重复文件（删除组中非保留文件，移入回收站）
    public func cleanDuplicates(groups: [DuplicateGroup]) async {
        isCleaning = true
        defer { isCleaning = false }

        let result = await cleaner.cleanDuplicates(groups: groups)
        lastResult = result
    }

    // MARK: - 格式化描述

    /// 进度描述（如 "3/10"）
    public var progressDescription: String {
        "\(completedCount)/\(totalCount)"
    }

    /// 已释放空间的格式化描述
    public var sizeFreedDescription: String {
        ByteCountFormatter.string(fromByteCount: lastResult?.totalSize ?? 0, countStyle: .file)
    }
}
