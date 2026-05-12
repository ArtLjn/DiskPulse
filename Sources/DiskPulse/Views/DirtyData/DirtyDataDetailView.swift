import SwiftUI

// 脏数据详情视图 - 展示单个脏数据项匹配到的具体文件列表
struct DirtyDataDetailView: View {
    let item: DirtyItem
    @State private var files: [URL] = []
    @State private var isLoading = false

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 标题栏：安全等级 + 规则名 + 大小
            HStack {
                SafetyBadge(level: item.safety)
                Text(item.rule.name)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Text(item.sizeDescription)
                    .font(.system(size: 15, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 0.18, green: 0.50, blue: 0.97))
            }

            // 规则描述
            Text(item.rule.description)
                .font(.system(size: 13))
                .foregroundColor(.secondary)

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
