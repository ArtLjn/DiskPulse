import SwiftUI

struct PermissionGuideView: View {
    @State private var hasPermission = FileHelpers.hasFullDiskAccess()
    private let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.shield")
                .font(.system(size: 48))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(red: 0.18, green: 0.50, blue: 0.97), Color(red: 0.02, green: 0.71, blue: 0.83)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Text("需要完全磁盘访问权限")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)

            Text("DiskPulse 需要完全磁盘访问权限才能扫描和分析磁盘上的所有文件。")
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 400)

            VStack(alignment: .leading, spacing: 12) {
                stepRow(number: 1, text: "点击下方按钮打开系统设置")
                stepRow(number: 2, text: "在左侧列表中找到 DiskPulse")
                stepRow(number: 3, text: "勾选「完全磁盘访问权限」")
                stepRow(number: 4, text: "重启 DiskPulse 应用")
            }
            .padding(20)
            .background(Color(red: 0.08, green: 0.10, blue: 0.13))
            .cornerRadius(12)

            Button {
                openPrivacySettings()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "gear")
                    Text("打开系统设置")
                }
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 10)
                .background(
                    LinearGradient(
                        colors: [Color(red: 0.18, green: 0.50, blue: 0.97), Color(red: 0.02, green: 0.71, blue: 0.83)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(8)
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.05, green: 0.07, blue: 0.09))
        .onReceive(timer) { _ in
            hasPermission = FileHelpers.hasFullDiskAccess()
        }
    }

    private func stepRow(number: Int, text: String) -> some View {
        HStack(spacing: 12) {
            Text("\(number)")
                .font(.system(size: 13, weight: .bold, design: .monospaced))
                .foregroundColor(Color(red: 0.18, green: 0.50, blue: 0.97))
                .frame(width: 24, height: 24)
                .background(Color(red: 0.18, green: 0.50, blue: 0.97).opacity(0.15))
                .cornerRadius(12)

            Text(text)
                .font(.system(size: 13))
                .foregroundColor(.secondary)
        }
    }

    private func openPrivacySettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_AllFiles")!
        NSWorkspace.shared.open(url)
    }
}
