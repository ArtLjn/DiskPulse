import SwiftUI

// 安全等级徽章 - 以颜色和图标直观展示清理风险
struct SafetyBadge: View {
    let level: SafetyLevel

    var body: some View {
        HStack(spacing: 4) {
            Text(level.symbol)
                .font(.system(size: 10))
            Text(level.description)
                .font(.system(size: 11, weight: .medium))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 3)
        .background(backgroundColor.opacity(0.15))
        .foregroundColor(foregroundColor)
        .cornerRadius(4)
    }

    private var backgroundColor: Color {
        switch level {
        case .safe: return .green
        case .cautious: return .yellow
        case .dangerous: return .red
        }
    }

    private var foregroundColor: Color {
        switch level {
        case .safe: return .green
        case .cautious: return .yellow
        case .dangerous: return .red
        }
    }
}
