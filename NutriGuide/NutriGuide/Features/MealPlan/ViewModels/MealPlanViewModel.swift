//
//  MealPlanViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI
import Foundation

// MARK: - MealPlan ViewModel

@MainActor
class MealPlanViewModel: ObservableObject, @preconcurrency MealPlanViewModelProtocol, ErrorHandleable, LifecycleManageable, @preconcurrency LoadingStateManageable {
    typealias Input = Void
    typealias Output = Void
    
    @Published var selectedDate: Date = Date()
    @Published var mealPlans: [MealPlan] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var weeklyPlan: WeeklyMealPlan?
    
    // 当前周的日期数组
    @Published var weekDates: [Date] = []
    
    init() {
        setupWeekDates()
    }
    
    // MARK: - Public Methods
    
    nonisolated func loadMealPlans() {
        Task { @MainActor in
            isLoading = true
            errorMessage = nil
            
            // TODO: 从服务层获取膳食计划数据
            try? await Task.sleep(nanoseconds: 500_000_000)
            
            await MainActor.run {
                self.mealPlans = []
                self.isLoading = false
            }
        }
    }
    
    nonisolated func loadMealPlans(for date: Date) {
        Task { @MainActor in
            selectedDate = date
            loadMealPlans()
        }
    }
    
    func refreshData() async {
        await MainActor.run {
            isLoading = true
            errorMessage = nil
        }
        
        // TODO: 从服务层刷新膳食计划数据
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        await MainActor.run {
            self.mealPlans = []
            self.isLoading = false
        }
    }
    
    nonisolated func refreshMealPlans(for date: Date) async {
        Task { @MainActor in
            selectedDate = date
            await refreshData()
        }
    }
    
    nonisolated func addMealPlan(_ mealPlan: MealPlan) {
        Task { @MainActor in
            mealPlans.append(mealPlan)
            // 按时间排序
            mealPlans.sort { $0.scheduledTime < $1.scheduledTime }
        }
    }
    
    nonisolated func deleteMealPlan(_ mealPlan: MealPlan) {
        Task { @MainActor in
            mealPlans.removeAll { $0.id == mealPlan.id }
        }
    }
    
    nonisolated func updateMealPlan(_ mealPlan: MealPlan) {
        Task { @MainActor in
            if let index = mealPlans.firstIndex(where: { $0.id == mealPlan.id }) {
                mealPlans[index] = mealPlan
            }
        }
    }
    
    // MARK: - ViewModelProtocol Methods
    
    nonisolated func transform(input: Input) -> Output {
        return ()
    }
    
    nonisolated func onAppear() {
        loadMealPlans()
    }
    
    nonisolated func onDisappear() {
        // 清理资源
    }
    
    nonisolated func onDestroy() {
        // 清理资源
    }
    
    nonisolated func clearError() {
        Task { @MainActor in
            errorMessage = nil
        }
    }
    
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
    
    // MARK: - Private Methods
    
    nonisolated func loadWeeklyPlan() {
        // TODO: 实现周计划加载
        Task { @MainActor in
            weeklyPlan = nil
        }
    }
    
    nonisolated func generateNewPlan() {
        // TODO: 实现新计划生成
    }
    
    nonisolated func replaceRecipe(_ oldRecipe: Recipe, with newRecipe: Recipe) {
        // TODO: 实现食谱替换
    }
    
    // MARK: - Private Methods
    
    private func setupWeekDates() {
        let calendar = Calendar.current
        let today = Date()
        
        // 获取本周的开始日期（周一）
        let weekday = calendar.component(.weekday, from: today)
        let daysFromMonday = (weekday + 5) % 7 // 转换为周一开始
        
        guard let startOfWeek = calendar.date(byAdding: .day, value: -daysFromMonday, to: today) else {
            return
        }
        
        // 生成本周7天的日期
        weekDates = (0..<7).compactMap { dayOffset in
            calendar.date(byAdding: .day, value: dayOffset, to: startOfWeek)
        }
    }
}
