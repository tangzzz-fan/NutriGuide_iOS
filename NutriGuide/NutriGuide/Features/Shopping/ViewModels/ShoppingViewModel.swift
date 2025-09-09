//
//  ShoppingViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI
import Foundation

// MARK: - Shopping ViewModel

@MainActor
class ShoppingViewModel: ObservableObject, @preconcurrency ShoppingViewModelProtocol, ErrorHandleable, LifecycleManageable, @preconcurrency LoadingStateManageable, ViewModelProtocol {
    typealias Input = Void
    typealias Output = Void
    
    @Published var shoppingItems: [ShoppingItem] = []
    @Published var filteredItems: [ShoppingItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var shoppingList: ShoppingList?
    @Published var cart: Cart = Cart(id: UUID().uuidString, items: [], total: 0.0)
    
    private var currentFilter: ShoppingCategory?
    
    // MARK: - Computed Properties
    
    var completedItemsCount: Int {
        shoppingItems.filter { $0.isCompleted }.count
    }
    
    var pendingItemsCount: Int {
        shoppingItems.filter { !$0.isCompleted }.count
    }
    
    var groupedItems: [ShoppingCategory: [ShoppingItem]] {
        Dictionary(grouping: filteredItems) { $0.category }
    }
    
    // MARK: - Initialization
    
    init() {
        loadItems()
    }
    
    // MARK: - Public Methods
    
    func loadItems() {
        isLoading = true
        errorMessage = nil
        
        // 模拟网络请求延迟
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.shoppingItems = self.generateSampleItems()
            self.applyCurrentFilter()
            self.isLoading = false
        }
    }
    
    func refreshItems() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        // 模拟网络刷新
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        await MainActor.run {
            self.shoppingItems = self.generateSampleItems()
            self.applyCurrentFilter()
            self.isLoading = false
        }
    }
    
    func addItem(_ item: ShoppingItem) {
        shoppingItems.append(item)
        sortItems()
        applyCurrentFilter()
    }
    
    func updateItem(_ item: ShoppingItem) {
        if let index = shoppingItems.firstIndex(where: { $0.id == item.id }) {
            shoppingItems[index] = item
            sortItems()
            applyCurrentFilter()
        }
    }
    
    func deleteItem(_ item: ShoppingItem) {
        shoppingItems.removeAll { $0.id == item.id }
        applyCurrentFilter()
    }
    
    func toggleItemCompletion(_ item: ShoppingItem) {
        if let index = shoppingItems.firstIndex(where: { $0.id == item.id }) {
            shoppingItems[index].isCompleted.toggle()
            sortItems()
            applyCurrentFilter()
        }
    }
    
    func clearCompletedItems() {
        shoppingItems.removeAll { $0.isCompleted }
        applyCurrentFilter()
    }
    
    // MARK: - ShoppingViewModelProtocol Methods
    
    func loadShoppingList() {
        // 实现加载购物清单逻辑
        let estimatedTotal = shoppingItems.reduce(0.0) { total, item in
            // 假设每个商品有一个估算价格
            return total + 10.0 // 临时价格
        }
        shoppingList = ShoppingList(
            id: UUID().uuidString,
            name: "我的购物清单",
            items: shoppingItems,
            estimatedTotal: estimatedTotal,
            createdAt: Date()
        )
    }
    
    func addToCart(_ item: CartItem) {
        cart.items.append(item)
        cart.total += item.price * Double(item.quantity)
    }
    
    func removeFromCart(_ itemId: String) {
        if let index = cart.items.firstIndex(where: { $0.id == itemId }) {
            let item = cart.items[index]
            cart.total -= item.price * Double(item.quantity)
            cart.items.remove(at: index)
        }
    }
    
    func checkout() {
        // 实现结账逻辑
        cart.items.removeAll()
        cart.total = 0.0
    }
    
    func filterByCategory(_ category: ShoppingCategory?) {
        currentFilter = category
        applyCurrentFilter()
    }
    
    // MARK: - Private Methods
    
    private func applyCurrentFilter() {
        if let category = currentFilter {
            filteredItems = shoppingItems.filter { $0.category == category }
        } else {
            filteredItems = shoppingItems
        }
    }
    
    private func sortItems() {
        shoppingItems.sort { item1, item2 in
            // 未完成的项目排在前面
            if item1.isCompleted != item2.isCompleted {
                return !item1.isCompleted
            }
            // 按创建时间排序
            return item1.createdAt > item2.createdAt
        }
    }
    
    private func generateSampleItems() -> [ShoppingItem] {
        // TODO: 从服务层获取购物清单数据
        return []
    }
    
    // MARK: - Protocol Implementations
    
    // ErrorHandleable
    var hasError: Bool {
        return errorMessage != nil
    }
    
    nonisolated func handleError(_ error: Error) {
        Task { @MainActor in
            stopLoading()
            errorMessage = error.localizedDescription
        }
    }
    
    nonisolated func showErrorMessage(_ message: String) {
        Task { @MainActor in
            stopLoading()
            errorMessage = message
        }
    }
    
    nonisolated func clearError() {
        Task { @MainActor in
            errorMessage = nil
        }
    }
    
    // LoadingStateManageable
    nonisolated func startLoading() {
        Task { @MainActor in
            isLoading = true
        }
    }
    
    nonisolated func stopLoading() {
        Task { @MainActor in
            isLoading = false
        }
    }
    
    // LifecycleManageable & ViewModelProtocol
    nonisolated func transform(input: Input) -> Output {
        return ()
    }
    
    nonisolated func onAppear() {
        Task { @MainActor in
            loadItems()
        }
    }
    
    nonisolated func onDisappear() {
        // 清理资源
    }
    
    nonisolated func onDestroy() {
        // 销毁时清理
    }
}
