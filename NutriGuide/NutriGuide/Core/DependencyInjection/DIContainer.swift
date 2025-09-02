//
//  DIContainer.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Swinject

/// 依赖注入容器管理器
/// 基于Swinject实现依赖注入，用于管理全局依赖
final class DIContainer {
    
    // MARK: - Singleton
    static let shared = DIContainer()
    
    // MARK: - Properties
    private let container = Container()
    
    // MARK: - Initialization
    private init() {
        setupDependencies()
    }
    
    // MARK: - Public Methods
    
    /// 解析依赖
    func resolve<T>(_ type: T.Type) -> T? {
        return container.resolve(type)
    }
    
    /// 解析依赖（必须存在，否则崩溃）
    func forceResolve<T>(_ type: T.Type) -> T {
        guard let resolved = container.resolve(type) else {
            fatalError("Failed to resolve dependency: \(type)")
        }
        return resolved
    }
    
    // MARK: - Private Methods
    
    /// 设置所有依赖注册
    private func setupDependencies() {
        registerNetworking()
        registerStorage()
        registerServices()
        registerCoordinators()
        registerViewModels()
    }
    
    /// 注册网络层依赖
    private func registerNetworking() {
        // 网络配置
        container.register(NetworkConfigurable.self) { _ in
            NetworkConfig()
        }.inObjectScope(.container)
        
        // 网络服务
        container.register(NetworkServiceProtocol.self) { resolver in
            NetworkService(config: resolver.resolve(NetworkConfigurable.self)!)
        }.inObjectScope(.container)
        
        // API 服务
        container.register(APIServiceProtocol.self) { resolver in
            APIService(networkService: resolver.resolve(NetworkServiceProtocol.self)!)
        }.inObjectScope(.container)
    }
    
    /// 注册存储层依赖
    private func registerStorage() {
        // 用户偏好存储
        container.register(UserDefaultsStorageProtocol.self) { _ in
            UserDefaultsStorage()
        }.inObjectScope(.container)
        
        // 安全存储
        container.register(KeychainStorageProtocol.self) { _ in
            KeychainStorage()
        }.inObjectScope(.container)
        
        // 缓存存储
        container.register(CacheStorageProtocol.self) { _ in
            CacheStorage()
        }.inObjectScope(.container)
    }
    
    /// 注册业务服务层依赖
    private func registerServices() {
        // Token管理器
        container.register(TokenManagerProtocol.self) { resolver in
            TokenManager(
                keychainStorage: resolver.resolve(KeychainStorageProtocol.self)!,
                apiService: resolver.resolve(APIServiceProtocol.self)!,
                refreshThresholdMinutes: 5
            )
        }.inObjectScope(.container).initCompleted { resolver, tokenManager in
            // 使用initCompleted解决循环依赖
            if let networkService = resolver.resolve(NetworkServiceProtocol.self) as? NetworkService,
               let tokenProvider = tokenManager as? TokenProviderProtocol {
                networkService.setTokenProvider(tokenProvider)
            }
        }
        
        // 用户服务
        container.register(UserServiceProtocol.self) { resolver in
            UserService(
                apiService: resolver.resolve(APIServiceProtocol.self)!,
                keychainStorage: resolver.resolve(KeychainStorageProtocol.self)!,
                userDefaultsStorage: resolver.resolve(UserDefaultsStorageProtocol.self)!,
                tokenManager: resolver.resolve(TokenManagerProtocol.self)!
            )
        }.inObjectScope(.container)
        
        // 营养服务
        container.register(NutritionServiceProtocol.self) { resolver in
            NutritionService(
                apiService: resolver.resolve(APIServiceProtocol.self)!,
                cacheStorage: resolver.resolve(CacheStorageProtocol.self)!
            )
        }.inObjectScope(.container)
        
        // 推荐服务
        container.register(RecommendationServiceProtocol.self) { resolver in
            RecommendationService(
                apiService: resolver.resolve(APIServiceProtocol.self)!,
                nutritionService: resolver.resolve(NutritionServiceProtocol.self)!
            )
        }.inObjectScope(.container)
    }
    
    /// 注册协调器依赖
    private func registerCoordinators() {
        // 应用主协调器
        container.register(AppCoordinator.self) { _ in
            AppCoordinator()
        }.inObjectScope(.container)
        
        container.register(AppCoordinatorProtocol.self) { resolver in
            resolver.resolve(AppCoordinator.self)!
        }.inObjectScope(.container)
        
        // 登录协调器
        container.register(AuthCoordinator.self) { _ in
            AuthCoordinator()
        }.inObjectScope(.container)
        
        container.register(AuthCoordinatorProtocol.self) { resolver in
            resolver.resolve(AuthCoordinator.self)!
        }.inObjectScope(.container)
        
        // 主页协调器
        container.register(MainCoordinator.self) { _ in
            MainCoordinator()
        }.inObjectScope(.container)
        
        container.register(MainCoordinatorProtocol.self) { resolver in
            resolver.resolve(MainCoordinator.self)!
        }.inObjectScope(.container)
    }
    
    /// 注册ViewModel依赖
    private func registerViewModels() {
        // 登录ViewModel
        container.register(AuthViewModelProtocol.self) { resolver in
            AuthViewModel(userService: resolver.resolve(UserServiceProtocol.self)!)
        }
        
        // 主页ViewModel
        container.register(MainViewModelProtocol.self) { resolver in
            MainViewModel(
                nutritionService: resolver.resolve(NutritionServiceProtocol.self)!,
                recommendationService: resolver.resolve(RecommendationServiceProtocol.self)!
            )
        }
    }
}

// MARK: - Container Extension
extension DIContainer {
    
    /// 注册新的依赖
    func register<T>(_ type: T.Type, factory: @escaping (Resolver) -> T) {
        container.register(type, factory: factory)
    }
    
    /// 注册单例依赖
    func registerSingleton<T>(_ type: T.Type, factory: @escaping (Resolver) -> T) {
        container.register(type, factory: factory).inObjectScope(.container)
    }
}