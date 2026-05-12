import Foundation

// 文件系统辅助工具 - 提供路径判断、大小计算、磁盘访问检测等能力
public struct FileHelpers: Sendable {

    /// 判断给定 URL 是否为目录
    public static func isDirectory(_ url: URL) -> Bool {
        var isDirectory: ObjCBool = false
        let exists = FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory)
        return exists && isDirectory.boolValue
    }

    /// 获取单个文件的大小（字节）
    public static func fileSize(at url: URL) -> Int64 {
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            return attributes[.size] as? Int64 ?? 0
        } catch {
            return 0
        }
    }

    /// 递归计算目录总大小（异步，自动跳过隐藏文件和包内容）
    public static func directorySize(at url: URL) async -> Int64 {
        var totalSize: Int64 = 0
        let enumerator = FileManager.default.enumerator(
            at: url,
            includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        )

        while let fileURL = enumerator?.nextObject() as? URL {
            if shouldSkipPath(fileURL) {
                enumerator?.skipDescendants()
                continue
            }

            if isDirectory(fileURL) {
                continue
            }

            totalSize += fileSize(at: fileURL)
        }

        return totalSize
    }

    /// 判断路径是否应跳过（匹配已知的无关节点模式）
    public static func shouldSkipPath(_ url: URL) -> Bool {
        let path = url.path
        let skipPatterns = [
            "/.git/",
            "/node_modules/",
            "/build/",
            "/dist/",
            "/__pycache__/",
            ".DS_Store",
            "/.gradle/",
            "/.cargo/",
            "/.m2/",
            "/.pnpm-store/",
            "/.npm/",
            "/.yarn/"
        ]

        for pattern in skipPatterns {
            if path.contains(pattern) {
                return true
            }
        }

        return false
    }

    /// 检测当前进程是否拥有完整磁盘访问权限
    public static func hasFullDiskAccess() -> Bool {
        let testPath = "/Library/Preferences/com.apple.TimeMachine.plist"
        return FileManager.default.isReadableFile(atPath: testPath)
    }

    /// 获取 /Applications 下所有 .app 应用 URL
    public static func installedApplications() -> [URL] {
        let appDir = URL(fileURLWithPath: "/Applications")
        do {
            let contents = try FileManager.default.contentsOfDirectory(
                at: appDir,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: .skipsHiddenFiles
            )
            return contents.filter { $0.pathExtension == "app" }
        } catch {
            return []
        }
    }
}
