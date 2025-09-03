//
//  DependencyInjectionProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 依赖注入协议

/// 依赖注入协议
protocol Injectable {
    func inject(dependencies: DIContainer)
}

/// 服务定位器协议
protocol ServiceLocatable {
    func resolve<T>(_ type: T.Type) -> T?
    func forceResolve<T>(_ type: T.Type) -> T
}