import SwiftUI
import Charts

// 概览页面 - 展示磁盘容量信息与可释放空间汇总
struct OverviewView: View {
    @ObservedObject var vm: OverviewVM

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                diskCapacityCard
                releasableSpaceCard
                VolumeSwitcherView()
                DirectoryDrilldownView()
            }
            .padding(24)
        }
        .task {
            // 仅在首次加载时刷新磁盘容量，脏数据由扫描流程驱动
            await vm.refreshDiskInfo()
        }
    }

    // 磁盘容量卡片
    private var diskCapacityCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("磁盘容量")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)

            HStack(spacing: 24) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("总容量")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text(vm.totalCapacityDescription)
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("已使用")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text(vm.usedSpaceDescription)
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(red: 0.18, green: 0.50, blue: 0.97))
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("可用")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Text(vm.freeSpaceDescription)
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundColor(.green)
                }

                Spacer()

                // Apple Charts 环形图展示使用占比
                ZStack {
                    Chart {
                        SectorMark(
                            angle: .value("已使用", vm.usedSpace),
                            innerRadius: .ratio(0.6),
                            angularInset: 2
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(red: 0.18, green: 0.50, blue: 0.97), Color(red: 0.02, green: 0.71, blue: 0.83)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        SectorMark(
                            angle: .value("可用", vm.freeSpace),
                            innerRadius: .ratio(0.6),
                            angularInset: 2
                        )
                        .foregroundStyle(Color.secondary.opacity(0.15))
                    }
                    .frame(width: 80, height: 80)
                    .chartLegend(.hidden)

                    Text("\(Int(vm.usagePercentage * 100))%")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                }
            }

            // 使用率进度条
            ProgressView(value: vm.usagePercentage)
                .tint(Color(red: 0.18, green: 0.50, blue: 0.97))
        }
        .padding(20)
        .background(Color(red: 0.08, green: 0.10, blue: 0.13))
        .cornerRadius(12)
    }

    // 可释放空间卡片
    private var releasableSpaceCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("可释放空间")
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(.white)

            HStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("🟢")
                            .font(.system(size: 12))
                        Text("安全可释放")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                    Text(vm.safeReleasableDescription)
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(.green)
                }

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("🟡")
                            .font(.system(size: 12))
                        Text("谨慎可释放")
                            .font(.system(size: 13))
                            .foregroundColor(.secondary)
                    }
                    Text(vm.cautiousReleasableDescription)
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundColor(.yellow)
                }

                Spacer()
            }
        }
        .padding(20)
        .background(Color(red: 0.08, green: 0.10, blue: 0.13))
        .cornerRadius(12)
    }
}
