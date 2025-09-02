//
//  BaseProtocols.swift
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
    func onAppear()
    func onDisappear()
    func onDestroy()
}

/// 视图状态管理协议
protocol ViewStateManageable {
    associatedtype ViewState
    var viewState: ViewState { get set }
    func updateViewState(_ newState: ViewState)
}

// MARK: - 数据绑定协议

/// 数据绑定协议
protocol DataBindable {
    associatedtype DataType
    var data: DataType? { get set }
    func bind(data: DataType)
}

/// 响应式数据协议
protocol ReactiveDataProvider {
    associatedtype DataType
    var dataPublisher: AnyPublisher<DataType, Never> { get }
}

// MARK: - 错误处理协议

/// 错误处理协议
protocol ErrorHandleable {
    func handleError(_ error: Error)
    func showErrorMessage(_ message: String)
}

/// 错误状态协议
protocol ErrorStateManageable {
    var errorMessage: String? { get set }
    var hasError: Bool { get }
    func clearError()
}

// MARK: - 加载状态协议

/// 加载状态协议
protocol LoadingStateManageable {
    var isLoading: Bool { get set }
    func startLoading()
    func stopLoading()
}

/// 刷新协议
protocol Refreshable {
    var isRefreshing: Bool { get set }
    func refresh()
}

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

// MARK: - 缓存协议

/// 缓存协议
protocol Cacheable {
    associatedtype CacheKey: Hashable
    associatedtype CacheValue
    
    func cache(_ value: CacheValue, for key: CacheKey)
    func getCachedValue(for key: CacheKey) -> CacheValue?
    func removeCachedValue(for key: CacheKey)
    func clearCache()
}

// MARK: - 分析和追踪协议

/// 分析事件协议
protocol AnalyticsTrackable {
    func trackEvent(_ event: AnalyticsEvent)
    func trackScreen(_ screenName: String)
    func setUserProperty(_ value: String, forName propertyName: String)
}

/// 分析事件定义
struct AnalyticsEvent {
    let name: String
    let parameters: [String: Any]
    
    init(name: String, parameters: [String: Any] = [:]) {
        self.name = name
        self.parameters = parameters
    }
}

// MARK: - 权限协议

/// 权限管理协议
protocol PermissionManageable {
    associatedtype PermissionType
    func requestPermission(_ permission: PermissionType) -> AnyPublisher<Bool, Never>
    func checkPermissionStatus(_ permission: PermissionType) -> Bool
}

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

// MARK: - 组合协议

/// 完整的ViewModel协议
protocol ViewModelProtocol: ObservableObject, 
                           LifecycleManageable,
                           ErrorHandleable,
                           LoadingStateManageable {
    associatedtype Input
    associatedtype Output
    
    func transform(input: Input) -> Output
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

// MARK: - 默认实现

// MARK: - ViewModelState枚举
enum ViewModelState {
    case idle
    case loading
    case loaded
    case empty
    case error(String)
}

// MARK: - 默认实现在具体类中提供，因为协议扩展不能修改@Published属性

/// 完整的View协议
protocol ViewProtocol: View,
                      LifecycleManageable,
                      ErrorStateManageable {
    associatedtype ViewModelType: ViewModelProtocol
    var viewModel: ViewModelType { get }
}

/// 完整的Coordinator协议
protocol CoordinatorProtocol: ObservableObject,
                             Navigatable,
                             LifecycleManageable {
    associatedtype RouteType
    var currentRoute: RouteType? { get set }
    var parentCoordinator: (any CoordinatorProtocol)? { get set }
    func start()
    func finish()
}