//
//  ProfileEditViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI
import Combine

// MARK: - ProfileEdit ViewModel

class ProfileEditViewModel: ObservableObject {
    @Published var gender: String = "male"
    @Published var age: Int = 25
    @Published var height: Int = 170
    @Published var weight: Int = 65
    @Published var activityLevel: String = "moderate"
    @Published var mainGoal: String = "maintain"
    @Published var bedtime: Date = Calendar.current.date(from: DateComponents(hour: 22, minute: 0)) ?? Date()
    @Published var wakeTime: Date = Calendar.current.date(from: DateComponents(hour: 7, minute: 0)) ?? Date()
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        // 初始化默认值
    }
    
    func loadCurrentProfile() {
        isLoading = true
        errorMessage = nil
        
        // TODO: 从服务层加载当前用户资料
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // 模拟加载数据
            self.isLoading = false
        }
    }
    
    func saveProfile() {
        isLoading = true
        errorMessage = nil
        
        // TODO: 保存用户资料到服务层
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.isLoading = false
            // 保存成功后的处理
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
}
