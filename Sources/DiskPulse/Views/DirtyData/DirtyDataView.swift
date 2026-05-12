import SwiftUI

// 脏数据页面 - 分类筛选 + 脏数据卡片列表 + 详情 Sheet + 清理操作栏
struct DirtyDataView: View {
    @ObservedObject var vm: DirtyDataVM
    @StateObject private var cleanVM = CleanVM()
    @State private var showCleanConfirm = false
    @State private var confirmAction: CleanAction? = nil
    @State private var detailItem: DirtyItem? = nil

    // 清理动作类型
    enum CleanAction {
        case selected
        case safeOnly
    }

    var body: some View {
        VStack(spacing: 0) {
            filterBar

            Divider().opacity(0.2)

            if vm.dirtyItems.isEmpty {
                emptyState
            } else {
                dirtyDataList
            }

            // 底部清理操作栏
            if !vm.dirtyItems.isEmpty {
                cleanActionBar
            }
        }
        // 脏数据详情 Sheet
        .sheet(item: $detailItem) { item in
            DirtyDataDetailView(item: item)
                .frame(width: 480, height: 400)
        }
        // 清理确认对话框
        .alert("确认清理", isPresented: $showCleanConfirm) {
            Button("取消", role: .cancel) {}
            Button("清理") {
                Task { await executeClean() }
            }
        } message: {
            switch confirmAction {
            case .selected:
                Text("将清理 \(vm.selectedItems.count) 个选中项目，共释放 \(ByteCountFormatter.string(fromByteCount: vm.selectedTotalSize, countStyle: .file))")
            case .safeOnly:
                let safeCount = vm.dirtyItems.filter { $0.safety == .safe }.count
                let safeSize = vm.safeReleasableSize
                Text("将清理 \(safeCount) 个安全项目，共释放 \(ByteCountFormatter.string(fromByteCount: safeSize, countStyle: .file))")
            case .none:
                Text("")
            }
        }
        // 清理结果提示
        .alert("清理完成", isPresented: .constant(cleanVM.lastResult != nil && !cleanVM.isCleaning)) {
            Button("好的") {
                cleanVM.lastResult = nil
                // 清理后重新检测
                Task { await vm.detect(from: []) }
            }
        } message: {
            if let result = cleanVM.lastResult {
                Text("成功清理 \(result.successCount) 个项目，释放 \(ByteCountFormatter.string(fromByteCount: result.totalSize, countStyle: .file))")
            }
        }
    }

    // 分类与安全等级筛选栏
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // 分类筛选
                FilterChip(title: "全部", isSelected: vm.selectedCategory == nil) {
                    vm.selectedCategory = nil
                }

                ForEach(vm.availableCategories, id: \.self) { category in
                    FilterChip(title: category.description, isSelected: vm.selectedCategory == category) {
                        vm.selectedCategory = category
                    }
                }

                Divider().frame(height: 20).opacity(0.2)

                // 安全等级筛选
                FilterChip(title: "全部等级", isSelected: vm.selectedSafety == nil) {
                    vm.selectedSafety = nil
                }

                ForEach([SafetyLevel.safe, .cautious, .dangerous], id: \.self) { level in
                    FilterChip(title: "\(level.symbol) \(level.description)", isSelected: vm.selectedSafety == level) {
                        vm.selectedSafety = level
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    // 空状态占位
    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.system(size: 32))
                .foregroundColor(.secondary.opacity(0.4))
            Text("暂无脏数据")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.secondary)
            Text("点击侧边栏「开始扫描」检测脏数据")
                .font(.system(size: 13))
                .foregroundColor(.secondary.opacity(0.6))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // 脏数据卡片列表
    private var dirtyDataList: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                // 全选/取消 + 统计
                HStack {
                    Button(vm.selectedItems.isEmpty ? "全选" : "取消全选") {
                        if vm.selectedItems.isEmpty {
                            vm.selectAll()
                        } else {
                            vm.deselectAll()
                        }
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(Color(red: 0.18, green: 0.50, blue: 0.97))

                    Spacer()

                    if !vm.selectedItems.isEmpty {
                        Text("已选 \(vm.selectedItems.count) 项，共 \(ByteCountFormatter.string(fromByteCount: vm.selectedTotalSize, countStyle: .file))")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.horizontal, 16)

                ForEach(vm.filteredItems) { item in
                    DirtyDataCard(item: item, isSelected: vm.selectedItems.contains(item.id)) {
                        vm.toggleSelection(item.id)
                    }
                    .onTapGesture {
                        detailItem = item
                    }
                }
            }
            .padding(.vertical, 12)
        }
    }

    // 底部清理操作栏
    private var cleanActionBar: some View {
        VStack(spacing: 0) {
            Divider().opacity(0.2)

            HStack(spacing: 12) {
                // 一键清理安全项
                Button(action: {
                    confirmAction = .safeOnly
                    showCleanConfirm = true
                }) {
                    HStack(spacing: 6) {
                        Text("🟢")
                            .font(.system(size: 12))
                        Text("一键清理安全项")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.green.opacity(0.7))
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
                .disabled(cleanVM.isCleaning)

                // 清理选中项
                Button(action: {
                    confirmAction = .selected
                    showCleanConfirm = true
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "trash")
                            .font(.system(size: 12))
                        Text("清理选中 (\(vm.selectedItems.count))")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        vm.selectedItems.isEmpty
                        ? Color.secondary.opacity(0.3)
                        : Color(red: 0.18, green: 0.50, blue: 0.97)
                    )
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
                .disabled(vm.selectedItems.isEmpty || cleanVM.isCleaning)

                Spacer()

                // 清理进度
                if cleanVM.isCleaning {
                    HStack(spacing: 8) {
                        ProgressView()
                            .scaleEffect(0.7)
                        Text("清理中 \(cleanVM.progressDescription)...")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(red: 0.06, green: 0.08, blue: 0.11))
        }
    }

    // 执行清理
    private func executeClean() async {
        switch confirmAction {
        case .selected:
            let items = vm.selectedItemsList
            await cleanVM.clean(items: items)
        case .safeOnly:
            await cleanVM.cleanSafeItems(from: vm.dirtyItems)
        case .none:
            break
        }
        vm.deselectAll()
        confirmAction = nil
    }
}

// 筛选标签 - 可选中/取消的胶囊按钮
struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(isSelected ? .white : .secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(isSelected ? Color(red: 0.18, green: 0.50, blue: 0.97) : Color(red: 0.12, green: 0.14, blue: 0.18))
                .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }
}
