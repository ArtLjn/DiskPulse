import Foundation

// 目录空间缓存 - 避免每次切换页面重新计算目录大小
@MainActor
public class DirectoryCache: ObservableObject {
    public static let shared = DirectoryCache()

    @Published public var directories: [DirectoryInfo] = []
    @Published public var isLoading: Bool = false
    @Published public var lastUpdated: Date? = nil

    public struct DirectoryInfo: Identifiable {
        public let id = UUID()
        public let url: URL
        public let name: String
        public let size: Int64
    }

    private init() {}

    /// 刷新目录数据（仅在扫描时调用）
    public func refresh() async {
        isLoading = true
        defer { isLoading = false }

        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        var dirs: [DirectoryInfo] = []

        do {
            let contents = try FileManager.default.contentsOfDirectory(
                at: homeDir,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: .skipsHiddenFiles
            )

            for url in contents {
                var isDir: ObjCBool = false
                FileManager.default.fileExists(atPath: url.path, isDirectory: &isDir)
                guard isDir.boolValue else { continue }

                let size = await FileHelpers.directorySize(at: url)
                dirs.append(DirectoryInfo(url: url, name: url.lastPathComponent, size: size))
            }
        } catch {}

        directories = dirs.sorted { $0.size > $1.size }
        lastUpdated = Date()
    }

    public var totalSize: Int64 {
        directories.reduce(0) { $0 + $1.size }
    }
}
