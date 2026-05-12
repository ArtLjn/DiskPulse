import Foundation

// 清理引擎 - 负责执行文件清理操作（回收站/永久删除）
@MainActor
public class CleanerEngine: ObservableObject {
    public static let shared = CleanerEngine()

    @Published public var isCleaning: Bool = false
    @Published public var progress: Double = 0
    @Published public var currentItemPath: String = ""
    @Published public var completedCount: Int = 0
    @Published public var totalCount: Int = 0

    private init() {}

    /// 清理脏数据项（自动过滤 dangerous 项）
    public func clean(items: [DirtyItem]) async -> CleanResult {
        // 过滤掉禁止删除的 dangerous 项
        let cleanableItems = items.filter { $0.safety != .dangerous }

        guard !cleanableItems.isEmpty else {
            return CleanResult(totalItems: 0, successCount: 0, failureCount: 0, totalSize: 0)
        }

        isCleaning = true
        defer { isCleaning = false }

        totalCount = cleanableItems.count
        completedCount = 0
        progress = 0

        var successCount = 0
        var failureCount = 0
        var totalSize: Int64 = 0
        var errors: [CleanError] = []

        for item in cleanableItems {
            currentItemPath = item.path.path

            switch item.rule.cleanupType {
            case .trash:
                do {
                    var resultURL: NSURL?
                    try FileManager.default.trashItem(at: item.path, resultingItemURL: &resultURL)
                    successCount += 1
                    totalSize += item.size
                } catch {
                    failureCount += 1
                    errors.append(CleanError(path: item.path, message: error.localizedDescription))
                }

            case .delete:
                do {
                    try FileManager.default.removeItem(at: item.path)
                    successCount += 1
                    totalSize += item.size
                } catch {
                    failureCount += 1
                    errors.append(CleanError(path: item.path, message: error.localizedDescription))
                }

            case .keep:
                break
            }

            completedCount += 1
            progress = Double(completedCount) / Double(totalCount)
        }

        return CleanResult(
            totalItems: cleanableItems.count,
            successCount: successCount,
            failureCount: failureCount,
            totalSize: totalSize,
            errors: errors
        )
    }

    /// 一键清理安全项（仅清理 safety == .safe 的项）
    public func cleanSafeItems(from items: [DirtyItem]) async -> CleanResult {
        let safeItems = items.filter { $0.safety == .safe }
        return await clean(items: safeItems)
    }

    /// 清理重复文件（删除组中非保留文件，移入回收站）
    public func cleanDuplicates(groups: [DuplicateGroup]) async -> CleanResult {
        isCleaning = true
        defer { isCleaning = false }

        var allDeletableURLs: [URL] = []
        var totalSize: Int64 = 0

        for group in groups {
            guard group.isReadyForCleanup else { continue }
            allDeletableURLs.append(contentsOf: group.deletableFiles)
            totalSize += group.releasableSize
        }

        guard !allDeletableURLs.isEmpty else {
            return CleanResult(totalItems: 0, successCount: 0, failureCount: 0, totalSize: 0)
        }

        totalCount = allDeletableURLs.count
        completedCount = 0
        progress = 0

        var successCount = 0
        var failureCount = 0
        var errors: [CleanError] = []

        for url in allDeletableURLs {
            currentItemPath = url.path

            do {
                var resultURL: NSURL?
                try FileManager.default.trashItem(at: url, resultingItemURL: &resultURL)
                successCount += 1
            } catch {
                failureCount += 1
                errors.append(CleanError(path: url, message: error.localizedDescription))
            }

            completedCount += 1
            progress = Double(completedCount) / Double(totalCount)
        }

        return CleanResult(
            totalItems: allDeletableURLs.count,
            successCount: successCount,
            failureCount: failureCount,
            totalSize: totalSize,
            errors: errors
        )
    }
}
