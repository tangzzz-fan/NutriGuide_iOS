//
//  ErrorHandlingProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 错误处理协议

/// 错误处理协议
protocol ErrorHandleable {
    func handleError(_ error: Error) async
    func showErrorMessage(_ message: String) async
}

/// 错误状态协议
protocol ErrorStateManageable {
    var errorMessage: String? { get set }
    var hasError: Bool { get }
    func clearError()
}