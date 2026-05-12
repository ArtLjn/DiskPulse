import Foundation
import CryptoKit

// 重复文件检测引擎 - 三阶段检测：大小分组 → 首块哈希预筛 → 全文哈希确认
@MainActor
public class DuplicateDetector: ObservableObject {
    public static let shared = DuplicateDetector()

    @Published public var duplicateGroups: [DuplicateGroup] = []
    @Published public var isDetecting: Bool = false
    @Published public var progress: Double = 0

    /// 最小文件大小阈值（默认 1MB），小于此大小的文件不参与重复检测
    public var minimumFileSize: Int64 = 1_048_576

    private init() {}

    /// 三阶段重复文件检测
    public func detect(from files: [URL]) async -> [DuplicateGroup] {
        isDetecting = true
        defer { isDetecting = false }

        // 阶段一：大小分组
        progress = 0.1
        let sizeGroups = groupBySize(files)

        // 阶段二：首块哈希预筛
        progress = 0.3
        let hashGroups = await prefilterByFirstBlockHash(sizeGroups)

        // 阶段三：全文哈希确认
        progress = 0.6
        let confirmedGroups = await confirmByFullHash(hashGroups)

        progress = 1.0
        duplicateGroups = confirmedGroups
        return confirmedGroups
    }

    /// 阶段一：按文件大小分组
    private func groupBySize(_ files: [URL]) -> [Int64: [URL]] {
        var groups: [Int64: [URL]] = [:]

        for fileURL in files {
            let size = FileHelpers.fileSize(at: fileURL)

            // 过滤小于阈值的文件
            guard size >= minimumFileSize else { continue }
            groups[size, default: []].append(fileURL)
        }

        // 只保留大小相同的（至少 2 个文件才可能重复）
        return groups.filter { $0.value.count >= 2 }
    }

    /// 阶段二：首块哈希预筛（读取前 64KB 计算 MD5）
    private func prefilterByFirstBlockHash(_ sizeGroups: [Int64: [URL]]) async -> [String: [URL]] {
        var hashGroups: [String: [URL]] = [:]

        for (_, files) in sizeGroups {
            for fileURL in files {
                guard let hash = computeFirstBlockHash(at: fileURL) else { continue }
                hashGroups[hash, default: []].append(fileURL)
            }
        }

        // 过滤掉只有 1 个文件的组
        return hashGroups.filter { $0.value.count >= 2 }
    }

    /// 阶段三：全文哈希确认（SHA256）
    private func confirmByFullHash(_ hashGroups: [String: [URL]]) async -> [DuplicateGroup] {
        var confirmedGroups: [DuplicateGroup] = []
        var counter = 0

        for (_, files) in hashGroups {
            var fullHashGroups: [String: [URL]] = [:]

            for fileURL in files {
                guard let hash = computeFullHash(at: fileURL) else { continue }
                fullHashGroups[hash, default: []].append(fileURL)
            }

            for (hash, duplicateFiles) in fullHashGroups where duplicateFiles.count >= 2 {
                let size = FileHelpers.fileSize(at: duplicateFiles[0])
                let group = DuplicateGroup(
                    id: "dup-\(counter)",
                    fileSize: size,
                    fileHash: hash,
                    files: duplicateFiles
                )
                confirmedGroups.append(group)
                counter += 1
            }
        }

        // 按可释放空间降序排列
        return confirmedGroups.sorted { $0.releasableSize > $1.releasableSize }
    }

    /// 计算文件前 64KB 的 MD5 哈希
    private func computeFirstBlockHash(at url: URL) -> String? {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return nil }
        defer { try? handle.close() }

        let blockSize = 64 * 1024 // 64KB
        guard let data = try? handle.read(upToCount: blockSize) else { return nil }

        let hash = Insecure.MD5.hash(data: data)
        return hash.map { String(format: "%02x", $0) }.joined()
    }

    /// 计算文件全文的 SHA256 哈希
    private func computeFullHash(at url: URL) -> String? {
        guard let data = try? Data(contentsOf: url, options: .mappedIfSafe) else { return nil }

        let hash = SHA256.hash(data: data)
        return hash.map { String(format: "%02x", $0) }.joined()
    }

    /// 总可释放空间
    public var totalReleasableSize: Int64 {
        duplicateGroups.reduce(0) { $0 + $1.releasableSize }
    }

    /// 确认的重复组数量
    public var confirmedGroupsCount: Int {
        duplicateGroups.filter { $0.isConfirmed }.count
    }
}
