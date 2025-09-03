//
//  CoordinatorProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine
import SwiftUI

// MARK: - Coordinator协议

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

/// 应用主协调器协议
protocol AppCoordinatorProtocol: CoordinatorProtocol {
    func showAuth()
    func showMain()
    func showOnboarding()
}

/// 认证协调器协议
protocol AuthCoordinatorProtocol: CoordinatorProtocol {
    func showLogin()
    func showRegister()
    func showForgotPassword()
    func authenticationCompleted()
}

/// 主页协调器协议
protocol MainCoordinatorProtocol: CoordinatorProtocol {
    func showHome()
    func showMealPlan()
    func showShopping()
    func showProfile()
}

/// Onboarding协调器协议
protocol OnboardingCoordinatorProtocol: CoordinatorProtocol {
    func showWelcome()
    func showPersonalInfo()
    func showPreferences()
    func showGoals()
    func onboardingCompleted()
}