//
//  PermissionProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

// MARK: - 权限协议

/// 权限管理协议
protocol PermissionManageable {
    associatedtype PermissionType
    func requestPermission(_ permission: PermissionType) -> AnyPublisher<Bool, Never>
    func checkPermissionStatus(_ permission: PermissionType) -> Bool
}