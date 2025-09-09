//
//  ProfileViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI
import Combine

// MARK: - Profile ViewModel

class ProfileViewModel: ObservableObject, ProfileViewModelProtocol, ErrorHandleable {
    typealias Input = Void
    typealias Output = Void
    
    @Published var userProfile: UserProfile?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // MARK: - Computed Properties
    
    var hasProfile: Bool {
        return userProfile != nil
    }
    
    var hasPreferences: Bool {
        // 假设用户有偏好设置的逻辑
        return userProfile != nil
    }
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadProfile()
    }
    
    func loadProfile() {
        isLoading = true
        errorMessage = nil
        
        // TODO: 从服务层获取用户资料数据
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.userProfile = nil
            self.isLoading = false
        }
    }
    
    func updateProfile(_ profile: UserProfile) {
        isLoading = true
        errorMessage = nil
        
        // TODO: 更新用户资料到服务层
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.userProfile = profile
            self.isLoading = false
        }
    }
    
    func refreshData() {
        startLoading()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.userProfile = nil
            self.stopLoading()
        }
    }
    
    // MARK: - ViewModelProtocol Methods
    
    func transform(input: Input) -> Output {
        return ()
    }
    
    func onAppear() {
        loadProfile()
    }
    
    func onDisappear() {
        // 清理资源
    }
    
    func onDestroy() {
        cancellables.removeAll()
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    func startLoading() {
        isLoading = true
    }
    
    func stopLoading() {
        isLoading = false
    }
    
    var hasError: Bool {
        return errorMessage != nil
    }
    
    func handleError(_ error: Error) {
        stopLoading()
        errorMessage = error.localizedDescription
    }
    
    func showErrorMessage(_ message: String) {
        stopLoading()
        errorMessage = message
    }
    
    // MARK: - Protocol Methods
    
    func loadUserProfile() {
        loadProfile()
    }
    
    func updateUserProfile(_ profile: UserProfile) {
        updateProfile(profile)
    }
}
