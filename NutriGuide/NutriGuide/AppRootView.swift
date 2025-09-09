//
//  AppRootView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import SwiftUI
import Combine

struct AppRootView: View {
    @StateObject private var appCoordinator = AppCoordinator()
    @StateObject private var authViewModel: AuthViewModel
    @State private var appState: AppState = .loading
    
    init() {
        let userService = DIContainer.shared.forceResolve(UserServiceProtocol.self)
        self._authViewModel = StateObject(wrappedValue: AuthViewModel(userService: userService))
    }
    
    var body: some View {
        Group {
            switch appState {
            case .loading:
                SplashView()
            case .onboarding:
                OnboardingFlowView()
            case .authentication:
                AuthenticationRootView(coordinator: appCoordinator.authCoordinator)
            case .main:
                MainTabView()
            }
        }
        .onAppear {
            checkAppState()
        }
        .onReceive(NotificationCenter.default.publisher(for: Constants.NotificationNames.userDidLogin)) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                appState = .main
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: Constants.NotificationNames.userDidLogout)) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                appState = .authentication
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .onboardingCompleted)) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                self.appState = .main
            }
        }
    }
    
    private func checkAppState() {
        // 先检查登录状态
        authViewModel.userService.isAuthenticated()
            .receive(on: DispatchQueue.main)
            .flatMap { isAuthenticated -> AnyPublisher<Bool, Never> in
                print("[AppRootView] 登录状态: \(isAuthenticated)")
                if isAuthenticated {
                    // 已登录，检查后端profile状态
                    guard let onboardingService = DIContainer.shared.resolve(OnboardingServiceProtocol.self) else {
                        print("[AppRootView] OnboardingService 不可用，回退到本地检查")
                        // 如果服务不可用，回退到本地检查
                        return Just(UserDefaults.standard.hasCompletedOnboarding).eraseToAnyPublisher()
                    }
                    
                    return onboardingService.getProfileStatus()
                        .map { response in
                            print("[AppRootView] 后端 Profile 状态: hasProfile = \(response.hasProfile)")
                            return response.hasProfile
                        }
                        .catch { error in
                            print("[AppRootView] 获取 Profile 状态失败: \(error)，回退到本地检查")
                            // 网络错误时回退到本地检查
                            return Just(UserDefaults.standard.hasCompletedOnboarding)
                        }
                        .eraseToAnyPublisher()
                } else {
                    // 未登录，检查本地是否完成过onboarding
                    let localStatus = UserDefaults.standard.hasCompletedOnboarding
                    print("[AppRootView] 未登录，本地 onboarding 状态: \(localStatus)")
                    return Just(localStatus).eraseToAnyPublisher()
                }
            }
            .combineLatest(authViewModel.userService.isAuthenticated())
            .sink { hasProfile, isAuthenticated in
                print("[AppRootView] 最终状态判断: isAuthenticated=\(isAuthenticated), hasProfile=\(hasProfile)")
                withAnimation(.easeInOut(duration: 0.5)) {
                    if isAuthenticated {
                        if hasProfile {
                            print("[AppRootView] 跳转到主界面")
                            self.appState = .main
                        } else {
                            print("[AppRootView] 跳转到 onboarding")
                            self.appState = .onboarding
                        }
                    } else {
                        if hasProfile {
                            print("[AppRootView] 跳转到登录页面")
                            self.appState = .authentication
                        } else {
                            print("[AppRootView] 跳转到 onboarding")
                            self.appState = .onboarding
                        }
                    }
                }
            }
            .store(in: &authViewModel.cancellables)
    }
}

// MARK: - App State

enum AppState {
    case loading
    case onboarding
    case authentication
    case main
}

// MARK: - Notification Extensions

extension Notification.Name {
    static let onboardingCompleted = Notification.Name("OnboardingCompleted")
    static let profileDidUpdate = Notification.Name("profileDidUpdate")
}

// MARK: - Authentication Root View

struct AuthenticationRootView: View {
    let coordinator: AuthCoordinator
    
    var body: some View {
        LoginView(coordinator: coordinator)
    }
}
