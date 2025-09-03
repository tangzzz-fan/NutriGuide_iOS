//
//  UserServiceProtocol.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

// MARK: - 用户服务协议

/// 用户服务协议
protocol UserServiceProtocol {
    func login(email: String, password: String) -> AnyPublisher<User, NetworkError>
    func loginWithPhone(phone: String, password: String) -> AnyPublisher<User, NetworkError>
    func loginWithSms(phone: String, smsCode: String) -> AnyPublisher<User, NetworkError>
    func sendSmsCode(phone: String, type: String) -> AnyPublisher<Bool, NetworkError>
    func register(request: RegisterRequest) -> AnyPublisher<User, NetworkError>
    func logout() -> AnyPublisher<Bool, NetworkError>
    func getCurrentUser() -> AnyPublisher<User?, Never>
    func isAuthenticated() -> AnyPublisher<Bool, Never>
    func updateProfile(_ profile: UserProfile) -> AnyPublisher<User, NetworkError>
}