//
//  UserService.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine
import UIKit

final class UserService: UserServiceProtocol {
    private let apiService: APIServiceProtocol
    private let keychainStorage: KeychainStorageProtocol
    private let userDefaultsStorage: UserDefaultsStorageProtocol
    private let tokenManager: TokenManagerProtocol
    
    init(apiService: APIServiceProtocol, 
         keychainStorage: KeychainStorageProtocol,
         userDefaultsStorage: UserDefaultsStorageProtocol,
         tokenManager: TokenManagerProtocol) {
        self.apiService = apiService
        self.keychainStorage = keychainStorage
        self.userDefaultsStorage = userDefaultsStorage
        self.tokenManager = tokenManager
    }
    
    func login(email: String, password: String) -> AnyPublisher<User, NetworkError> {
        let request = APIRequest<LoginResponse>(endpoint: .loginEmail(
            identifier: email,
            password: password,
            deviceId: UIDevice.current.identifierForVendor?.uuidString,
            rememberMe: true
        ))
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] loginResponse in
                self?.saveUserSession(loginResponse)
            })
            .map { $0.user }
            .catch { [weak self] error in
                // 处理401错误，清理无效的本地会话
                if case .unauthorized = error {
                    self?.clearUserSession()
                }
                return Fail<User, NetworkError>(error: error)
            }
            .eraseToAnyPublisher()
    }
    
    func register(request: RegisterRequest) -> AnyPublisher<User, NetworkError> {
        let apiRequest = APIRequest<LoginResponse>(endpoint: .registerEmail(request))
        return apiService.execute(apiRequest)
            .handleEvents(receiveOutput: { [weak self] loginResponse in
                self?.saveUserSession(loginResponse)
            })
            .map { $0.user }
            .eraseToAnyPublisher()
    }
    
    func logout() -> AnyPublisher<Bool, NetworkError> {
        let request = APIRequest<Bool>(endpoint: .logout)
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] _ in
                self?.clearUserSession()
            })
            .catch { [weak self] error in
                // 即使服务端登出失败，也要清理本地会话
                self?.clearUserSession()
                return Just(true).setFailureType(to: NetworkError.self)
            }
            .eraseToAnyPublisher()
    }
    
    func getCurrentUser() -> AnyPublisher<User?, Never> {
        if let userData = userDefaultsStorage.load(User.self, for: Constants.StorageKeys.userProfile) {
            return Just(userData).eraseToAnyPublisher()
        }
        return Just(nil).eraseToAnyPublisher()
    }
    
    /// 检查是否有有效的登录状态
    func isAuthenticated() -> AnyPublisher<Bool, Never> {
        return Just(tokenManager.getCurrentToken()?.isExpired == false)
            .eraseToAnyPublisher()
    }
    
    /// 手机号登录
    func loginWithPhone(phone: String, password: String) -> AnyPublisher<User, NetworkError> {
        let request = APIRequest<LoginResponse>(endpoint: .loginPhone(
            phone: phone,
            password: password,
            deviceId: UIDevice.current.identifierForVendor?.uuidString,
            rememberMe: true
        ))
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] loginResponse in
                self?.saveUserSession(loginResponse)
            })
            .map { $0.user }
            .catch { [weak self] error in
                // 处理401错误，清理无效的本地会话
                if case .unauthorized = error {
                    self?.clearUserSession()
                }
                return Fail<User, NetworkError>(error: error)
            }
            .eraseToAnyPublisher()
    }
    
    /// 手机号SMS验证码登录
    func loginWithSms(phone: String, smsCode: String) -> AnyPublisher<User, NetworkError> {
        let request = APIRequest<LoginResponse>(endpoint: .loginSMS(
            phone: phone,
            smsCode: smsCode,
            deviceId: UIDevice.current.identifierForVendor?.uuidString,
            rememberMe: true
        ))
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] loginResponse in
                self?.saveUserSession(loginResponse)
            })
            .map { $0.user }
            .catch { [weak self] error in
                // 处理401错误，清理无效的本地会话
                if case .unauthorized = error {
                    self?.clearUserSession()
                }
                return Fail<User, NetworkError>(error: error)
            }
            .eraseToAnyPublisher()
    }
    
    /// 发送SMS验证码
    func sendSmsCode(phone: String, type: String) -> AnyPublisher<Bool, NetworkError> {
        let request = APIRequest<Bool>(endpoint: .sendSMS(phone: phone, purpose: type))
        return apiService.execute(request)
            .map { _ in true }
            .eraseToAnyPublisher()
    }
    
    func registerWithPhone(phone: String, smsCode: String) -> AnyPublisher<User, NetworkError> {
        let request = APIRequest<LoginResponse>(endpoint: .registerPhone(
            phone: phone,
            smsCode: smsCode,
            deviceId: UIDevice.current.identifierForVendor?.uuidString
        ))
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] loginResponse in
                self?.saveUserSession(loginResponse)
            })
            .map { $0.user }
            .eraseToAnyPublisher()
    }
    
    func updateProfile(_ profile: UserProfile) -> AnyPublisher<User, NetworkError> {
        let request = APIRequest<User>(endpoint: .updateProfile(profile))
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] user in
                self?.userDefaultsStorage.save(user, for: Constants.StorageKeys.userProfile)
            })
            .eraseToAnyPublisher()
    }
    
    private func saveUserSession(_ loginResponse: LoginResponse) {
        // 保存用户信息到 UserDefaults
        userDefaultsStorage.save(loginResponse.user, for: Constants.StorageKeys.userProfile)
        
        // 保存真实的Token到TokenManager
        let authToken = AuthToken(
            accessToken: loginResponse.accessToken,
            refreshToken: loginResponse.refreshToken,
            tokenType: "Bearer",
            expiresIn: loginResponse.expiresIn
        )
        
        _ = tokenManager.saveToken(authToken)
        
        // 发送登录成功通知
        NotificationCenter.default.post(name: Constants.NotificationNames.userDidLogin, object: loginResponse.user)
    }
    
    private func clearUserSession() {
        userDefaultsStorage.remove(for: Constants.StorageKeys.userProfile)
        tokenManager.clearToken()
        
        // 发送登出通知
        NotificationCenter.default.post(name: Constants.NotificationNames.userDidLogout, object: nil)
    }
}