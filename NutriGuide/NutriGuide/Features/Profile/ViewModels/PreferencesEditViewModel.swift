//
//  PreferencesEditViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI
import Combine

class PreferencesEditViewModel: ObservableObject {
    @Published var selectedTastes: Set<String> = []
    @Published var selectedDiets: Set<String> = []
    @Published var cookingSkill: String = "beginner"
    @Published var cookingTime: Int = 30
    @Published var budgetLevel: String = "medium"
    @Published var breakfastTime: Date = Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()
    @Published var lunchTime: Date = Calendar.current.date(from: DateComponents(hour: 12, minute: 0)) ?? Date()
    @Published var dinnerTime: Date = Calendar.current.date(from: DateComponents(hour: 18, minute: 0)) ?? Date()
    @Published var isLoading: Bool = false
    
    let tasteOptions = ["甜", "酸", "辣", "咸", "鲜", "苦"]
    let dietaryOptions = ["素食", "无麸质", "低糖", "低盐", "高蛋白", "低脂"]
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        // 初始化默认值
    }
    
    func toggleTaste(_ taste: String) {
        if selectedTastes.contains(taste) {
            selectedTastes.remove(taste)
        } else {
            selectedTastes.insert(taste)
        }
    }
    
    func toggleDiet(_ diet: String) {
        if selectedDiets.contains(diet) {
            selectedDiets.remove(diet)
        } else {
            selectedDiets.insert(diet)
        }
    }
    
    func loadCurrentPreferences() {
        isLoading = true
        
        // 模拟加载当前偏好设置
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // 这里应该从服务加载实际数据
            self.selectedTastes = ["甜", "鲜"]
            self.selectedDiets = ["低糖"]
            self.cookingSkill = "intermediate"
            self.cookingTime = 45
            self.budgetLevel = "medium"
            self.isLoading = false
        }
    }
    
    func savePreferences() {
        isLoading = true
        
        // 模拟保存偏好设置
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // 这里应该调用服务保存数据
            print("保存偏好设置:")
            print("口味偏好: \(self.selectedTastes)")
            print("饮食限制: \(self.selectedDiets)")
            print("烹饪技能: \(self.cookingSkill)")
            print("烹饪时间: \(self.cookingTime)分钟")
            print("预算水平: \(self.budgetLevel)")
            
            self.isLoading = false
        }
    }
}
