import SwiftUI

// 文件大小徽章 - 等宽字体展示，支持高亮模式
struct SizeBadge: View {
    let size: String
    var highlighted: Bool = false

    var body: some View {
        Text(size)
            .font(.system(size: 13, weight: highlighted ? .bold : .medium, design: .monospaced))
            .foregroundColor(highlighted ? Color(red: 0.18, green: 0.50, blue: 0.97) : .secondary)
    }
}
