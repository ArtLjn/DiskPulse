<p align="center">
  <img src="docs/banner.png" alt="DiskPulse Banner" width="640">
</p>

<p align="center">
  <strong>macOS 智能磁盘空间分析工具</strong>
</p>

<p align="center">
  简体中文 | <a href="README.md">English</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/platform-macOS%2014%2B-blue" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Swift-6.0-orange" alt="Swift 6.0">
  <img src="https://img.shields.io/badge/License-MIT-green" alt="MIT License">
  <img src="https://img.shields.io/badge/UI-SwiftUI-blue" alt="SwiftUI">
</p>

## 功能特性

- **磁盘概览** — 实时磁盘容量可视化，环形图展示使用占比，支持目录下钻和多磁盘切换
- **脏数据检测** — 基于规则引擎，内置 30+ 条规则覆盖开发缓存、构建产物、包管理器缓存、系统日志、应用残留等场景
- **重复文件查找** — 渐进式三阶段检测：大小分组 → 首块哈希预筛 → 全文 SHA256 确认
- **安全优先清理** — 每个扫描结果标注安全等级（安全 / 谨慎 / 危险），附带说明，默认删除到回收站
- **原生性能** — 纯 SwiftUI 实现，零第三方依赖，针对 Apple Silicon 优化

## 截图

<p align="center">
  <img src="docs/screenshot-overview.png" alt="磁盘概览" width="700">
</p>

<p align="center">
  <img src="docs/screenshot-dirty-data.png" alt="脏数据检测" width="700">
</p>

## 工作原理

```
扫描流程
─────────────────────────────────────────────

 快速估算 ──▶ 脏数据检测 ──▶ 重复文件检测
 (规则路径,   (30+ 规则 +     (大小 → 哈希 → SHA256
  1-3 秒)     应用残留扫描)    渐进式确认)
```

每条扫描结果都包含：
- 安全等级颜色标记
- 通俗易懂的说明
- 推荐清理操作（移到回收站 / 直接删除）

## 系统要求

- macOS 14.0 (Sonoma) 或更高版本
- Xcode 16.0+
- 完全磁盘访问权限（系统设置 → 隐私与安全性）

## 构建

```bash
git clone https://github.com/ArtLjn/DiskPulse.git
cd DiskPulse
open DiskPulse.xcodeproj
```

通过 Xcode 构建运行（Cmd+R）。首次启动时会提示授予完全磁盘访问权限。

## 架构

```
Sources/
├── DiskPulse/               # UI 层 (SwiftUI)
│   ├── Views/
│   │   ├── Overview/        # 磁盘容量 & 目录下钻
│   │   ├── DirtyData/       # 脏数据卡片 & 清理
│   │   ├── Duplicates/      # 重复文件组 & 文件选择
│   │   └── Components/      # 共享 UI 组件
│   └── DiskPulseApp.swift
└── DiskPulseCore/           # 逻辑层
    ├── Engines/
    │   ├── ScannerEngine    # 文件系统扫描器
    │   ├── DirtyDetector    # 基于规则的脏数据检测
    │   ├── DuplicateDetector# 渐进式重复文件查找
    │   └── CleanerEngine    # 安全清理（回收站支持）
    ├── ViewModels/          # MVVM 视图模型
    ├── Models/              # 数据模型
    └── Utilities/           # 文件工具 & 常量
```

## 关键词

`macOS 磁盘分析` `磁盘清理工具` `重复文件查找` `SwiftUI` `脏数据检测` `存储管理` `macOS 原生应用` `磁盘占用` `缓存清理` `构建产物清理`

## 许可证

[MIT License](LICENSE)
