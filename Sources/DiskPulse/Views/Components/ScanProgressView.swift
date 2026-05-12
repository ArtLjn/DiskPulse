import SwiftUI

// 扫描进度视图 - 根据扫描状态展示对应的进度指示器
struct ScanProgressView: View {
    let state: ScanState

    var body: some View {
        VStack(spacing: 8) {
            switch state {
            case .idle:
                Text("准备就绪")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)

            case .estimating:
                HStack(spacing: 8) {
                    ProgressView()
                        .scaleEffect(0.7)
                    Text("正在估算可释放空间...")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }

            case .scanning(let path, let progress):
                VStack(spacing: 4) {
                    ProgressView(value: progress)
                        .tint(Color(red: 0.18, green: 0.50, blue: 0.97))
                    Text(path)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                        .truncationMode(.middle)
                }

            case .detectingDuplicates(let progress):
                VStack(spacing: 4) {
                    ProgressView(value: progress)
                        .tint(Color(red: 0.02, green: 0.71, blue: 0.83))
                    Text("检测重复文件 \(Int(progress * 100))%")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }

            case .completed:
                Text("扫描完成")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(.green)

            case .failed(let error):
                Text("扫描失败: \(error)")
                    .font(.system(size: 13))
                    .foregroundColor(.red)

            case .cancelled:
                Text("扫描已取消")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
            }
        }
    }
}
