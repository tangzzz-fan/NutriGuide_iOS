//
//  ServiceProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

// MARK: - 网络服务协议

/// 网络配置协议
protocol NetworkConfigurable {
    var baseURL: String { get }
    var timeout: TimeInterval { get }
    var headers: [String: String] { get }
}

/// 网络服务协议
protocol NetworkServiceProtocol {
    func request<T: Decodable>(_ endpoint: APIEndpoint) -> AnyPublisher<T, NetworkError>
    func request(_ endpoint: APIEndpoint) -> AnyPublisher<Data, NetworkError>
}

/// API服务协议
protocol APIServiceProtocol {
    func execute<T: Decodable>(_ request: APIRequest<T>) -> AnyPublisher<T, NetworkError>
}

// MARK: - 存储服务协议

/// UserDefaults存储协议
protocol UserDefaultsStorageProtocol {
    func save<T: Codable>(_ object: T, for key: String)
    func load<T: Codable>(_ type: T.Type, for key: String) -> T?
    func remove(for key: String)
    func clear()
}

/// Keychain存储协议
protocol KeychainStorageProtocol {
    func save(_ data: Data, for key: String) -> Bool
    func load(for key: String) -> Data?
    func remove(for key: String) -> Bool
    func clear() -> Bool
}

/// NSCache存储协议
protocol CacheStorageProtocol {
    func save<T: Codable>(_ object: T, for key: String)
    func load<T: Codable>(_ type: T.Type, for key: String) -> T?
    func remove(for key: String)
    func clear()
}

// MARK: - 业务服务协议

/// 用户服务协议
protocol UserServiceProtocol {
    func login(email: String, password: String) -> AnyPublisher<User, NetworkError>
    func loginWithPhone(phone: String, password: String) -> AnyPublisher<User, NetworkError>
    func loginWithSms(phone: String, smsCode: String) -> AnyPublisher<User, NetworkError>
    func sendSmsCode(phone: String, type: String) -> AnyPublisher<Bool, NetworkError>
    func register(request: RegisterRequest) -> AnyPublisher<User, NetworkError>
    func logout() -> AnyPublisher<Bool, NetworkError>
    func getCurrentUser() -> AnyPublisher<User?, Never>
    func isAuthenticated() -> AnyPublisher<Bool, Never>
    func updateProfile(_ profile: UserProfile) -> AnyPublisher<User, NetworkError>
}

/// 营养服务协议
protocol NutritionServiceProtocol {
    func getNutritionInfo(for food: String) -> AnyPublisher<NutritionInfo, NetworkError>
    func analyzeRecipe(_ recipe: Recipe) -> AnyPublisher<NutritionAnalysis, NetworkError>
    func getDailyNutritionTarget(for user: User) -> AnyPublisher<NutritionTarget, NetworkError>
    func logFoodIntake(_ intake: FoodIntake) -> AnyPublisher<Bool, NetworkError>
}

/// 推荐服务协议
protocol RecommendationServiceProtocol {
    func getPersonalizedRecipes(for user: User) -> AnyPublisher<[Recipe], NetworkError>
    func getWeeklyMealPlan(for user: User) -> AnyPublisher<WeeklyMealPlan, NetworkError>
    func getShoppingList(for plan: WeeklyMealPlan) -> AnyPublisher<ShoppingList, NetworkError>
    func getAlternativeIngredients(for ingredient: Ingredient) -> AnyPublisher<[Ingredient], NetworkError>
}

/// 购物服务协议
protocol ShoppingServiceProtocol {
    func searchProducts(query: String) -> AnyPublisher<[Product], NetworkError>
    func getProductDetails(productId: String) -> AnyPublisher<ProductDetail, NetworkError>
    func addToCart(_ item: CartItem) -> AnyPublisher<Bool, NetworkError>
    func getCart() -> AnyPublisher<Cart, NetworkError>
    func checkout(_ cart: Cart) -> AnyPublisher<Order, NetworkError>
}

// MARK: - Coordinator协议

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

// MARK: - ViewModel协议

/// 认证ViewModel协议
protocol AuthViewModelProtocol: ViewModelProtocol {
    var isAuthenticated: Bool { get }
    func login(email: String, password: String)
    func register(request: RegisterRequest)
    func logout()
}

/// 主页ViewModel协议
protocol MainViewModelProtocol: ViewModelProtocol {
    var todayRecommendations: [Recipe] { get }
    var nutritionProgress: NutritionProgress { get }
    func loadTodayData()
    func refreshRecommendations()
}

/// 膳食计划ViewModel协议
protocol MealPlanViewModelProtocol: ViewModelProtocol {
    var weeklyPlan: WeeklyMealPlan? { get }
    var selectedDate: Date { get set }
    func loadWeeklyPlan()
    func generateNewPlan()
    func replaceRecipe(_ oldRecipe: Recipe, with newRecipe: Recipe)
}

/// 购物ViewModel协议
protocol ShoppingViewModelProtocol: ViewModelProtocol {
    var shoppingList: ShoppingList? { get }
    var cart: Cart { get }
    func loadShoppingList()
    func addToCart(_ item: CartItem)
    func removeFromCart(_ itemId: String)
    func checkout()
}

// MARK: - Repository协议

/// 用户Repository协议
protocol UserRepositoryProtocol {
    func saveUser(_ user: User) -> AnyPublisher<Bool, Error>
    func getUser() -> AnyPublisher<User?, Error>
    func deleteUser() -> AnyPublisher<Bool, Error>
}

/// 营养Repository协议
protocol NutritionRepositoryProtocol {
    func saveFoodIntake(_ intake: FoodIntake) -> AnyPublisher<Bool, Error>
    func getFoodIntakes(for date: Date) -> AnyPublisher<[FoodIntake], Error>
    func saveNutritionTarget(_ target: NutritionTarget) -> AnyPublisher<Bool, Error>
    func getNutritionTarget() -> AnyPublisher<NutritionTarget?, Error>
}

/// 食谱Repository协议  
protocol RecipeRepositoryProtocol {
    func saveFavoriteRecipe(_ recipe: Recipe) -> AnyPublisher<Bool, Error>
    func getFavoriteRecipes() -> AnyPublisher<[Recipe], Error>
    func removeFavoriteRecipe(_ recipeId: String) -> AnyPublisher<Bool, Error>
    func saveRecipeHistory(_ recipe: Recipe) -> AnyPublisher<Bool, Error>
    func getRecipeHistory() -> AnyPublisher<[Recipe], Error>
}
