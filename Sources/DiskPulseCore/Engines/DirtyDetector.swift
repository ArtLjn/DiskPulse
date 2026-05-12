import Foundation

// 脏数据检测引擎 - 接收扫描结果，使用 RuleLibrary 规则匹配识别脏数据
@MainActor
public class DirtyDetector: ObservableObject {
    public static let shared = DirtyDetector()

    @Published public var dirtyItems: [DirtyItem] = []
    @Published public var isDetecting: Bool = false

    private let library = RuleLibrary.shared

    private init() {}

    /// 从扫描的文件列表中检测脏数据
    public func detect(from files: [URL]) async -> [DirtyItem] {
        isDetecting = true
        defer { isDetecting = false }

        var items: [DirtyItem] = []

        // 第一阶段：基于 RuleLibrary 规则匹配
        let ruleBasedItems = await detectRuleBased(from: files)
        items.append(contentsOf: ruleBasedItems)

        // 第二阶段：应用残留检测
        let leftoverItems = await detectAppLeftovers()
        items.append(contentsOf: leftoverItems)

        dirtyItems = items
        return items
    }

    /// 基于规则库的脏数据检测
    private func detectRuleBased(from files: [URL]) async -> [DirtyItem] {
        var ruleSizes: [String: (size: Int64, firstPath: URL)] = [:]
        let homeDir = FileManager.default.homeDirectoryForCurrentUser.path

        for rule in library.builtInRules {
            for rulePath in rule.paths {
                // 相对路径需要基于扫描文件列表匹配，绝对路径直接检查
                let expandedPath = rulePath.replacingOccurrences(of: "~", with: homeDir)
                let url = URL(fileURLWithPath: expandedPath)

                guard FileHelpers.isDirectory(url) else { continue }

                let size = await FileHelpers.directorySize(at: url)
                if size > 0 {
                    // 同一规则多个路径时累加大小
                    if let existing = ruleSizes[rule.id] {
                        ruleSizes[rule.id] = (existing.size + size, existing.firstPath)
                    } else {
                        ruleSizes[rule.id] = (size, url)
                    }
                }
            }
        }

        // 为每个有匹配内容的规则创建 DirtyItem
        var items: [DirtyItem] = []
        for rule in library.builtInRules {
            guard let result = ruleSizes[rule.id], result.size > 0 else { continue }

            let item = DirtyItem(
                id: rule.id,
                rule: rule,
                path: result.firstPath,
                size: result.size,
                lastModified: Date()
            )
            items.append(item)
        }

        return items
    }

    /// 应用残留检测：找出已卸载应用在 ~/Library/ 下的残留
    private func detectAppLeftovers() async -> [DirtyItem] {
        var items: [DirtyItem] = []

        let installedApps = FileHelpers.installedApplications()
        let installedAppNames = Set(
            installedApps.map { $0.deletingPathExtension().lastPathComponent.lowercased() }
        )

        let homeDir = FileManager.default.homeDirectoryForCurrentUser
        let appSupportDir = homeDir.appendingPathComponent("Library/Application Support")

        do {
            let contents = try FileManager.default.contentsOfDirectory(
                at: appSupportDir,
                includingPropertiesForKeys: [.isDirectoryKey],
                options: .skipsHiddenFiles
            )

            for dir in contents {
                let dirName = dir.lastPathComponent.lowercased()

                // 检查是否匹配某个已安装应用名称
                let isMatched = installedAppNames.contains(where: {
                    dirName.contains($0) || $0.contains(dirName)
                })

                // 未匹配到已安装应用，且目录名不是系统/通用目录
                if !isMatched && !isSystemDirectory(dirName) {
                    let size = await FileHelpers.directorySize(at: dir)
                    guard size > 0 else { continue }

                    // 用保守策略标记为 cautious
                    let rule = DirtyRule(
                        id: "leftover-\(dir.lastPathComponent)",
                        name: "应用残留: \(dir.lastPathComponent)",
                        category: .appLeftover,
                        safety: .cautious,
                        description: "已卸载应用在 Application Support 下的残留目录",
                        paths: [dir.path],
                        cleanupType: .trash
                    )

                    let item = DirtyItem(
                        id: rule.id,
                        rule: rule,
                        path: dir,
                        size: size,
                        lastModified: Date()
                    )
                    items.append(item)
                }
            }
        } catch {
            // 无法读取目录，跳过
        }

        return items
    }

    /// 判断是否为系统/通用目录（不应标记为残留）
    private func isSystemDirectory(_ name: String) -> Bool {
        let systemDirs = [
            "com.apple", "apple", "adium",
            "addressbook", "bluetooth", "callhistory",
            "cloud", "crashreporter", "dock",
            "fileprovider", "fonts", "group.com.apple",
            "identityservices", "keyboard", "launchservices",
            "mail", "messages", "notifications",
            "passkit", "phonetunnel", "safari",
            "suggestions", "sync", "tiles",
            "universalclipboard", "voicemail", "webprocess",
            "accountsd", "asl", "audioplugins",
            "com.apple.assistant", "com.apple.sharedfilelist",
            "auto-save", "com.apple.bird", "preview",
            "desktoppictures", "dictionary", "com.apple.iTunes",
            "appstore", "com.apple.sharingd",
        ]
        return systemDirs.contains(name)
    }

    /// 按安全等级筛选
    public func items(filteredBy safety: SafetyLevel?) -> [DirtyItem] {
        guard let safety else { return dirtyItems }
        return dirtyItems.filter { $0.safety == safety }
    }

    /// 按分类筛选
    public func items(filteredBy category: DirtyCategory?) -> [DirtyItem] {
        guard let category else { return dirtyItems }
        return dirtyItems.filter { $0.category == category }
    }

    /// 安全可释放空间
    public var safeReleasableSize: Int64 {
        dirtyItems.filter { $0.safety == .safe }.reduce(0) { $0 + $1.size }
    }

    /// 谨慎可释放空间
    public var cautiousReleasableSize: Int64 {
        dirtyItems.filter { $0.safety == .cautious }.reduce(0) { $0 + $1.size }
    }

    /// 总可释放空间
    public var totalReleasableSize: Int64 {
        dirtyItems.reduce(0) { $0 + $1.size }
    }
}
