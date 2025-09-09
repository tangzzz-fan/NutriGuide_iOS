//
//  ViewModelProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine
import SwiftUI

// MARK: - 组合协议

/// 完整的ViewModel协议
protocol ViewModelProtocol: ObservableObject, 
                           LifecycleManageable,
                           ErrorHandleable,
                           LoadingStateManageable {
    associatedtype Input
    associatedtype Output
    
    func transform(input: Input) async -> Output
}

/// 标准ViewModel协议（简化版）
protocol StandardViewModel: ObservableObject,
                           LoadingStateManageable,
                           ErrorStateManageable {
    var cancellables: Set<AnyCancellable> { get set }
    
    func onAppear()
    func onDisappear()
    func onDestroy()
}

// MARK: - ViewModelState枚举
enum ViewModelState {
    case idle
    case loading
    case loaded
    case empty
    case error(String)
}

/// 完整的View协议
protocol ViewProtocol: View,
                      LifecycleManageable,
                      ErrorStateManageable {
    associatedtype ViewModelType: ViewModelProtocol
    var viewModel: ViewModelType { get }
}