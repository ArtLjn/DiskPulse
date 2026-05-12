import Foundation

// 脏数据视图模型 - 提供脏数据检测、筛选与批量选择功能
@MainActor
public class DirtyDataVM: ObservableObject {
    @Published public var dirtyItems: [DirtyItem] = []
    @Published public var selectedCategory: DirtyCategory? = nil
    @Published public var selectedSafety: SafetyLevel? = nil
    @Published public var selectedItems: Set<String> = []
    @Published public var isDetecting: Bool = false

    private let detector = DirtyDetector.shared

    public init() {}

    /// 执行脏数据检测
    public func detect(from files: [URL]) async {
        isDetecting = true
        defer { isDetecting = false }

        let items = await detector.detect(from: files)
        dirtyItems = items
    }

    /// 按分类与安全等级筛选后的脏数据列表（按大小降序）
    public var filteredItems: [DirtyItem] {
        var items = dirtyItems

        if let category = selectedCategory {
            items = items.filter { $0.category == category }
        }
        if let safety = selectedSafety {
            items = items.filter { $0.safety == safety }
        }

        return items.sorted { $0.size > $1.size }
    }

    // MARK: - 选择操作

    public func toggleSelection(_ itemId: String) {
        if selectedItems.contains(itemId) {
            selectedItems.remove(itemId)
        } else {
            selectedItems.insert(itemId)
        }
    }

    public func selectAll() {
        selectedItems = Set(filteredItems.map { $0.id })
    }

    public func deselectAll() {
        selectedItems.removeAll()
    }

    /// 仅选中安全等级为 safe 的项
    public func selectSafeItems() {
        selectedItems = Set(dirtyItems.filter { $0.safety == .safe }.map { $0.id })
    }

    // MARK: - 统计属性

    /// 已选中项的总大小
    public var selectedTotalSize: Int64 {
        dirtyItems.filter { selectedItems.contains($0.id) }.reduce(0) { $0 + $1.size }
    }

    /// 已选中项的列表
    public var selectedItemsList: [DirtyItem] {
        dirtyItems.filter { selectedItems.contains($0.id) }
    }

    /// 总可释放空间
    public var totalReleasableSize: Int64 {
        detector.totalReleasableSize
    }

    /// 安全可释放空间
    public var safeReleasableSize: Int64 {
        detector.safeReleasableSize
    }

    /// 当前数据中包含的分类列表
    public var availableCategories: [DirtyCategory] {
        let categories = Set(dirtyItems.map { $0.category })
        return DirtyCategory.allCases.filter { categories.contains($0) }
    }
}
