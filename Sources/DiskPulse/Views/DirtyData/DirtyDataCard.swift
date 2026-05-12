import SwiftUI

// 脏数据卡片 - 展示单个脏数据项的信息与选择状态
struct DirtyDataCard: View {
    let item: DirtyItem
    let isSelected: Bool
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // dangerous 项禁止选择，显示锁定图标
            if item.safety == .dangerous {
                Image(systemName: "lock.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.red.opacity(0.5))
            } else {
                Button(action: onToggle) {
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 18))
                        .foregroundColor(isSelected ? Color(red: 0.18, green: 0.50, blue: 0.97) : .secondary)
                }
                .buttonStyle(.plain)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 8) {
                    Text(item.rule.name)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white)

                    SafetyBadge(level: item.safety)
                }

                Text(item.rule.description)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            Spacer()

            Text(item.sizeDescription)
                .font(.system(size: 15, weight: .semibold, design: .monospaced))
                .foregroundColor(.white)
        }
        .padding(12)
        .background(isSelected ? Color(red: 0.18, green: 0.50, blue: 0.97).opacity(0.08) : Color(red: 0.08, green: 0.10, blue: 0.13))
        .cornerRadius(8)
    }
}
