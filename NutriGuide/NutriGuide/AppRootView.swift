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
                OnboardingView(coordinator: appCoordinator)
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
            // 引导完成后重新检查状态
            checkAppState()
        }
    }
    
    private func checkAppState() {
        // 检查是否已完成引导
        if !UserDefaults.standard.hasCompletedOnboarding {
            withAnimation(.easeInOut(duration: 0.5)) {
                appState = .onboarding
            }
            return
        }
        
        // 检查登录状态
        authViewModel.userService.isAuthenticated()
            .receive(on: DispatchQueue.main)
            .sink { isAuthenticated in
                withAnimation(.easeInOut(duration: 0.5)) {
                    if isAuthenticated {
                        self.appState = .main
                    } else {
                        self.appState = .authentication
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
}

// MARK: - Placeholder Views

struct SplashView: View {
    var body: some View {
        ZStack {
            Color.primaryGreen.ignoresSafeArea()
            
            VStack(spacing: 24) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.white)
                
                Text(Constants.App.name)
                    .font(.appLargeTitle)
                    .foregroundColor(.white)
                
                Text("科学营养，健康生活")
                    .font(.appHeadline)
                    .foregroundColor(.white.opacity(0.8))
            }
        }
    }
}

struct OnboardingView: View {
    let coordinator: AppCoordinator
    
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            // Logo 和标题
            VStack(spacing: 16) {
                Image(systemName: "leaf.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.primaryGreen)
                
                Text("欢迎来到膳食指南家")
                    .font(.appLargeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("科学营养，健康生活\n让每一餐都更有意义")
                    .font(.appBody)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
            }
            
            Spacer()
            
            Button("开始使用") {
                UserDefaults.standard.hasCompletedOnboarding = true
                // 通过发送通知来触发状态变化，而不是直接调用coordinator
                NotificationCenter.default.post(name: .onboardingCompleted, object: nil)
            }
            .buttonStyle(PrimaryButtonStyle())
            .padding(.horizontal, 24)
        }
        .padding()
        .background(
            LinearGradient(
                gradient: Gradient(colors: [.primaryGreen.opacity(0.1), .white]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
}

// MARK: - Authentication Root View

struct AuthenticationRootView: View {
    let coordinator: AuthCoordinator
    
    var body: some View {
        LoginView(coordinator: coordinator)
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: Constants.SystemImages.home)
                    Text("首页")
                }
                .tag(0)
            
            MealPlanView()
                .tabItem {
                    Image(systemName: Constants.SystemImages.meal)
                    Text("膳食计划")
                }
                .tag(1)
            
            ShoppingView()
                .tabItem {
                    Image(systemName: Constants.SystemImages.shopping)
                    Text("购物清单")
                }
                .tag(2)
            
            ProfileView()
                .tabItem {
                    Image(systemName: Constants.SystemImages.profile)
                    Text("我的")
                }
                .tag(3)
        }
        .accentColor(.primaryGreen)
    }
}

// MARK: - Tab Views

struct HomeView: View {
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // 营养进度卡片
                    NutritionProgressCard()
                    
                    // 今日推荐
                    TodayRecommendationsCard()
                    
                    // 快速操作
                    QuickActionsCard()
                }
                .padding()
            }
            .navigationTitle("首页")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct MealPlanView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("膳食计划")
                    .font(.appLargeTitle)
                    .padding()
                
                Text("这里将显示您的每周膳食计划")
                    .font(.appBody)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("膳食计划")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ShoppingView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("购物清单")
                    .font(.appLargeTitle)
                    .padding()
                
                Text("这里将显示您的购物清单")
                    .font(.appBody)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("购物清单")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ProfileView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("个人中心")
                    .font(.appLargeTitle)
                    .padding()
                
                Text("这里将显示您的个人信息和设置")
                    .font(.appBody)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .navigationTitle("我的")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Home Components

struct NutritionProgressCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日营养摄入")
                .font(.appHeadline)
                .fontWeight(.semibold)
            
            HStack(spacing: 20) {
                NutritionProgressItem(
                    title: "卡路里",
                    current: 1200,
                    target: 2000,
                    color: .caloriesColor
                )
                
                NutritionProgressItem(
                    title: "蛋白质",
                    current: 60,
                    target: 100,
                    color: .proteinColor
                )
                
                NutritionProgressItem(
                    title: "碳水",
                    current: 150,
                    target: 250,
                    color: .carbsColor
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(Constants.UI.cornerRadius)
        .cardShadow()
    }
}

struct NutritionProgressItem: View {
    let title: String
    let current: Double
    let target: Double
    let color: Color
    
    private var progress: Double {
        current / target
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.appCaption)
                .foregroundColor(.secondary)
            
            ZStack {
                ProgressRing(
                    progress: progress,
                    color: color,
                    lineWidth: 6
                )
                .frame(width: 60, height: 60)
                
                Text("\(Int(current))")
                    .font(.appCaption)
                    .fontWeight(.medium)
            }
            
            Text("\(Int(target))g")
                .font(.appCaption)
                .foregroundColor(.secondary)
        }
    }
}

struct TodayRecommendationsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日推荐")
                .font(.appHeadline)
                .fontWeight(.semibold)
            
            Text("基于您的健康目标和饮食偏好")
                .font(.appCaption)
                .foregroundColor(.secondary)
            
            // 推荐食谱列表（简化版）
            VStack(spacing: 8) {
                RecommendationItem(
                    title: "蒸蛋羹",
                    description: "高蛋白，易消化",
                    time: "15分钟"
                )
                
                RecommendationItem(
                    title: "番茄鸡蛋面",
                    description: "营养均衡，美味可口",
                    time: "20分钟"
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(Constants.UI.cornerRadius)
        .cardShadow()
    }
}

struct RecommendationItem: View {
    let title: String
    let description: String
    let time: String
    
    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "fork.knife")
                        .foregroundColor(.gray)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.appBody)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.appCaption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(time)
                .font(.appCaption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct QuickActionsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("快速操作")
                .font(.appHeadline)
                .fontWeight(.semibold)
            
            HStack(spacing: 16) {
                QuickActionButton(
                    icon: "plus.circle",
                    title: "记录饮食",
                    color: .accentOrange
                )
                
                QuickActionButton(
                    icon: "chart.bar",
                    title: "查看分析",
                    color: .blue
                )
                
                QuickActionButton(
                    icon: "cart",
                    title: "生成清单",
                    color: .green
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(Constants.UI.cornerRadius)
        .cardShadow()
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(title)
                .font(.appCaption)
                .foregroundColor(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(8)
    }
}