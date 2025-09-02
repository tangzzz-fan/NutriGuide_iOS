//
//  Coordinator+Extensions.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine
import SwiftUI

// MARK: - Coordinator 默认实现

extension CoordinatorProtocol where Self: ObservableObject {
    
    // MARK: - 默认生命周期实现
    
    func onAppear() {
        // 子类可重写实现页面出现时的逻辑
    }
    
    func onDisappear() {
        // 子类可重写实现页面消失时的逻辑
    }
    
    func onDestroy() {
        // 子类可重写实现销毁时的逻辑
    }
    
    // MARK: - 默认导航实现
    
    func goBack() {
        // 默认返回实现
    }
    
    func dismiss() {
        finish()
    }
}

// MARK: - 导航管理协议

/// 导航路径管理协议
protocol NavigationManageable: ObservableObject {
    var navigationPath: NavigationPath { get set }
    
    func push<T: Hashable>(_ value: T)
    func pop(_ count: Int)
    func popToRoot()
}

extension NavigationManageable {
    
    func push<T: Hashable>(_ value: T) {
        navigationPath.append(value)
    }
    
    func pop(_ count: Int = 1) {
        let removeCount = min(count, navigationPath.count)
        navigationPath.removeLast(removeCount)
    }
    
    func popToRoot() {
        navigationPath.removeLast(navigationPath.count)
    }
}

// MARK: - 子Coordinator管理协议

/// 子协调器管理协议
protocol ChildCoordinatorManageable: AnyObject {
    var childCoordinators: [any CoordinatorProtocol] { get set }
    var parentCoordinator: (any CoordinatorProtocol)? { get set }
    
    func addChild(_ coordinator: any CoordinatorProtocol)
    func removeChild(_ coordinator: any CoordinatorProtocol)
    func removeAllChildren()
}

extension ChildCoordinatorManageable {
    
    func addChild(_ coordinator: any CoordinatorProtocol) {
        childCoordinators.append(coordinator)
        if let selfAsCoordinator = self as? any CoordinatorProtocol {
            coordinator.parentCoordinator = selfAsCoordinator
        }
    }
    
    func removeChild(_ coordinator: any CoordinatorProtocol) {
        childCoordinators.removeAll { $0.id == coordinator.id }
    }
    
    func removeAllChildren() {
        childCoordinators.forEach { $0.finish() }
        childCoordinators.removeAll()
    }
}

// MARK: - 组合协议，便于使用

/// 标准 Coordinator 协议组合
protocol StandardCoordinator: ObservableObject,
                             CoordinatorProtocol,
                             NavigationManageable,
                             ChildCoordinatorManageable,
                             LifecycleManageable {
    
    associatedtype RouteType
    
    var cancellables: Set<AnyCancellable> { get set }
    
    func handleNavigation(to route: RouteType)
}

// MARK: - StandardCoordinator 默认实现

extension StandardCoordinator {
    
    // 默认启动实现
    func start() {
        // 子类重写实现启动逻辑
    }
    
    // 默认结束实现
    func finish() {
        // 移除子协调器
        removeAllChildren()
        
        // 从父协调器中移除自己
        if let parent = parentCoordinator as? any ChildCoordinatorManageable {
            parent.removeChild(self as any CoordinatorProtocol)
        }
        
        // 清理资源
        onDestroy()
    }
    
    // 默认导航实现
    func navigate(to destination: RouteType) {
        currentRoute = destination
        handleNavigation(to: destination)
    }
    
    // 默认生命周期实现
    func onDestroy() {
        cancellables.removeAll()
    }
    
    // 默认导航处理（子类重写）
    func handleNavigation(to route: RouteType) {
        // 子类重写实现具体的导航逻辑
    }
}

// MARK: - Coordinator 视图包装器

/// 协调器视图包装器
struct CoordinatorView<CoordinatorType: StandardCoordinator, Content: View>: View {
    @ObservedObject var coordinator: CoordinatorType
    let content: (CoordinatorType) -> Content
    
    init(coordinator: CoordinatorType, @ViewBuilder content: @escaping (CoordinatorType) -> Content) {
        self.coordinator = coordinator
        self.content = content
    }
    
    var body: some View {
        NavigationStack(path: $coordinator.navigationPath) {
            content(coordinator)
                .onAppear {
                    coordinator.onAppear()
                }
                .onDisappear {
                    coordinator.onDisappear()
                }
        }
    }
}

// MARK: - 为 CoordinatorProtocol 添加 ID

extension CoordinatorProtocol {
    var id: String {
        return String(describing: type(of: self)) + "_" + UUID().uuidString
    }
}