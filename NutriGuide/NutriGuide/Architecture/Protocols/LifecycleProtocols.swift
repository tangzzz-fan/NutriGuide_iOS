//
//  LifecycleProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine
import SwiftUI

// MARK: - 基础生命周期协议

/// 生命周期管理协议
protocol LifecycleManageable {
    func onAppear() async
    func onDisappear() async
    func onDestroy() async
}

/// 视图状态管理协议
protocol ViewStateManageable {
    associatedtype ViewState
    var viewState: ViewState { get set }
    func updateViewState(_ newState: ViewState)
}