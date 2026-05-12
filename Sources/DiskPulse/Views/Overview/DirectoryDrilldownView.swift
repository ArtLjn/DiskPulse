import SwiftUI

// 目录空间占用视图 - 从 DirectoryCache 读取数据，不重复扫描
struct DirectoryDrilldownView: View {
    @ObservedObject private var cache = DirectoryCache.shared

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("目录空间占用")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)

                Spacer()

                if let lastUpdated = cache.lastUpdated {
                    Text("更新于 \(lastUpdated, style: .relative)")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary.opacity(0.6))
                }
            }

            if cache.isLoading {
                HStack {
                    ProgressView()
                        .scaleEffect(0.7)
                    Text("正在计算目录大小...")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
            } else if cache.directories.isEmpty {
                HStack {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Text("点击「开始扫描」获取目录数据")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
            } else {
                ForEach(cache.directories) { dir in
                    DirectoryRow(dir: dir, totalSize: cache.totalSize)
                }
            }
        }
        .padding(20)
        .background(Color(red: 0.08, green: 0.10, blue: 0.13))
        .cornerRadius(12)
    }
}

// 单行目录展示 - 显示图标、名称、占比进度条和大小
struct DirectoryRow: View {
    let dir: DirectoryCache.DirectoryInfo
    let totalSize: Int64

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "folder.fill")
                .font(.system(size: 14))
                .foregroundColor(Color(red: 0.18, green: 0.50, blue: 0.97))

            Text(dir.name)
                .font(.system(size: 13))
                .foregroundColor(.white)

            Spacer()

            // 占比进度条
            GeometryReader { geo in
                let ratio = totalSize > 0 ? CGFloat(dir.size) / CGFloat(totalSize) : 0
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.secondary.opacity(0.15))
                    .overlay(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(
                                LinearGradient(
                                    colors: [Color(red: 0.18, green: 0.50, blue: 0.97), Color(red: 0.02, green: 0.71, blue: 0.83)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * ratio)
                    }
            }
            .frame(height: 6)
            .frame(maxWidth: 100)

            Text(ByteCountFormatter.string(fromByteCount: dir.size, countStyle: .file))
                .font(.system(size: 12, weight: .medium, design: .monospaced))
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}
