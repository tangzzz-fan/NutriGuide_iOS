//
//  ShoppingView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct ShoppingView: View {
    @StateObject private var viewModel = ShoppingViewModel()
    @State private var showingAddItem = false
    @State private var showingCategoryFilter = false
    @State private var selectedCategory: ShoppingCategory? = nil
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 筛选和统计栏
                filterAndStatsSection
                
                // 购物清单
                if viewModel.filteredItems.isEmpty {
                    emptyStateView
                } else {
                    shoppingListView
                }
            }
            .navigationTitle("购物清单")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        showingCategoryFilter = true
                    }) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .font(.system(size: 18))
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddItem = true
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .medium))
                    }
                }
            }
            .refreshable {
                await viewModel.refreshItems()
            }
        }
        .sheet(isPresented: $showingAddItem) {
            AddShoppingItemView { newItem in
                viewModel.addItem(newItem)
            }
        }
        .actionSheet(isPresented: $showingCategoryFilter) {
            categoryFilterActionSheet
        }
        .onAppear {
            viewModel.loadItems()
        }
        .onChange(of: selectedCategory) { _, category in
            viewModel.filterByCategory(category)
        }
    }
    
    private var filterAndStatsSection: some View {
        VStack(spacing: 12) {
            HStack {
                // 统计信息
                HStack(spacing: 16) {
                    StatsBadge(
                        title: "总计",
                        value: "\(viewModel.shoppingItems.count)",
                        color: .blue
                    )
                    
                    StatsBadge(
                        title: "已购买",
                        value: "\(viewModel.completedItemsCount)",
                        color: .green
                    )
                    
                    StatsBadge(
                        title: "待购买",
                        value: "\(viewModel.pendingItemsCount)",
                        color: .orange
                    )
                }
                
                Spacer()
                
                // 清除已完成按钮
                if viewModel.completedItemsCount > 0 {
                    Button("清除已完成") {
                        viewModel.clearCompletedItems()
                    }
                    .font(.appCaption)
                    .foregroundColor(.red)
                }
            }
            .padding(.horizontal, 16)
            
            // 当前筛选状态
            if let category = selectedCategory {
                HStack {
                    Text("筛选: \(category.displayName)")
                        .font(.appCaption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Button("清除筛选") {
                        selectedCategory = nil
                    }
                    .font(.appCaption)
                    .foregroundColor(.blue)
                }
                .padding(.horizontal, 16)
            }
            
            Divider()
        }
        .background(Color(.systemBackground))
    }
    
    private var shoppingListView: some View {
        List {
            ForEach(viewModel.groupedItems.keys.sorted(by: { $0.rawValue < $1.rawValue }), id: \.self) { category in
                if let items = viewModel.groupedItems[category], !items.isEmpty {
                    Section(header: categoryHeader(category)) {
                        ForEach(items, id: \.id) { item in
                            ShoppingItemRow(
                                item: item,
                                onToggle: {
                                    viewModel.toggleItemCompletion(item)
                                },
                                onDelete: {
                                    viewModel.deleteItem(item)
                                },
                                onEdit: { updatedItem in
                                    viewModel.updateItem(updatedItem)
                                }
                            )
                        }
                    }
                }
            }
        }
        .listStyle(PlainListStyle())
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "cart.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("购物清单为空")
                .font(.appTitle3)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Text("点击右上角的 + 按钮添加购物项目")
                .font(.appBody)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("添加购物项目") {
                showingAddItem = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.primaryGreen)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
    
    private func categoryHeader(_ category: ShoppingCategory) -> some View {
        HStack {
            Image(systemName: category.icon)
                .font(.system(size: 14))
                .foregroundColor(category.color)
            
            Text(category.displayName)
                .font(.appHeadline)
                .fontWeight(.semibold)
            
            Spacer()
            
            Text("\(viewModel.groupedItems[category]?.count ?? 0) 项")
                .font(.appCaption)
                .foregroundColor(.secondary)
        }
    }
    
    private var categoryFilterActionSheet: ActionSheet {
        let buttons = ShoppingCategory.allCases.map { category in
            ActionSheet.Button.default(Text(category.displayName)) {
                selectedCategory = category
            }
        }
        
        let allButtons = [
            ActionSheet.Button.default(Text("全部")) {
                selectedCategory = nil
            }
        ] + buttons + [ActionSheet.Button.cancel()]
        
        return ActionSheet(
            title: Text("选择分类"),
            message: Text("筛选购物清单"),
            buttons: allButtons
        )
    }
}

// MARK: - Stats Badge
struct StatsBadge: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.appBody)
                .fontWeight(.semibold)
                .foregroundColor(color)
            
            Text(title)
                .font(.appCaption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Shopping Item Row
struct ShoppingItemRow: View {
    let item: ShoppingItem
    let onToggle: () -> Void
    let onDelete: () -> Void
    let onEdit: (ShoppingItem) -> Void
    
    @State private var showingEditSheet = false
    
    var body: some View {
        HStack(spacing: 12) {
            // 完成状态按钮
            Button(action: onToggle) {
                Image(systemName: item.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(item.isCompleted ? .green : .gray)
            }
            .buttonStyle(PlainButtonStyle())
            
            // 商品信息
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(item.name)
                        .font(.appBody)
                        .fontWeight(.medium)
                        .foregroundColor(item.isCompleted ? .secondary : .primary)
                        .strikethrough(item.isCompleted)
                    
                    Spacer()
                    
                    if let quantity = item.quantity, quantity > 1 {
                        Text("x\(quantity)")
                            .font(.appCaption)
                            .foregroundColor(.secondary)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(.systemGray5))
                            .cornerRadius(4)
                    }
                }
                
                if let note = item.note, !note.isEmpty {
                    Text(note)
                        .font(.appCaption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }
            
            // 分类图标
            Image(systemName: item.category.icon)
                .font(.system(size: 14))
                .foregroundColor(item.category.color)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .onTapGesture {
            showingEditSheet = true
        }
        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button("删除", role: .destructive) {
                onDelete()
            }
            
            Button("编辑") {
                showingEditSheet = true
            }
            .tint(.blue)
        }
        .sheet(isPresented: $showingEditSheet) {
            EditShoppingItemView(item: item) { updatedItem in
                onEdit(updatedItem)
            }
        }
    }
}

// MARK: - Placeholder Views
struct AddShoppingItemView: View {
    let onSave: (ShoppingItem) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var name = ""
    @State private var quantity = 1
    @State private var note = ""
    @State private var selectedCategory = ShoppingCategory.vegetables
    
    var body: some View {
        NavigationView {
            Form {
                Section("商品信息") {
                    TextField("商品名称", text: $name)
                    
                    Stepper("数量: \(quantity)", value: $quantity, in: 1...99)
                    
                    Picker("分类", selection: $selectedCategory) {
                        ForEach(ShoppingCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                    .foregroundColor(category.color)
                                Text(category.displayName)
                            }
                            .tag(category)
                        }
                    }
                }
                
                Section("备注") {
                    TextField("添加备注（可选）", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("添加商品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        let newItem = ShoppingItem(
                            id: UUID().uuidString,
                            name: name,
                            category: selectedCategory,
                            quantity: quantity > 1 ? quantity : nil,
                            note: note.isEmpty ? nil : note,
                            isCompleted: false,
                            createdAt: Date()
                        )
                        onSave(newItem)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

struct EditShoppingItemView: View {
    let item: ShoppingItem
    let onSave: (ShoppingItem) -> Void
    @Environment(\.dismiss) private var dismiss
    
    @State private var name: String
    @State private var quantity: Int
    @State private var note: String
    @State private var selectedCategory: ShoppingCategory
    
    init(item: ShoppingItem, onSave: @escaping (ShoppingItem) -> Void) {
        self.item = item
        self.onSave = onSave
        self._name = State(initialValue: item.name)
        self._quantity = State(initialValue: item.quantity ?? 1)
        self._note = State(initialValue: item.note ?? "")
        self._selectedCategory = State(initialValue: item.category)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section("商品信息") {
                    TextField("商品名称", text: $name)
                    
                    Stepper("数量: \(quantity)", value: $quantity, in: 1...99)
                    
                    Picker("分类", selection: $selectedCategory) {
                        ForEach(ShoppingCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                    .foregroundColor(category.color)
                                Text(category.displayName)
                            }
                            .tag(category)
                        }
                    }
                }
                
                Section("备注") {
                    TextField("添加备注（可选）", text: $note, axis: .vertical)
                        .lineLimit(3...6)
                }
            }
            .navigationTitle("编辑商品")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        let updatedItem = ShoppingItem(
                            id: item.id,
                            name: name,
                            category: selectedCategory,
                            quantity: quantity > 1 ? quantity : nil,
                            note: note.isEmpty ? nil : note,
                            isCompleted: item.isCompleted,
                            createdAt: item.createdAt
                        )
                        onSave(updatedItem)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}

#Preview {
    ShoppingView()
}
