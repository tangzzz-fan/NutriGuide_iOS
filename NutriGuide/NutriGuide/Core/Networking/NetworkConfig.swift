//
//  NetworkConfig.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import UIKit

/// 网络配置类
final class NetworkConfig: NetworkConfigurable {
    
    // MARK: - NetworkConfigurable
    
    var baseURL: String {
        switch environment {
        case .development:
            return "http://localhost:3000"
        case .staging:
            return "https://staging-api.nutriguide.com"
        case .production:
            return "https://api.nutriguide.com"
        }
    }
    
    var timeout: TimeInterval {
        return 30.0
    }
    
    var headers: [String: String] {
        var defaultHeaders = [
            "Content-Type": "application/json",
            "Accept": "application/json",
            "User-Agent": userAgent,
            "App-Version": appVersion
        ]
        
        // 添加授权头（使用TokenManager获取当前Token）
        if let tokenManager = DIContainer.shared.resolve(TokenManagerProtocol.self),
           let token = tokenManager.getCurrentToken(),
           !token.isExpired {
            defaultHeaders["Authorization"] = "\(token.tokenType) \(token.accessToken)"
        }
        
        // 添加设备信息
        defaultHeaders["Device-ID"] = deviceId
        defaultHeaders["Platform"] = "iOS"
        defaultHeaders["OS-Version"] = osVersion
        
        return defaultHeaders
    }
    
    // MARK: - Properties
    
    private let environment: Environment
    
    private var userAgent: String {
        let bundleInfo = Bundle.main.infoDictionary
        let appName = bundleInfo?["CFBundleName"] as? String ?? "NutriGuide"
        let appVersion = bundleInfo?["CFBundleShortVersionString"] as? String ?? "1.0"
        let buildNumber = bundleInfo?["CFBundleVersion"] as? String ?? "1"
        
        return "\(appName)/\(appVersion) (\(buildNumber))"
    }
    
    private var appVersion: String {
        return Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }
    
    private var deviceId: String {
        return UIDevice.current.identifierForVendor?.uuidString ?? UUID().uuidString
    }
    
    private var osVersion: String {
        return UIDevice.current.systemVersion
    }
    
    // MARK: - Initialization
    
    init(environment: Environment = .development) {
        self.environment = environment
    }
    
    // MARK: - Environment
    
    enum Environment {
        case development
        case staging
        case production
        
        static var current: Environment {
            #if DEBUG
            return .development
            #elseif STAGING
            return .staging
            #else
            return .production
            #endif
        }
    }
}

// MARK: - EnvironmentConfigurable

extension NetworkConfig: EnvironmentConfigurable {
    var isDebug: Bool {
        return environment == .development
    }
    
    var apiBaseURL: String {
        return baseURL
    }
    
    var apiTimeout: TimeInterval {
        return timeout
    }
}