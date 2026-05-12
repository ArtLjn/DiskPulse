import SwiftUI

// 多磁盘切换视图 - 展示系统挂载的所有磁盘卷，支持选中切换
struct VolumeSwitcherView: View {
    @State private var volumes: [VolumeInfo] = []
    @State private var selectedVolume: URL?

    // 磁盘卷信息数据模型
    struct VolumeInfo: Identifiable {
        let id = UUID()
        let url: URL
        let name: String
        let totalSize: Int64
        let freeSize: Int64
        let isStartup: Bool
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("磁盘")
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.secondary)

            ForEach(volumes) { volume in
                Button {
                    selectedVolume = volume.url
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: volume.isStartup ? "internaldrive" : "externaldrive")
                            .font(.system(size: 12))
                            .foregroundColor(selectedVolume == volume.url ? Color(red: 0.18, green: 0.50, blue: 0.97) : .secondary)

                        Text(volume.name)
                            .font(.system(size: 12))
                            .foregroundColor(selectedVolume == volume.url ? .white : .secondary)

                        Spacer()

                        Text(ByteCountFormatter.string(fromByteCount: volume.freeSize, countStyle: .file))
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(selectedVolume == volume.url ? Color(red: 0.18, green: 0.50, blue: 0.97).opacity(0.1) : Color.clear)
                    .cornerRadius(4)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(20)
        .background(Color(red: 0.08, green: 0.10, blue: 0.13))
        .cornerRadius(12)
        .onAppear {
            loadVolumes()
        }
    }

    // 加载系统所有挂载的磁盘卷信息
    private func loadVolumes() {
        let fileManager = FileManager.default
        let volumeURLs = fileManager.mountedVolumeURLs(
            includingResourceValuesForKeys: [
                .volumeTotalCapacityKey,
                .volumeAvailableCapacityForImportantUsageKey,
                .volumeNameKey
            ],
            options: []
        ) ?? []

        var result: [VolumeInfo] = []

        // 判断是否为系统启动磁盘
        let startupVolumePath = fileManager.homeDirectoryForCurrentUser
            .deletingLastPathComponent()
            .path

        for url in volumeURLs {
            let values = try? url.resourceValues(forKeys: [
                .volumeTotalCapacityKey,
                .volumeAvailableCapacityForImportantUsageKey,
                .volumeNameKey
            ])

            let name = values?.volumeName ?? url.lastPathComponent
            let totalSize = Int64(values?.volumeTotalCapacity ?? 0)
            let freeSize = Int64(values?.volumeAvailableCapacityForImportantUsage ?? 0)
            let isStartup = url.path == startupVolumePath

            // 过滤掉零容量的虚拟卷
            guard totalSize > 0 else { continue }

            result.append(VolumeInfo(url: url, name: name, totalSize: totalSize, freeSize: freeSize, isStartup: isStartup))
        }

        volumes = result
        selectedVolume = volumes.first?.url
    }
}
