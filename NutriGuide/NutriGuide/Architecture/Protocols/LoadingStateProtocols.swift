//
//  LoadingStateProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 加载状态协议

/// 加载状态协议
protocol LoadingStateManageable {
    var isLoading: Bool { get set }
    func startLoading() async
    func stopLoading() async
}

/// 刷新协议
protocol Refreshable {
    var isRefreshing: Bool { get set }
    func refresh()
}