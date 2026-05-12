import Foundation

/// 全局常量集合
public enum Constants {
    /// 颜色定义（RGB 0-1 范围）
    public enum Colors {
        // 主背景色 #0d1117
        public static let background = (r: 0.05, g: 0.07, b: 0.09)
        // 卡片背景
        public static let cardBackground = (r: 0.08, g: 0.10, b: 0.13)
        // 侧边栏背景
        public static let sidebarBackground = (r: 0.06, g: 0.08, b: 0.11)
        // 主高亮色 #2F81F7
        public static let accent = (r: 0.18, g: 0.50, b: 0.97)
        // 蓝青高亮 #06b6d4
        public static let cyanHighlight = (r: 0.02, g: 0.71, b: 0.83)
    }

    /// 扫描相关常量
    public enum Scan {
        /// 预估总文件数
        public static let estimatedTotalFiles = 3_000_000
        /// 首块哈希大小（64KB）
        public static let firstBlockHashSize = 64 * 1024
        /// 默认最小重复文件大小（1MB）
        public static let defaultMinimumDuplicateSize: Int64 = 1_048_576
        /// 权限检查间隔
        public static let permissionCheckInterval: TimeInterval = 2.0
    }

    /// UI 相关常量
    public enum UI {
        /// 侧边栏宽度
        public static let sidebarWidth: CGFloat = 220
        /// 最小窗口宽度
        public static let minWindowWidth: CGFloat = 1000
        /// 最小窗口高度
        public static let minWindowHeight: CGFloat = 700
        /// 卡片圆角
        public static let cardCornerRadius: CGFloat = 12
        /// 标签圆角
        public static let chipCornerRadius: CGFloat = 6
    }

    /// 应用信息
    public enum App {
        /// 应用名称
        public static let name = "DiskPulse"
        /// 版本号
        public static let version = "1.0.0"
    }
}
