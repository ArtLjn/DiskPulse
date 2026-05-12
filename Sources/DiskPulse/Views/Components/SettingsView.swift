import SwiftUI

struct SettingsView: View {
    @AppStorage("minimumDuplicateSize") private var minimumDuplicateSize: Double = 1.0
    @AppStorage("skipHiddenFiles") private var skipHiddenFiles: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("设置")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)

            // 重复文件检测设置
            VStack(alignment: .leading, spacing: 12) {
                Text("重复文件检测")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)

                HStack(spacing: 12) {
                    Text("最小文件大小")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)

                    Slider(value: $minimumDuplicateSize, in: 0.1...10, step: 0.1)
                        .tint(Color(red: 0.18, green: 0.50, blue: 0.97))

                    Text(String(format: "%.1f MB", minimumDuplicateSize))
                        .font(.system(size: 13, weight: .medium, design: .monospaced))
                        .foregroundColor(.white)
                        .frame(width: 70, alignment: .trailing)
                }
            }
            .padding(16)
            .background(Color(red: 0.08, green: 0.10, blue: 0.13))
            .cornerRadius(10)

            // 扫描设置
            VStack(alignment: .leading, spacing: 12) {
                Text("扫描设置")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.white)

                Toggle(isOn: $skipHiddenFiles) {
                    Text("跳过隐藏文件")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                }
                .toggleStyle(.switch)
                .tint(Color(red: 0.18, green: 0.50, blue: 0.97))
            }
            .padding(16)
            .background(Color(red: 0.08, green: 0.10, blue: 0.13))
            .cornerRadius(10)

            Spacer()
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(red: 0.05, green: 0.07, blue: 0.09))
    }
}
