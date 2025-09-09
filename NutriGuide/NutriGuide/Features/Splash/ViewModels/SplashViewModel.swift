//
//  SplashViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import Foundation
import Combine

// MARK: - ViewModel Implementation
class SplashViewModel: ObservableObject, SplashViewModelProtocol, ErrorHandleable {
    typealias Input = Void
    typealias Output = Void
    
    @Published var isLoading = true
    @Published var shouldNavigateToMain = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        startInitialization()
    }
    
    func startInitialization() {
        isLoading = true
        errorMessage = nil
        
        // TODO: 实现应用初始化逻辑
        // - 检查用户登录状态
        // - 加载必要的配置数据
        // - 验证网络连接
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.isLoading = false
            self.shouldNavigateToMain = true
        }
    }
    
    // MARK: - ViewModelProtocol Methods
    
    func transform(input: Input) -> Output {
        return ()
    }
    
    func onAppear() {
        startInitialization()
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
}
