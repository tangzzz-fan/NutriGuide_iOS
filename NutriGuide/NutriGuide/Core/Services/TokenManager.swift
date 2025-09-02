//
//  TokenManager.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

// MARK: - Token Models

struct AuthToken: Codable {
    let accessToken: String
    let refreshToken: String
    let tokenType: String
    let expiresIn: Int // 秒数
    let scope: String?
    let createdAt: Date
    
    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case refreshToken = "refresh_token"
        case tokenType = "token_type"
        case expiresIn = "expires_in"
        case scope
        case createdAt = "created_at"
    }
    
    init(accessToken: String, refreshToken: String, tokenType: String = "Bearer", expiresIn: Int, scope: String? = nil) {
        self.accessToken = accessToken
        self.refreshToken = refreshToken
        self.tokenType = tokenType
        self.expiresIn = expiresIn
        self.scope = scope
        self.createdAt = Date()
    }
    
    /// Token的过期时间
    var expiresAt: Date {
        return createdAt.addingTimeInterval(TimeInterval(expiresIn))
    }
    
    /// 检查Token是否已过期
    var isExpired: Bool {
        return Date() >= expiresAt
    }
    
    /// 检查Token是否在指定时间内过期（默认5分钟）
    func willExpireIn(minutes: Int = 5) -> Bool {
        let futureTime = Date().addingTimeInterval(TimeInterval(minutes * 60))
        return futureTime >= expiresAt
    }
    
    /// 获取剩余有效时间（秒）
    var remainingTime: TimeInterval {
        return expiresAt.timeIntervalSince(Date())
    }
}

struct RefreshTokenRequest: Codable {
    let refreshToken: String
    let grantType: String = "refresh_token"
    
    enum CodingKeys: String, CodingKey {
        case refreshToken = "refresh_token"
        case grantType = "grant_type"
    }
}

// MARK: - Token Manager Protocol

protocol TokenManagerProtocol {
    /// 保存Token
    func saveToken(_ token: AuthToken) -> Bool
    
    /// 获取当前Token
    func getCurrentToken() -> AuthToken?
    
    /// 清除Token
    func clearToken()
    
    /// 检查是否需要刷新Token
    func needsRefresh() -> Bool
    
    /// 刷新Token
    func refreshToken() -> AnyPublisher<AuthToken, NetworkError>
    
    /// 获取有效的Access Token（自动刷新如果需要）
    func getValidAccessToken() -> AnyPublisher<String?, NetworkError>
}

// MARK: - Token Manager Implementation

final class TokenManager: TokenManagerProtocol, TokenProviderProtocol {
    private let keychainStorage: KeychainStorageProtocol
    private let apiService: APIServiceProtocol
    private let refreshThresholdMinutes: Int
    
    private let tokenKey = Constants.StorageKeys.authToken
    private var isRefreshing = false
    private var refreshSubscribers: [PassthroughSubject<AuthToken, NetworkError>] = []
    
    init(keychainStorage: KeychainStorageProtocol, 
         apiService: APIServiceProtocol,
         refreshThresholdMinutes: Int = 5) {
        self.keychainStorage = keychainStorage
        self.apiService = apiService
        self.refreshThresholdMinutes = refreshThresholdMinutes
    }
    
    func saveToken(_ token: AuthToken) -> Bool {
        do {
            let data = try JSONEncoder().encode(token)
            return keychainStorage.save(data, for: tokenKey)
        } catch {
            print("Failed to save token: \(error)")
            return false
        }
    }
    
    func getCurrentToken() -> AuthToken? {
        guard let data = keychainStorage.load(for: tokenKey) else {
            return nil
        }
        
        do {
            return try JSONDecoder().decode(AuthToken.self, from: data)
        } catch {
            print("Failed to decode token: \(error)")
            return nil
        }
    }
    
    func clearToken() {
        _ = keychainStorage.remove(for: tokenKey)
        // 清除旧的token存储方式
        _ = keychainStorage.remove(for: Constants.StorageKeys.accessToken)
        _ = keychainStorage.remove(for: Constants.StorageKeys.refreshToken)
    }
    
    func needsRefresh() -> Bool {
        guard let token = getCurrentToken() else {
            return false
        }
        
        return token.willExpireIn(minutes: refreshThresholdMinutes) && !token.isExpired
    }
    
    func refreshToken() -> AnyPublisher<AuthToken, NetworkError> {
        guard let currentToken = getCurrentToken() else {
            return Fail(error: NetworkError.unauthorized)
                .eraseToAnyPublisher()
        }
        
        // 如果当前已经在刷新中，返回等待队列
        if isRefreshing {
            let subject = PassthroughSubject<AuthToken, NetworkError>()
            refreshSubscribers.append(subject)
            return subject.eraseToAnyPublisher()
        }
        
        isRefreshing = true
        
        let request = RefreshTokenRequest(refreshToken: currentToken.refreshToken)
        let apiRequest = APIRequest<AuthToken>(endpoint: .refreshToken(refreshToken: currentToken.refreshToken))
        
        return apiService.execute(apiRequest)
            .handleEvents(
                receiveOutput: { [weak self] newToken in
                    // 保存新Token
                    _ = self?.saveToken(newToken)
                    
                    // 通知所有等待的订阅者
                    self?.refreshSubscribers.forEach { $0.send(newToken) }
                    self?.refreshSubscribers.forEach { $0.send(completion: .finished) }
                    self?.refreshSubscribers.removeAll()
                    
                    self?.isRefreshing = false
                },
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        // 如果是refresh token过期，清除本地token
                        if case .unauthorized = error {
                            self?.clearToken()
                        }
                        
                        // 通知所有等待的订阅者失败
                        self?.refreshSubscribers.forEach { $0.send(completion: .failure(error)) }
                        self?.refreshSubscribers.removeAll()
                    }
                    
                    self?.isRefreshing = false
                }
            )
            .eraseToAnyPublisher()
    }
    
    func getValidAccessToken() -> AnyPublisher<String?, NetworkError> {
        guard let token = getCurrentToken() else {
            return Just(nil)
                .setFailureType(to: NetworkError.self)
                .eraseToAnyPublisher()
        }
        
        // 如果Token已过期，返回nil
        if token.isExpired {
            clearToken()
            return Just(nil)
                .setFailureType(to: NetworkError.self)
                .eraseToAnyPublisher()
        }
        
        // 如果Token即将过期，先刷新
        if needsRefresh() {
            return refreshToken()
                .map { $0.accessToken }
                .catch { error in
                    // 如果刷新失败，返回nil
                    return Just(nil)
                        .setFailureType(to: NetworkError.self)
                }
                .eraseToAnyPublisher()
        }
        
        // Token有效，直接返回
        return Just(token.accessToken)
            .setFailureType(to: NetworkError.self)
            .eraseToAnyPublisher()
    }
}