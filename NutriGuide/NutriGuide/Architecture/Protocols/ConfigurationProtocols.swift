//
//  ConfigurationProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 配置协议

/// 配置协议
protocol Configurable {
    associatedtype Configuration
    func configure(with configuration: Configuration)
}

/// 环境配置协议
protocol EnvironmentConfigurable {
    var isDebug: Bool { get }
    var apiBaseURL: String { get }
    var apiTimeout: TimeInterval { get }
}