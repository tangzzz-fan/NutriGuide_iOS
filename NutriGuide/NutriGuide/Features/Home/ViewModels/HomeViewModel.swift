//
//  HomeViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import Foundation
import Combine
import SwiftUI

// MARK: - ViewModel Implementation
class HomeViewModel: ObservableObject, HomeViewModelProtocol, ErrorHandleable {
    typealias Input = Void
    typealias Output = Void
    
    @Published var greetingText: String = ""
    @Published var currentDateText: String = ""
    @Published var healthTips: [HealthTip] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadData()
    }
    
    func loadData() {
        setupGreeting()
        setupCurrentDate()
        loadHealthTips()
    }
    
    func refreshData() {
        startLoading()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.setupGreeting()
            self.setupCurrentDate()
            self.loadHealthTips()
            self.stopLoading()
        }
    }
    
    // MARK: - Private Methods
    
    private func setupGreeting() {
        let hour = Calendar.current.component(.hour, from: Date())
        
        switch hour {
        case 5..<12:
            greetingText = "早上好！"
        case 12..<17:
            greetingText = "下午好！"
        case 17..<22:
            greetingText = "晚上好！"
        default:
            greetingText = "夜深了，注意休息"
        }
    }
    
    private func setupCurrentDate() {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "M月d日 EEEE"
        currentDateText = formatter.string(from: Date())
    }
    
    private func loadHealthTips() {
        // TODO: 从服务层获取健康小贴士数据
        healthTips = []
    }
    
    // MARK: - ViewModelProtocol Methods
    
    func transform(input: Input) -> Output {
        return ()
    }
    
    func onAppear() {
        loadData()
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

// MARK: - Models

struct HealthTip: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let color: Color
}
