import SwiftUI

// 重复文件页面 - 展示重复文件组与可释放空间 + 清理操作
struct DuplicatesView: View {
    @ObservedObject var vm: DuplicateVM
    @StateObject private var cleanVM = CleanVM()
    @State private var showCleanConfirm = false

    var body: some View {
        VStack(spacing: 0) {
            if vm.duplicateGroups.isEmpty {
                emptyState
            } else {
                duplicateList
            }

            // 底部清理操作栏
            if !vm.duplicateGroups.isEmpty && vm.readyForCleanupCount > 0 {
                cleanActionBar
            }
        }
        .alert("确认清理重复文件", isPresented: $showCleanConfirm) {
            Button("取消", role: .cancel) {}
            Button("清理") {
                Task {
                    await cleanVM.cleanDuplicates(groups: vm.groupsReadyForCleanup)
                    // 清理后重新检测
                    await vm.detect(from: [])
                }
            }
        } message: {
            Text("将清理 \(vm.readyForCleanupCount) 组重复文件，共释放 \(vm.totalReleasableDescription)")
        }
    }

    // 空状态占位
    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "arrow.triangle.2.circlepath")
                .font(.system(size: 32))
                .foregroundColor(.secondary.opacity(0.4))
            Text("暂未检测到重复文件")
                .font(.system(size: 15, weight: .medium))
                .foregroundColor(.secondary)
            Text("点击侧边栏「开始扫描」检测重复文件")
                .font(.system(size: 13))
                .foregroundColor(.secondary.opacity(0.6))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // 重复文件列表
    private var duplicateList: some View {
        ScrollView {
            VStack(spacing: 8) {
                // 可释放空间汇总
                HStack {
                    Text("可释放空间")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(vm.totalReleasableDescription)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(red: 0.18, green: 0.50, blue: 0.97))

                    if vm.readyForCleanupCount > 0 {
                        Text("(\(vm.readyForCleanupCount) 组已选择保留文件)")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary.opacity(0.7))
                    }
                }
                .padding(12)
                .background(Color(red: 0.08, green: 0.10, blue: 0.13))
                .cornerRadius(8)

                ForEach(vm.duplicateGroups) { group in
                    DuplicateGroupCard(group: group, onSetKept: { file in
                        vm.setKeptFile(groupId: group.id, file: file)
                    })
                }
            }
            .padding(16)
        }
    }

    // 底部清理操作栏
    private var cleanActionBar: some View {
        VStack(spacing: 0) {
            Divider().opacity(0.2)

            HStack(spacing: 12) {
                Button(action: {
                    showCleanConfirm = true
                }) {
                    HStack(spacing: 6) {
                        Image(systemName: "trash")
                            .font(.system(size: 12))
                        Text("清理重复文件")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color(red: 0.18, green: 0.50, blue: 0.97))
                    .cornerRadius(8)
                }
                .buttonStyle(.plain)
                .disabled(cleanVM.isCleaning)

                Text("请先点击圆形图标选择要保留的文件")
                    .font(.system(size: 11))
                    .foregroundColor(.secondary.opacity(0.7))

                Spacer()

                if cleanVM.isCleaning {
                    HStack(spacing: 8) {
                        ProgressView()
                            .scaleEffect(0.7)
                        Text("清理中...")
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
}

// 重复文件组卡片 - 展示一组重复文件，支持选择保留文件
struct DuplicateGroupCard: View {
    let group: DuplicateGroup
    let onSetKept: (URL) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("重复文件组")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white)

                if group.isConfirmed {
                    Text("已确认")
                        .font(.system(size: 11))
                        .foregroundColor(.green)
                } else {
                    Text("疑似")
                        .font(.system(size: 11))
                        .foregroundColor(.yellow)
                }

                Spacer()

                Text(group.sizeDescription)
                    .font(.system(size: 13, weight: .semibold, design: .monospaced))
                    .foregroundColor(.secondary)

                Text("x\(group.files.count)")
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundColor(.secondary)
            }

            ForEach(group.files, id: \.self) { file in
                HStack(spacing: 8) {
                    if group.keptFile == file {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                    } else {
                        Button {
                            onSetKept(file)
                        } label: {
                            Image(systemName: "circle")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                    }

                    VStack(alignment: .leading, spacing: 2) {
                        Text(file.path)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                            .truncationMode(.middle)

                        HStack(spacing: 8) {
                            Text(group.sizeDescription)
                                .font(.system(size: 10, design: .monospaced))
                                .foregroundColor(.secondary.opacity(0.7))

                            if let modDate = Self.getFileModifiedDate(file) {
                                Text(modDate)
                                    .font(.system(size: 10))
                                    .foregroundColor(.secondary.opacity(0.7))
                            }
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(Color(red: 0.08, green: 0.10, blue: 0.13))
        .cornerRadius(8)
    }

    // 获取文件的相对修改时间描述
    private static func getFileModifiedDate(_ url: URL) -> String? {
        do {
            let attrs = try FileManager.default.attributesOfItem(atPath: url.path)
            if let date = attrs[.modificationDate] as? Date {
                let formatter = RelativeDateTimeFormatter()
                formatter.unitsStyle = .abbreviated
                return formatter.localizedString(for: date, relativeTo: Date())
            }
        } catch {}
        return nil
    }
}
