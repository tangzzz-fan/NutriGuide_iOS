//
//  AppCoordinators.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine
import SwiftUI

// MARK: - App Coordinator

final class AppCoordinator: StandardCoordinator, AppCoordinatorProtocol {
    
    // MARK: - Properties
    
    @Published var navigationPath = NavigationPath()
    @Published var currentRoute: AppRoute?
    
    var childCoordinators: [any CoordinatorProtocol] = []
    weak var parentCoordinator: (any CoordinatorProtocol)?
    var cancellables = Set<AnyCancellable>()
    
    // 子协调器实例
    lazy var authCoordinator: AuthCoordinator = {
        let coordinator = DIContainer.shared.forceResolve(AuthCoordinator.self)
        coordinator.parentCoordinator = self
        return coordinator
    }()
    
    // MARK: - Route Definition
    
    enum AppRoute {
        case splash
        case onboarding
        case auth
        case main
    }
    
    // MARK: - Initialization
    
    init() {}
    
    // MARK: - StandardCoordinator Implementation
    
    func start() {
        // 检查用户状态，决定显示哪个流程
        if UserDefaults.standard.bool(forKey: "hasCompletedOnboarding") {
            if isUserLoggedIn() {
                showMain()
            } else {
                showAuth()
            }
        } else {
            showOnboarding()
        }
    }
    
    func handleNavigation(to route: AppRoute) {
        currentRoute = route
    }
    
    // MARK: - AppCoordinatorProtocol Implementation
    
    func showAuth() {
        let authCoordinator = DIContainer.shared.forceResolve(AuthCoordinator.self)
        addChild(authCoordinator)
        navigate(to: .auth)
        authCoordinator.start()
    }
    
    func showMain() {
        let mainCoordinator = DIContainer.shared.forceResolve(MainCoordinator.self)
        addChild(mainCoordinator)
        navigate(to: .main)
        mainCoordinator.start()
    }
    
    func showOnboarding() {
        navigate(to: .onboarding)
    }
    
    // MARK: - Private Methods
    
    private func isUserLoggedIn() -> Bool {
        return DIContainer.shared.resolve(KeychainStorageProtocol.self)?.load(for: "access_token") != nil
    }
}

// MARK: - Auth Coordinator

final class AuthCoordinator: StandardCoordinator, AuthCoordinatorProtocol {
    
    // MARK: - Properties
    
    @Published var navigationPath = NavigationPath()
    @Published var currentRoute: AuthRoute?
    
    var childCoordinators: [any CoordinatorProtocol] = []
    weak var parentCoordinator: (any CoordinatorProtocol)?
    var cancellables = Set<AnyCancellable>()
    
    // MARK: - Route Definition
    
    enum AuthRoute {
        case login
        case register
        case forgotPassword
    }
    
    // MARK: - Initialization
    
    init() {}
    
    // MARK: - StandardCoordinator Implementation
    
    func start() {
        showLogin()
    }
    
    func handleNavigation(to route: AuthRoute) {
        currentRoute = route
    }
    
    // MARK: - AuthCoordinatorProtocol Implementation
    
    func showLogin() {
        navigate(to: .login)
    }
    
    func showRegister() {
        navigate(to: .register)
    }
    
    func showForgotPassword() {
        navigate(to: .forgotPassword)
    }
    
    func authenticationCompleted() {
        // 通知应用协调器认证完成
        if let appCoordinator = parentCoordinator as? AppCoordinator {
            appCoordinator.showMain()
        }
        finish()
    }
}

// MARK: - Main Coordinator

final class MainCoordinator: StandardCoordinator, MainCoordinatorProtocol {
    
    // MARK: - Properties
    
    @Published var navigationPath = NavigationPath()
    @Published var currentRoute: MainRoute?
    @Published var selectedTab: Int = 0
    
    var childCoordinators: [any CoordinatorProtocol] = []
    weak var parentCoordinator: (any CoordinatorProtocol)?
    var cancellables = Set<AnyCancellable>()
    
    // MARK: - Route Definition
    
    enum MainRoute {
        case home
        case mealPlan
        case shopping
        case profile
    }
    
    // MARK: - Initialization
    
    init() {}
    
    // MARK: - StandardCoordinator Implementation
    
    func start() {
        showHome()
    }
    
    func handleNavigation(to route: MainRoute) {
        currentRoute = route
    }
    
    // MARK: - MainCoordinatorProtocol Implementation
    
    func showHome() {
        selectedTab = 0
        navigate(to: .home)
    }
    
    func showMealPlan() {
        selectedTab = 1
        navigate(to: .mealPlan)
    }
    
    func showShopping() {
        selectedTab = 2
        navigate(to: .shopping)
    }
    
    func showProfile() {
        selectedTab = 3
        navigate(to: .profile)
    }
}