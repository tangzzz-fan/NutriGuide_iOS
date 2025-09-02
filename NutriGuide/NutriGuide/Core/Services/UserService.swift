//
//  UserService.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine
import SwiftyBeaver

final class UserService: UserServiceProtocol {
    private let apiService: APIServiceProtocol
    private let keychainStorage: KeychainStorageProtocol
    private let userDefaultsStorage: UserDefaultsStorageProtocol
    private let tokenManager: TokenManagerProtocol
    
    init(apiService: APIServiceProtocol, 
         keychainStorage: KeychainStorageProtocol,
         userDefaultsStorage: UserDefaultsStorageProtocol,
         tokenManager: TokenManagerProtocol) {
        self.apiService = apiService
        self.keychainStorage = keychainStorage
        self.userDefaultsStorage = userDefaultsStorage
        self.tokenManager = tokenManager
    }
    
    func login(email: String, password: String) -> AnyPublisher<User, NetworkError> {
        let request = APIRequest<LoginResponse>(endpoint: .loginEmail(
            identifier: email,
            password: password,
            deviceId: UIDevice.current.identifierForVendor?.uuidString,
            rememberMe: true
        ))
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] loginResponse in
                self?.saveUserSession(loginResponse)
            })
            .map { $0.user }
            .catch { [weak self] error in
                // 处理401错误，清理无效的本地会话
                if case .unauthorized = error {
                    self?.clearUserSession()
                }
                return Fail<User, NetworkError>(error: error)
            }
            .eraseToAnyPublisher()
    }
    
    func register(request: RegisterRequest) -> AnyPublisher<User, NetworkError> {
        let apiRequest = APIRequest<LoginResponse>(endpoint: .registerEmail(request))
        return apiService.execute(apiRequest)
            .handleEvents(receiveOutput: { [weak self] loginResponse in
                self?.saveUserSession(loginResponse)
            })
            .map { $0.user }
            .eraseToAnyPublisher()
    }
    
    func logout() -> AnyPublisher<Bool, NetworkError> {
        let request = APIRequest<Bool>(endpoint: .logout)
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] _ in
                self?.clearUserSession()
            })
            .catch { [weak self] error in
                // 即使服务端登出失败，也要清理本地会话
                self?.clearUserSession()
                return Just(true).setFailureType(to: NetworkError.self)
            }
            .eraseToAnyPublisher()
    }
    
    func getCurrentUser() -> AnyPublisher<User?, Never> {
        if let userData = userDefaultsStorage.load(User.self, for: Constants.StorageKeys.userProfile) {
            return Just(userData).eraseToAnyPublisher()
        }
        return Just(nil).eraseToAnyPublisher()
    }
    
    /// 检查是否有有效的登录状态
    func isAuthenticated() -> AnyPublisher<Bool, Never> {
        return Just(tokenManager.getCurrentToken()?.isExpired == false)
            .eraseToAnyPublisher()
    }
    
    /// 手机号登录
    func loginWithPhone(phone: String, password: String) -> AnyPublisher<User, NetworkError> {
        let request = APIRequest<LoginResponse>(endpoint: .loginPhone(
            phone: phone,
            password: password,
            deviceId: UIDevice.current.identifierForVendor?.uuidString,
            rememberMe: true
        ))
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] loginResponse in
                self?.saveUserSession(loginResponse)
            })
            .map { $0.user }
            .catch { [weak self] error in
                // 处理401错误，清理无效的本地会话
                if case .unauthorized = error {
                    self?.clearUserSession()
                }
                return Fail<User, NetworkError>(error: error)
            }
            .eraseToAnyPublisher()
    }
    
    /// 手机号SMS验证码登录
    func loginWithSms(phone: String, smsCode: String) -> AnyPublisher<User, NetworkError> {
        let request = APIRequest<LoginResponse>(endpoint: .loginSMS(
            phone: phone,
            smsCode: smsCode,
            deviceId: UIDevice.current.identifierForVendor?.uuidString,
            rememberMe: true
        ))
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] loginResponse in
                self?.saveUserSession(loginResponse)
            })
            .map { $0.user }
            .catch { [weak self] error in
                // 处理401错误，清理无效的本地会话
                if case .unauthorized = error {
                    self?.clearUserSession()
                }
                return Fail<User, NetworkError>(error: error)
            }
            .eraseToAnyPublisher()
    }
    
    /// 发送SMS验证码
    func sendSmsCode(phone: String, type: String) -> AnyPublisher<Bool, NetworkError> {
        let request = APIRequest<Bool>(endpoint: .sendSMS(phone: phone, purpose: type))
        return apiService.execute(request)
            .map { _ in true }
            .eraseToAnyPublisher()
    }
    func registerWithPhone(phone: String, smsCode: String) -> AnyPublisher<User, NetworkError> {
        let request = APIRequest<LoginResponse>(endpoint: .registerPhone(
            phone: phone,
            smsCode: smsCode,
            deviceId: UIDevice.current.identifierForVendor?.uuidString
        ))
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] loginResponse in
                self?.saveUserSession(loginResponse)
            })
            .map { $0.user }
            .eraseToAnyPublisher()
    }
    
    func updateProfile(_ profile: UserProfile) -> AnyPublisher<User, NetworkError> {
        let request = APIRequest<User>(endpoint: .updateProfile(profile))
        return apiService.execute(request)
            .handleEvents(receiveOutput: { [weak self] user in
                self?.userDefaultsStorage.save(user, for: Constants.StorageKeys.userProfile)
            })
            .eraseToAnyPublisher()
    }
    
    private func saveUserSession(_ loginResponse: LoginResponse) {
        // 保存用户信息到 UserDefaults
        userDefaultsStorage.save(loginResponse.user, for: Constants.StorageKeys.userProfile)
        
        // 保存真实的Token到TokenManager
        let authToken = AuthToken(
            accessToken: loginResponse.accessToken,
            refreshToken: loginResponse.refreshToken,
            tokenType: "Bearer",
            expiresIn: loginResponse.expiresIn
        )
        
        _ = tokenManager.saveToken(authToken)
        
        // 发送登录成功通知
        NotificationCenter.default.post(name: Constants.NotificationNames.userDidLogin, object: loginResponse.user)
    }
    
    private func clearUserSession() {
        userDefaultsStorage.remove(for: Constants.StorageKeys.userProfile)
        tokenManager.clearToken()
        
        // 发送登出通知
        NotificationCenter.default.post(name: Constants.NotificationNames.userDidLogout, object: nil)
    }
}

final class NutritionService: NutritionServiceProtocol {
    private let apiService: APIServiceProtocol
    private let cacheStorage: CacheStorageProtocol
    
    init(apiService: APIServiceProtocol, cacheStorage: CacheStorageProtocol) {
        self.apiService = apiService
        self.cacheStorage = cacheStorage
    }
    
    func getNutritionInfo(for food: String) -> AnyPublisher<NutritionInfo, NetworkError> {
        let request = APIRequest<NutritionInfo>(endpoint: .getNutritionInfo(food: food))
        return apiService.execute(request)
    }
    
    func analyzeRecipe(_ recipe: Recipe) -> AnyPublisher<NutritionAnalysis, NetworkError> {
        // 模拟营养分析
        let analysis = NutritionAnalysis(
            totalNutrition: recipe.nutrition,
            servingSize: Double(recipe.servings),
            servingUnit: "人份",
            healthScore: 85.0,
            recommendations: ["营养均衡", "适合减脂期间食用"]
        )
        
        return Just(analysis)
            .setFailureType(to: NetworkError.self)
            .eraseToAnyPublisher()
    }
    
    func getDailyNutritionTarget(for user: User) -> AnyPublisher<NutritionTarget, NetworkError> {
        let request = APIRequest<NutritionTarget>(endpoint: .getDailyTarget)
        return apiService.execute(request)
    }
    
    func logFoodIntake(_ intake: FoodIntake) -> AnyPublisher<Bool, NetworkError> {
        let request = APIRequest<Bool>(endpoint: .logFoodIntake(intake))
        return apiService.execute(request)
    }
}

final class RecommendationService: RecommendationServiceProtocol {
    private let apiService: APIServiceProtocol
    private let nutritionService: NutritionServiceProtocol
    
    init(apiService: APIServiceProtocol, nutritionService: NutritionServiceProtocol) {
        self.apiService = apiService
        self.nutritionService = nutritionService
    }
    
    func getPersonalizedRecipes(for user: User) -> AnyPublisher<[Recipe], NetworkError> {
        let request = APIRequest<[Recipe]>(endpoint: .getRecommendations)
        return apiService.execute(request)
    }
    
    func getWeeklyMealPlan(for user: User) -> AnyPublisher<WeeklyMealPlan, NetworkError> {
        let request = APIRequest<WeeklyMealPlan>(endpoint: .getWeeklyPlan)
        return apiService.execute(request)
    }
    
    func getShoppingList(for plan: WeeklyMealPlan) -> AnyPublisher<ShoppingList, NetworkError> {
        let request = APIRequest<ShoppingList>(endpoint: .getShoppingList)
        return apiService.execute(request)
    }
    
    func getAlternativeIngredients(for ingredient: Ingredient) -> AnyPublisher<[Ingredient], NetworkError> {
        // 模拟获取替代食材
        return Just([])
            .setFailureType(to: NetworkError.self)
            .eraseToAnyPublisher()
    }
}

// MARK: - ViewModels

final class AuthViewModel: ObservableObject, StandardViewModel, AuthViewModelProtocol {
    typealias Input = Void
    typealias Output = Void
    
    @Published var isAuthenticated = false
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    
    // StandardViewModel required properties
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    var cancellables = Set<AnyCancellable>()
    
    let userService: UserServiceProtocol
    
    init(userService: UserServiceProtocol) {
        self.userService = userService
        checkAuthenticationStatus()
    }
    
    func transform(input: Input) -> Output {
        // 这个方法在当前上下文中不需要具体实现
        return ()
    }
    
    func showErrorMessage(_ message: String) {
        DispatchQueue.main.async {
            self.errorMessage = message
        }
    }
    
    // MARK: - Protocol Methods
    
    func onAppear() {
        // 页面出现时的逻辑
    }
    
    func onDisappear() {
        // 页面消失时的逻辑
    }
    
    func onDestroy() {
        cancellables.removeAll()
    }
    
    func startLoading() {
        isLoading = true
    }
    
    func stopLoading() {
        isLoading = false
    }
    
    var hasError: Bool {
        return errorMessage != nil
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    func handleError(_ error: Error) {
        stopLoading()
        if let networkError = error as? NetworkError {
            showErrorMessage(networkError.localizedDescription)
        } else {
            showErrorMessage(error.localizedDescription)
        }
    }
    
    func login(email: String, password: String) {
        startLoading()
        
        userService.login(email: email, password: password)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.stopLoading()
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] user in
                    self?.isAuthenticated = true
                    print("User logged in successfully: \(user.email)")
                }
            )
            .store(in: &cancellables)
    }
    
    func register(request: RegisterRequest) {
        startLoading()
        
        userService.register(request: request)
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.stopLoading()
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] user in
                    self?.isAuthenticated = true
                    print("User registered successfully: \(user.email)")
                }
            )
            .store(in: &cancellables)
    }
    
    func logout() {
        startLoading()
        
        userService.logout()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.stopLoading()
                    if case .failure(let error) = completion {
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] _ in
                    self?.isAuthenticated = false
                    print("User logged out successfully")
                }
            )
            .store(in: &cancellables)
    }
    
    private func checkAuthenticationStatus() {
        userService.isAuthenticated().sink { [weak self] isAuth in
            DispatchQueue.main.async {
                self?.isAuthenticated = isAuth
            }
        }
        .store(in: &cancellables)
    }
}

final class MainViewModel: ObservableObject, StandardViewModel, MainViewModelProtocol {
    typealias Input = Void
    typealias Output = Void
    
    @Published var todayRecommendations: [Recipe] = []
    @Published var nutritionProgress = NutritionProgress(
        target: NutritionTarget(
            dailyCalories: 2000,
            protein: 100,
            carbohydrates: 250,
            fat: 67,
            fiber: 25,
            sodium: 2300,
            water: 2000
        ),
        consumed: NutritionInfo(
            calories: 1200,
            protein: 60,
            carbohydrates: 150,
            fat: 40,
            fiber: 15,
            sugar: 30,
            sodium: 1200,
            vitamins: [:],
            minerals: [:]
        ),
        date: Date()
    )
    
    // StandardViewModel required properties
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    var cancellables = Set<AnyCancellable>()
    
    private let nutritionService: NutritionServiceProtocol
    private let recommendationService: RecommendationServiceProtocol
    
    init(nutritionService: NutritionServiceProtocol, recommendationService: RecommendationServiceProtocol) {
        self.nutritionService = nutritionService
        self.recommendationService = recommendationService
    }
    
    func transform(input: Input) -> Output {
        // 这个方法在当前上下文中不需要具体实现
        return ()
    }
    
    func showErrorMessage(_ message: String) {
        DispatchQueue.main.async {
            self.errorMessage = message
        }
    }
    
    // MARK: - Protocol Methods
    
    func onDestroy() {
        cancellables.removeAll()
    }
    
    func startLoading() {
        isLoading = true
    }
    
    func stopLoading() {
        isLoading = false
    }
    
    var hasError: Bool {
        return errorMessage != nil
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    func handleError(_ error: Error) {
        stopLoading()
        if let networkError = error as? NetworkError {
            showErrorMessage(networkError.localizedDescription)
        } else {
            showErrorMessage(error.localizedDescription)
        }
    }
    
    func onDisappear() {
        // 页面消失时的逻辑
    }
    
    func onAppear() {
        loadTodayData()
    }
    
    func loadTodayData() {
        refreshRecommendations()
        // 加载营养进度等其他数据
    }
    
    func refreshRecommendations() {
        // 模拟加载推荐数据
        let mockRecipes = [
            Recipe(
                id: "1",
                name: "蒸蛋羹",
                description: "嫩滑香甜的蒸蛋羹",
                imageURL: nil,
                ingredients: [],
                instructions: ["将鸡蛋打散", "加入温水搅拌", "蒸制10分钟"],
                cookingTime: 15,
                difficulty: .easy,
                servings: 1,
                tags: ["高蛋白", "易消化"],
                nutrition: NutritionInfo(
                    calories: 150,
                    protein: 12,
                    carbohydrates: 2,
                    fat: 10,
                    fiber: 0,
                    sugar: 1,
                    sodium: 150,
                    vitamins: [:],
                    minerals: [:]
                ),
                rating: 4.5,
                reviewCount: 123
            )
        ]
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.todayRecommendations = mockRecipes
        }
    }
}