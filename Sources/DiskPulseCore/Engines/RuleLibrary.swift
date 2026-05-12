import Foundation

@MainActor
public class RuleLibrary: ObservableObject {
    public static let shared = RuleLibrary()

    @Published public var builtInRules: [DirtyRule] = []
    @Published public var customRules: [DirtyRule] = []

    public var allRules: [DirtyRule] {
        builtInRules + customRules
    }

    private init() {
        loadBuiltInRules()
    }

    public func rule(withId id: String) -> DirtyRule? {
        allRules.first { $0.id == id }
    }

    public func rules(matching url: URL) -> [DirtyRule] {
        allRules.filter { $0.matches(url) }
    }

    public func mostRestrictiveRule(for url: URL) -> DirtyRule? {
        rules(matching: url).max { $0.safety < $1.safety }
    }

    private func loadBuiltInRules() {
        builtInRules = [
            // MARK: - Xcode 相关
            DirtyRule(
                id: "xcode-derived-data",
                name: "Xcode 构建缓存",
                category: .buildArtifact,
                safety: .safe,
                description: "Xcode 构建过程产生的中间文件，可安全删除，下次构建会重新生成",
                paths: ["~/Library/Developer/Xcode/DerivedData/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "xcode-archives",
                name: "Xcode 归档文件",
                category: .buildArtifact,
                safety: .cautious,
                description: "Xcode 打包生成的 .xcarchive 文件，包含应用符号表，用于崩溃分析",
                paths: ["~/Library/Developer/Xcode/Archives/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "xcode-device-support",
                name: "Xcode 设备支持文件",
                category: .devDependency,
                safety: .cautious,
                description: "Xcode 各 iOS 版本的设备支持文件，旧版本可删除",
                paths: ["~/Library/Developer/Xcode/iOS DeviceSupport/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "xcode-playgrounds-cache",
                name: "Xcode Playgrounds 缓存",
                category: .cache,
                safety: .safe,
                description: "Xcode Playgrounds 运行产生的缓存文件",
                paths: ["~/Library/Developer/XCPGDevices/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "xcode-core-simulator",
                name: "Xcode 模拟器缓存",
                category: .cache,
                safety: .safe,
                description: "iOS 模拟器运行产生的缓存和临时文件",
                paths: ["~/Library/Developer/CoreSimulator/Caches/", "~/Library/Developer/CoreSimulator/Devices/"],
                cleanupType: .trash
            ),

            // MARK: - 包管理器缓存（谨慎：删除后需重新下载依赖）
            DirtyRule(
                id: "homebrew-cache",
                name: "Homebrew 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "Homebrew 下载的软件包缓存。删除后下次安装/升级时需重新下载",
                paths: ["~/Library/Caches/Homebrew/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "npm-cache",
                name: "npm 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "npm 包管理器缓存。删除后下次 npm install 需重新从网络下载",
                paths: ["~/.npm/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "yarn-cache",
                name: "Yarn 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "Yarn 包管理器缓存。删除后下次安装需重新下载",
                paths: ["~/.yarn/cache/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "pnpm-cache",
                name: "pnpm 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "pnpm 包管理器缓存。删除后项目依赖需重新下载",
                paths: ["~/.pnpm-store/", "~/Library/pnpm/store/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "cocoapods-cache",
                name: "CocoaPods 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "CocoaPods 依赖缓存。删除后下次 pod install 需重新下载",
                paths: ["~/Library/Caches/CocoaPods/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "cargo-cache",
                name: "Cargo 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "Rust Cargo 依赖缓存。删除后下次 cargo build 需重新下载和编译",
                paths: ["~/.cargo/registry/", "~/.cargo/git/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "pip-cache",
                name: "pip 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "Python pip 包缓存。删除后下次 pip install 需重新下载",
                paths: ["~/.cache/pip/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "gradle-cache",
                name: "Gradle 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "Java Gradle 构建缓存。删除后下次构建需重新下载依赖",
                paths: ["~/.gradle/caches/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "maven-cache",
                name: "Maven 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "Java Maven 依赖缓存（~/.m2/repository）。删除后所有 Maven 项目需重新下载依赖",
                paths: ["~/.m2/repository/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "go-mod-cache",
                name: "Go Modules 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "Go 模块依赖缓存。删除后下次 go build 需重新下载",
                paths: ["~/go/pkg/mod/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "composer-cache",
                name: "Composer 缓存",
                category: .packageCache,
                safety: .cautious,
                description: "PHP Composer 依赖缓存。删除后下次 composer install 需重新下载",
                paths: ["~/.composer/cache/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "docker-images",
                name: "Docker 镜像缓存",
                category: .devDependency,
                safety: .cautious,
                description: "Docker 下载的镜像和容器数据，删除后需要重新拉取",
                paths: ["~/Library/Containers/com.docker.docker/Data/vms/0/data/"],
                cleanupType: .trash
            ),

            // MARK: - 开发构建产物
            DirtyRule(
                id: "node-modules",
                name: "node_modules 目录",
                category: .devDependency,
                safety: .cautious,
                description: "Node.js 项目依赖目录，删除后需要重新 npm install",
                paths: ["node_modules/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "pycache",
                name: "Python __pycache__",
                category: .cache,
                safety: .safe,
                description: "Python 字节码缓存文件",
                paths: ["__pycache__/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "swift-build",
                name: "Swift 构建产物",
                category: .buildArtifact,
                safety: .safe,
                description: "SwiftPM 构建的 .build 目录",
                paths: [".build/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "dist-build",
                name: "前端构建产物",
                category: .buildArtifact,
                safety: .safe,
                description: "前端项目构建的 dist 目录",
                paths: ["dist/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "next-build",
                name: "Next.js 构建缓存",
                category: .buildArtifact,
                safety: .safe,
                description: "Next.js 项目构建的 .next 目录",
                paths: [".next/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "cmake-build",
                name: "CMake 构建目录",
                category: .buildArtifact,
                safety: .safe,
                description: "CMake 构建产生的 build 目录",
                paths: ["build/"],
                cleanupType: .trash
            ),

            // MARK: - 系统日志和缓存
            DirtyRule(
                id: "system-logs",
                name: "系统日志",
                category: .systemLog,
                safety: .safe,
                description: "macOS 系统日志文件",
                paths: ["/private/var/log/", "~/Library/Logs/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "user-cache",
                name: "用户缓存",
                category: .cache,
                safety: .safe,
                description: "用户目录下的通用缓存文件",
                paths: ["~/Library/Caches/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "browser-cache",
                name: "浏览器缓存",
                category: .cache,
                safety: .safe,
                description: "Safari/Chrome 等浏览器缓存文件",
                paths: [
                    "~/Library/Caches/com.apple.Safari/",
                    "~/Library/Caches/Google/Chrome/",
                    "~/Library/Caches/com.microsoft.edgemac/"
                ],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "downloads-trash",
                name: "下载目录回收站",
                category: .cache,
                safety: .cautious,
                description: "下载目录中的 .DS_Store 和临时文件",
                paths: ["~/Downloads/.DS_Store"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "ds-store",
                name: ".DS_Store 文件",
                category: .cache,
                safety: .safe,
                description: "macOS 文件夹元数据文件",
                paths: [".DS_Store"],
                cleanupType: .trash
            ),

            // MARK: - 应用残留
            DirtyRule(
                id: "app-support-leftover",
                name: "应用支持目录残留",
                category: .appLeftover,
                safety: .cautious,
                description: "已卸载应用在 ~/Library/Application Support/ 下的残留目录",
                paths: ["~/Library/Application Support/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "app-preferences-leftover",
                name: "应用偏好设置残留",
                category: .appLeftover,
                safety: .cautious,
                description: "已卸载应用在 ~/Library/Preferences/ 下的残留 plist 文件",
                paths: ["~/Library/Preferences/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "app-caches-leftover",
                name: "应用缓存残留",
                category: .appLeftover,
                safety: .cautious,
                description: "已卸载应用在 ~/Library/Caches/ 下的残留目录",
                paths: ["~/Library/Caches/"],
                cleanupType: .trash
            ),

            // MARK: - 其他
            DirtyRule(
                id: "mail-attachments",
                name: "邮件附件缓存",
                category: .cache,
                safety: .cautious,
                description: "Mail.app 下载的附件缓存",
                paths: ["~/Library/Mail/V10/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "spotify-cache",
                name: "Spotify 缓存",
                category: .cache,
                safety: .safe,
                description: "Spotify 音乐流媒体缓存文件",
                paths: ["~/Library/Caches/com.spotify.client/"],
                cleanupType: .trash
            ),
            DirtyRule(
                id: "slack-cache",
                name: "Slack 缓存",
                category: .cache,
                safety: .safe,
                description: "Slack 桌面客户端缓存",
                paths: ["~/Library/Application Support/Slack/Cache/"],
                cleanupType: .trash
            )
        ]
    }
}
