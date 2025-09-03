//
//  LoginViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine
import SwiftUI
import UIKit

// MARK: - Supporting Types

enum LoginMethod: String, CaseIterable {
    case phone = "phone"  // 手机号登录放在第一位
    case sms = "sms"      // SMS验证码登录
    case email = "email"
    
    var localizedName: String {
        switch self {
        case .phone: return "手机登录"
        case .sms: return "验证码登录"
        case .email: return "邮箱登录"
        }
    }
}

final class LoginViewModel: ObservableObject, StandardViewModel {
    typealias Input = Void
    typealias Output = Void
     
    // MARK: - Published Properties
    
    @Published var identifier = ""
    @Published var password = ""
    @Published var smsCode = ""  // SMS验证码
    @Published var loginMethod: LoginMethod = .phone // 默认使用手机号登录
    @Published var rememberMe = true
    @Published var isSendingSms = false  // 发送SMS状态
    @Published var smsCountdown = 0      // SMS倒计时
    
    // StandardViewModel required properties
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    var cancellables = Set<AnyCancellable>()
    
    // MARK: - Dependencies
    
    private let userService: UserServiceProtocol
    private weak var coordinator: AuthCoordinator?
    
    // MARK: - Computed Properties
    
    var canLogin: Bool {
        let trimmedIdentifier = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
        
        switch loginMethod {
        case .sms:
            // SMS登录需要手机号和验证码
            return !trimmedIdentifier.isEmpty && 
                   !smsCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                   !isLoading
        case .phone, .email:
            // 普通登录需要账号和密码
            return !trimmedIdentifier.isEmpty &&
                   !password.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                   !isLoading
        }
    }
    
    // MARK: - Initialization
    
    init(userService: UserServiceProtocol, coordinator: AuthCoordinator?) {
        self.userService = userService
        self.coordinator = coordinator
        setupDefaultValues()
        setupLoginMethodObserver()
    }
    
    // MARK: - StandardViewModel Protocol
    
    func transform(input: Input) -> Output {
        // 这个方法在当前上下文中不需要具体实现
        return ()
    }
    
    func onAppear() {
        // 页面出现时清除之前的错误
        clearError()
    }
    
    func onDisappear() {
        // 页面消失时保存状态
    }
    
    func onDestroy() {
        cancellables.removeAll()
    }
    
    func startLoading() {
        DispatchQueue.main.async {
            self.isLoading = true
        }
    }
    
    func stopLoading() {
        DispatchQueue.main.async {
            self.isLoading = false
        }
    }
    
    var hasError: Bool {
        return errorMessage != nil
    }
    
    func clearError() {
        DispatchQueue.main.async {
            self.errorMessage = nil
        }
    }
    
    func showErrorMessage(_ message: String) {
        DispatchQueue.main.async {
            self.errorMessage = message
        }
    }
    
    func handleError(_ error: Error) {
        stopLoading()
        
        if let networkError = error as? NetworkError {
            switch networkError {
            case .unauthorized:
                // 401错误特殊处理
                showErrorMessage("登录失败：用户名或密码错误，请检查后重试")
                // 清理密码输入框
                DispatchQueue.main.async {
                    self.password = ""
                }
            case .serverError(let code, let message):
                if code == 401 {
                    // 检查是否是用户不存在的错误
                    if let errorMessage = message, errorMessage.contains("User not found") {
                        showErrorMessage("登录失败：该用户不存在，请检查邮箱地址或联系管理员")
                    } else {
                        showErrorMessage("登录失败：\(message ?? "用户名或密码错误")")
                    }
                    DispatchQueue.main.async {
                        self.password = ""
                    }
                } else {
                    showErrorMessage(networkError.localizedDescription)
                }
            default:
                showErrorMessage(networkError.localizedDescription)
            }
        } else {
            showErrorMessage(error.localizedDescription)
        }
        
        // 触发错误触觉反馈
        Constants.Haptics.error.notificationOccurred(.error)
    }
    
    // MARK: - Public Methods
    
    func login() {
        guard canLogin else { return }
        
        let trimmedIdentifier = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedPassword = password.trimmingCharacters(in: .whitespacesAndNewlines)
        
        startLoading()
        clearError()
        
        let loginPublisher: AnyPublisher<User, NetworkError>
        
        switch loginMethod {
        case .email:
            loginPublisher = userService.login(email: trimmedIdentifier, password: trimmedPassword)
        case .phone:
            loginPublisher = userService.loginWithPhone(phone: trimmedIdentifier, password: trimmedPassword)
        case .sms:
            let trimmedSmsCode = smsCode.trimmingCharacters(in: .whitespacesAndNewlines)
            loginPublisher = userService.loginWithSms(phone: trimmedIdentifier, smsCode: trimmedSmsCode)
        }
        
        loginPublisher
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.stopLoading()
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] user in
                    self?.handleLoginSuccess(user)
                }
            )
            .store(in: &cancellables)
    }
    
    func quickLogin() {
        // 使用当前登录方式对应的默认测试账户进行快速登录
        updateDefaultValuesForLoginMethod()
        
        // 如果是SMS登录，直接使用万能验证码
        if loginMethod == .sms {
            smsCode = "123456"  // 使用万能验证码
        }
        
        // 延迟一点时间让用户看到输入被填充
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.login()
        }
    }
    
    func sendSmsCode() {
        let trimmedPhone = identifier.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPhone.isEmpty && !isSendingSms else { return }
        
        isSendingSms = true
        clearError()
        
        userService.sendSmsCode(phone: trimmedPhone, type: "login")
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isSendingSms = false
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.startSmsCountdown()
                    self?.showSuccessMessage("SMS验证码已发送，或使用万能验证码 123456")
                }
            )
            .store(in: &cancellables)
    }
    
    func showRegister() {
        coordinator?.showRegister()
    }
    
    // MARK: - Private Methods
    
    private func setupDefaultValues() {
        // 在开发环境下提供默认值，方便测试
        #if DEBUG
        updateDefaultValuesForLoginMethod()
        #endif
    }
    
    private func setupLoginMethodObserver() {
        // 监听登录方式变化，自动更新默认值
        $loginMethod
            .dropFirst() // 跳过初始值
            .sink { [weak self] _ in
                #if DEBUG
                self?.updateDefaultValuesForLoginMethod()
                #endif
            }
            .store(in: &cancellables)
    }
    
    private func updateDefaultValuesForLoginMethod() {
        switch loginMethod {
        case .email:
            // 使用新注册的测试账户，确保可以成功登录
            identifier = "test@nutriguide.com"
            password = "Password123!"
        case .phone:
            // 使用新注册的测试手机号
            identifier = "13900139000"
            password = "Password123!"
        case .sms:
            // SMS登录使用手机号和验证码
            identifier = "13900139000"
            smsCode = "123456"  // 默认使用万能验证码
        }
    }
    
    private func startSmsCountdown() {
        smsCountdown = 60
        
        Timer.publish(every: 1.0, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.smsCountdown > 0 {
                    self.smsCountdown -= 1
                } else {
                    // 倒计时结束，取消订阅
                    return
                }
            }
            .store(in: &cancellables)
    }
    
    private func handleLoginSuccess(_ user: User) {
        // 触发触觉反馈
        Constants.Haptics.success.notificationOccurred(.success)
        
        // 显示成功消息
        showSuccessMessage()
        
        // 导航到主界面
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            if let appCoordinator = DIContainer.shared.resolve(AppCoordinator.self) {
                appCoordinator.showMain()
            }
        }
    }
    
    private func showSuccessMessage(_ message: String = "") {
        // 这里可以显示一个简短的成功提示
        print("登录成功！欢迎回来 \(message)")
        // TODO: 可以实现一个 Toast 提示组件
    }
}

// MARK: - Login Response Model

/// 登录响应模型 - 匹配后端LoginResponseDto格式
struct LoginResponse: Codable {
    let user: User
    let accessToken: String
    let refreshToken: String
    let tokenType: String
    let expiresIn: Int
    let refreshExpiresIn: Int?
    
    enum CodingKeys: String, CodingKey {
        case user
        case accessToken
        case refreshToken  
        case tokenType
        case expiresIn
        case refreshExpiresIn
    }
    
    // 自定义初始化器，处理缺失的可选字段
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        #if DEBUG
        print("[LoginResponse] 开始解析登录响应数据")
        #endif
        
        do {
            user = try container.decode(User.self, forKey: .user)
            accessToken = try container.decode(String.self, forKey: .accessToken)
            refreshToken = try container.decode(String.self, forKey: .refreshToken)
            tokenType = try container.decode(String.self, forKey: .tokenType)
            expiresIn = try container.decode(Int.self, forKey: .expiresIn)
            
            // refreshExpiresIn 字段可能不存在
            refreshExpiresIn = try container.decodeIfPresent(Int.self, forKey: .refreshExpiresIn)
            
            #if DEBUG
            print("[LoginResponse] 登录响应数据解析成功")
            #endif
            
        } catch {
            #if DEBUG
            print("[LoginResponse] 登录响应数据解析失败: \(error)")
            
            // 输出详细的解析错误信息
            if let decodingError = error as? DecodingError {
                switch decodingError {
                case .keyNotFound(let key, let context):
                    print("[LoginResponse] 缺少必需字段: \(key.stringValue) at \(context.codingPath)")
                case .typeMismatch(let type, let context):
                    print("[LoginResponse] 类型不匹配: 期望 \(type) at \(context.codingPath)")
                case .valueNotFound(let type, let context):
                    print("[LoginResponse] 值不存在: \(type) at \(context.codingPath)")
                case .dataCorrupted(let context):
                    print("[LoginResponse] 数据损坏: \(context.debugDescription) at \(context.codingPath)")
                @unknown default:
                    print("[LoginResponse] 未知解析错误: \(decodingError)")
                }
            }
            #endif
            throw error
        }
    }
}
