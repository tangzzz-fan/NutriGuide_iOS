//
//  ValidationProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 验证协议

/// 数据验证协议
protocol Validatable {
    associatedtype ValidationRule
    func validate(using rules: [ValidationRule]) -> ValidationResult
}

/// 验证结果
struct ValidationResult {
    let isValid: Bool
    let errors: [String]
    
    static let valid = ValidationResult(isValid: true, errors: [])
    
    static func invalid(errors: [String]) -> ValidationResult {
        return ValidationResult(isValid: false, errors: errors)
    }
}