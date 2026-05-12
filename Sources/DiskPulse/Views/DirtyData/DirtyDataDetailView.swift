import SwiftUI

// 脏数据详情视图 - 展示单个脏数据项匹配到的具体文件列表
struct DirtyDataDetailView: View {
    let item: DirtyItem
    @Environment(\.dismiss) private var dismiss
    @State private var files: [URL] = []
    @State private var isLoading = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题栏：安全等级 + 规则名 + 大小 + 关闭按钮
            HStack {
                SafetyBadge(level: item.safety)
                Text(item.rule.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Text(item.sizeDescription)
                    .font(.system(size: 15, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0.18, green: 0.50, blue: 0.97))
                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }

            // 规则描述
            Text(item.rule.description)
                .font(.system(size: 13))
                .foregroundColor(.secondary)

            // 安全等级判定理由
            HStack(spacing: 6) {
                Image(systemName: "info.circle")
                    .font(.system(size: 11))
                    .foregroundColor(Color(red: 0.18, green: 0.50, blue: 0.97))
                Text(safetyReason)
                    .font(.system(size: 12))
                    .foregroundColor(Color(red: 0.18, green: 0.50, blue: 0.97).opacity(0.8))
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(red: 0.18, green: 0.50, blue: 0.97).opacity(0.06))
            .cornerRadius(6)

            Divider().opacity(0.2)

            // 匹配文件列表标题
            Text("匹配的文件/目录")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.secondary)

            if isLoading {
                ProgressView()
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 4) {
                        ForEach(files, id: \.self) { file in
                            HStack(spacing: 8) {
                                Image(systemName: FileHelpers.isDirectory(file) ? "folder.fill" : "doc.fill")
                                    .font(.system(size: 11))
                                    .foregroundColor(.secondary)
                                Text(file.path)
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundColor(.secondary)
                                    .lineLimit(1)
                                    .truncationMode(.middle)
                            }
                        }
                    }
                }
                .frame(maxHeight: 300)
            }
        }
        .padding(20)
        .background(Color(red: 0.08, green: 0.10, blue: 0.13))
        .cornerRadius(12)
        .task {
            await loadFiles()
        }
    }

    // 安全等级判定理由
    private var safetyReason: String {
        switch item.safety {
        case .safe:
            return "判定为安全：此类数据为可自动再生的缓存或构建产物，删除后不影响正常使用"
        case .cautious:
            return "判定为谨慎：删除后需要重新下载或重新构建，建议确认不再需要后再清理"
        case .dangerous:
            return "判定为危险：此类数据涉及用户文件或系统配置，删除后可能造成不可逆影响"
        }
    }

    // 加载匹配到的文件列表
    private func loadFiles() async {
        isLoading = true
        defer { isLoading = false }

        let path = item.path
        if FileHelpers.isDirectory(path) {
            do {
                let contents = try FileManager.default.contentsOfDirectory(
                    at: path,
                    includingPropertiesForKeys: [.isDirectoryKey],
                    options: .skipsHiddenFiles
                )
                files = Array(contents.prefix(50)) // 最多显示 50 个
            } catch {
                files = [path]
            }
        } else {
            files = [path]
        }
    }
}
