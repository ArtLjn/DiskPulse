import Foundation

// 扫描引擎 - 负责快速估算和全量扫描磁盘文件
@MainActor
public class ScannerEngine: ObservableObject {
    public static let shared = ScannerEngine()

    @Published public var state: ScanState = .idle
    @Published public var scannedFiles: [URL] = []
    @Published public var totalScannedSize: Int64 = 0

    private var scanTask: Task<Void, Never>?

    private init() {}

    /// 快速估算 - 基于内置规则路径统计可清理空间
    public func quickEstimate() async -> Int64 {
        state = .estimating
        defer {
            if case .estimating = state {
                state = .idle
            }
        }

        var totalEstimate: Int64 = 0
        let library = RuleLibrary.shared
        let homeDir = FileManager.default.homeDirectoryForCurrentUser.path

        for rule in library.builtInRules {
            for path in rule.paths {
                let expandedPath = path.replacingOccurrences(of: "~", with: homeDir)
                let url = URL(fileURLWithPath: expandedPath)

                guard FileHelpers.isDirectory(url) else { continue }

                let size = await FileHelpers.directorySize(at: url)
                totalEstimate += size
            }
        }

        return totalEstimate
    }

    /// 启动全量扫描 - 从根目录遍历所有文件
    public func startScan() async throws {
        guard case .idle = state else { return }

        scanTask = Task {
            defer { scanTask = nil }

            do {
                state = .scanning(currentPath: "/", progress: 0)
                scannedFiles.removeAll()
                totalScannedSize = 0

                let rootURL = URL(fileURLWithPath: "/")
                guard let enumerator = FileManager.default.enumerator(
                    at: rootURL,
                    includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey, .pathKey],
                    options: [.skipsHiddenFiles, .skipsPackageDescendants]
                ) else {
                    state = .failed(error: "无法创建文件枚举器")
                    return
                }

                let totalFiles = estimateTotalFiles()
                var processedFiles = 0

                while let fileURL = enumerator.nextObject() as? URL {
                    if Task.isCancelled {
                        state = .cancelled
                        return
                    }

                    processedFiles += 1
                    let progress = Double(processedFiles) / Double(totalFiles)

                    state = .scanning(
                        currentPath: fileURL.path,
                        progress: min(progress, 0.99)
                    )

                    if FileHelpers.shouldSkipPath(fileURL) {
                        enumerator.skipDescendants()
                        continue
                    }

                    if FileHelpers.isDirectory(fileURL) {
                        continue
                    }

                    let size = FileHelpers.fileSize(at: fileURL)
                    totalScannedSize += size
                    scannedFiles.append(fileURL)
                }

                state = .completed(
                    totalSize: totalScannedSize,
                    dirtySize: 0,
                    duplicateSize: 0
                )

            } catch {
                state = .failed(error: error.localizedDescription)
            }
        }

        if let scanTask {
            await scanTask.value
        }
    }

    /// 取消当前扫描
    public func cancel() {
        scanTask?.cancel()
    }

    /// 预估磁盘文件总数（用于进度计算）
    private func estimateTotalFiles() -> Int {
        3_000_000
    }
}
