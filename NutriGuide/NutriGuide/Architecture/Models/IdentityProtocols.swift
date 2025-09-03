//
//  IdentityProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 基础模型协议

/// 可标识模型协议
protocol Identifiable {
    associatedtype ID: Hashable
    var id: ID { get }
}

/// 可比较模型协议
protocol Comparable {
    func isEqual(to other: Self) -> Bool
}

/// 可验证模型协议
protocol ValidatableModel {
    func validate() -> ValidationResult
}