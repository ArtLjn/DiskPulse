import SwiftUI

// 应用页面枚举 - 定义侧边栏导航的页面
enum AppPage: String, CaseIterable {
    case overview = "概览"
    case dirtyData = "脏数据"
    case duplicates = "重复文件"
    case settings = "设置"

    var icon: String {
        switch self {
        case .overview: return "internaldrive"
        case .dirtyData: return "trash.circle"
        case .duplicates: return "doc.on.doc"
        case .settings: return "gearshape"
        }
    }
}

// 主界面 - 侧边栏导航 + 内容区
struct MainView: View {
    @State private var selectedPage: AppPage = .overview
    @State private var hasPermission = FileHelpers.hasFullDiskAccess()
    @StateObject private var scannerVM = ScannerEngine.shared
    @StateObject private var overviewVM = OverviewVM()
    @StateObject private var dirtyDataVM = DirtyDataVM()
    @StateObject private var duplicateVM = DuplicateVM()
    @State private var isScanning = false
    @State private var scanProgressText = ""
    private let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack(spacing: 0) {
            sidebar

            Divider().opacity(0.2)

            contentArea
        }
        .background(Color(red: 0.05, green: 0.07, blue: 0.09))
        .onReceive(timer) { _ in
            hasPermission = FileHelpers.hasFullDiskAccess()
        }
    }

    // 侧边栏
    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            // App 标题
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.18, green: 0.50, blue: 0.97), Color(red: 0.02, green: 0.71, blue: 0.83)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 32, height: 32)
                    Image(systemName: "gauge.with.dots.needle.67percent")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
                Text("DiskPulse")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 16)
            .padding(.top, 20)
            .padding(.bottom, 24)

            // 导航项
            ForEach(AppPage.allCases, id: \.self) { page in
                NavigationItem(page: page, isSelected: selectedPage == page) {
                    selectedPage = page
                }
            }

            Spacer()

            // 扫描进度
            ScanProgressView(state: scannerVM.state)
                .padding(.horizontal, 16)
                .padding(.bottom, 8)

            // 扫描按钮
            Button(action: startScan) {
                HStack(spacing: 8) {
                    Image(systemName: isScanning ? "stop.fill" : "arrow.triangle.2.circlepath")
                        .font(.system(size: 14))
                    Text(isScanning ? scanProgressText : "开始扫描")
                        .font(.system(size: 14, weight: .semibold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    Group {
                        if isScanning {
                            Color.red.opacity(0.8)
                        } else {
                            LinearGradient(
                                colors: [Color(red: 0.18, green: 0.50, blue: 0.97), Color(red: 0.02, green: 0.71, blue: 0.83)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        }
                    }
                )
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .frame(width: 220)
        .background(Color(red: 0.06, green: 0.08, blue: 0.11))
    }

    // 内容区 - 未授权显示权限引导，已授权根据选中页面切换
    private var contentArea: some View {
        Group {
            if !hasPermission {
                PermissionGuideView()
            } else {
                switch selectedPage {
                case .overview:
                    OverviewView(vm: overviewVM)
                case .dirtyData:
                    DirtyDataView(vm: dirtyDataVM)
                case .duplicates:
                    DuplicatesView(vm: duplicateVM)
                case .settings:
                    SettingsView()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // 扫描流程：快速估算 → 脏数据检测 → 重复文件检测
    private func startScan() {
        if isScanning {
            // 取消扫描
            scannerVM.cancel()
            isScanning = false
            scanProgressText = ""
            return
        }

        isScanning = true

        Task {
            // 阶段1：快速估算
            scanProgressText = "快速估算..."
            let estimate = await scannerVM.quickEstimate()

            // 阶段2：脏数据检测
            scanProgressText = "检测脏数据..."
            scannerVM.state = .scanning(currentPath: "脏数据检测中...", progress: 0.4)
            await dirtyDataVM.detect(from: [])

            // 刷新概览数据（从 DirtyDetector 读取已检测的结果）
            await overviewVM.refresh()

            // 阶段3：重复文件检测
            scanProgressText = "检测重复文件..."
            scannerVM.state = .scanning(currentPath: "重复文件检测中...", progress: 0.7)
            await duplicateVM.detect(from: [])

            // 刷新目录空间（缓存）
            scannerVM.state = .scanning(currentPath: "计算目录大小...", progress: 0.9)
            await DirectoryCache.shared.refresh()

            scanProgressText = ""
            isScanning = false
            scannerVM.state = .completed(
                totalSize: estimate,
                dirtySize: DirtyDetector.shared.totalReleasableSize,
                duplicateSize: DuplicateDetector.shared.totalReleasableSize
            )
        }
    }
}

// 导航项 - 侧边栏中的单个导航按钮
struct NavigationItem: View {
    let page: AppPage
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: page.icon)
                    .font(.system(size: 14))
                    .frame(width: 20)

                Text(page.rawValue)
                    .font(.system(size: 14, weight: isSelected ? .semibold : .regular))
            }
            .foregroundColor(isSelected ? .white : .secondary)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(isSelected ? Color(red: 0.18, green: 0.50, blue: 0.97).opacity(0.15) : Color.clear)
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 8)
    }
}
