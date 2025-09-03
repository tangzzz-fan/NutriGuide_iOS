//
//  NavigationProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import SwiftUI

// MARK: - 导航协议

/// 导航协议
protocol Navigatable {
    associatedtype Destination
    func navigate(to destination: Destination)
    func goBack()
    func dismiss()
}

/// 深度链接协议
protocol DeepLinkHandleable {
    func handleDeepLink(_ url: URL) -> Bool
}