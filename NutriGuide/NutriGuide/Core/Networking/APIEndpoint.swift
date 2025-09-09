//
//  APIEndpoint.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Moya

enum APIEndpoint {
    // 认证相关
    case loginEmail(identifier: String, password: String, deviceId: String?, rememberMe: Bool?)
    case loginPhone(phone: String, password: String, deviceId: String?, rememberMe: Bool?)
    case loginSMS(phone: String, smsCode: String, deviceId: String?, rememberMe: Bool?)
    case registerEmail(RegisterRequest)
    case registerPhone(phone: String, smsCode: String, deviceId: String?)
    case refreshToken(refreshToken: String)
    case logout
    case sendSMS(phone: String, purpose: String)
    case verifySMS(phone: String, code: String, purpose: String)
    
    // Onboarding相关
    case getProfileStatus
    case createOnboardingProfile(CreateUserProfileRequest)
    case setUserPreferences(CreateUserPreferencesRequest)
    case getUserPreferences
    
    // 用户相关
    case updateProfile(UserProfile)
    
    // 营养相关
    case getNutritionInfo(food: String)
    case getDailyTarget
    case logFoodIntake(FoodIntake)
    
    // 推荐相关
    case getRecommendations
    case getWeeklyPlan
    case getShoppingList
    
    // 用户相关
    case getAllUsers(page: Int?, limit: Int?, sortBy: String?, order: String?)
    case getUserById(id: String)
    case updateUser(id: String, userData: [String: Any])
    case deleteUser(id: String)
    case getUserProfile
    case createUserProfile(profile: UserProfile)
    case updateUserProfile(profile: UserProfile)
    case deleteUserProfile
    case createUserPreferences(preferences: [String: Any])
    case updateUserPreferences(preferences: [String: Any])
    
    // 食物相关
    case getAllFoods(page: Int?, limit: Int?)
    case getFoodById(id: String)
    case searchFoods(query: String, category: String?, limit: Int?)
    case getFoodByBarcode(barcode: String)
    case getFoodCategories
    
    // 食物记录相关
    case getFoodLogs(page: Int?, limit: Int?)
    case createFoodLog(foodId: String, quantity: Double, unit: String, mealType: String)
    case getFoodLogById(id: String)
    case updateFoodLog(id: String, foodId: String, quantity: Double, unit: String, mealType: String)
    case deleteFoodLog(id: String)
    case getDailyFoodLogs(date: String)
    
    // 营养分析相关
    case getDailyNutrition(date: String)
    case getWeeklyNutrition(startDate: String)
    case getMonthlyNutrition(year: Int, month: Int)
    case getNutritionTrends(days: Int?, startDate: String?)
    case getNutritionGoalsProgress
    
    // 膳食计划相关
    case getMealPlans(page: Int?, limit: Int?)
    case createMealPlan(mealPlan: [String: Any])
    case getMealPlanById(id: String)
    case updateMealPlan(id: String, mealPlan: [String: Any])
    case deleteMealPlan(id: String)
    
    // 食谱相关
    case getRecipes(page: Int?, limit: Int?)
    case createRecipe(recipe: [String: Any])
    case getRecipeById(id: String)
    case updateRecipe(id: String, recipe: [String: Any])
    case deleteRecipe(id: String)
    
    // 推荐相关
    case getFoodRecommendations(limit: Int?, preferences: [String]?)
    case getMealPlanRecommendations(limit: Int?, dietType: String?)
    case submitRecommendationFeedback(feedback: [String: Any])
    
    // 购物清单相关
    case getShoppingLists(page: Int?, limit: Int?)
    case createShoppingList(shoppingList: [String: Any])
    case getShoppingListById(id: String)
    case updateShoppingList(id: String, shoppingList: [String: Any])
    case deleteShoppingList(id: String)
    case generateShoppingListFromPlan(planId: String)
    case toggleShoppingListItem(listId: String, foodId: String)
    
    // 电商订单相关
    case getOrders(page: Int?, limit: Int?)
    case createOrder(order: [String: Any])
    case getOrderById(id: String)
    case updateOrderStatus(id: String, status: String)
    case cancelOrder(id: String)
    case getEcommercePlatforms
    case getDeliveryOptions(platformId: String, address: [String: Any])
    
    // 系统相关
    case getHealth
    case getSystemInfo
    case getApiInfo(format: String?, section: String?)
}

extension APIEndpoint: TargetType {
    var baseURL: URL {
        switch self {
        // 系统健康检查端点不在 /api/v1 前缀下
        case .getHealth:
            return URL(string: DIContainer.shared.forceResolve(NetworkConfigurable.self).baseURL)!
        default:
            return URL(string: DIContainer.shared.forceResolve(NetworkConfigurable.self).baseURL + "/api/v1")!
        }
    }
    
    /// 判断是否需要认证
    var requiresAuthentication: Bool {
        switch self {
        // 不需要认证的接口
        case .loginEmail, .loginPhone, .loginSMS,
             .registerEmail, .registerPhone,
             .sendSMS, .verifySMS,
             .getHealth, .getSystemInfo, .getApiInfo:
            return false
        // 刷新Token接口特殊处理
        case .refreshToken:
            return false
        // 其他所有接口都需要认证
        default:
            return true
        }
    }
    
    var path: String {
        switch self {
        // 认证相关
        case .loginEmail: return "/auth/login/email"
        case .loginPhone: return "/auth/login/phone"
        case .loginSMS: return "/auth/login/sms"
        case .registerEmail: return "/auth/register/email"
        case .registerPhone: return "/auth/register/phone"
        case .refreshToken: return "/auth/refresh"
        case .logout: return "/auth/logout"
        case .sendSMS: return "/auth/sms/send"
        case .verifySMS: return "/auth/sms/verify"
        
        // Onboarding相关
        case .getProfileStatus: return "/users/profile/status"
        case .createOnboardingProfile: return "/users/profile/onboarding"
        case .setUserPreferences, .getUserPreferences: return "/users/profile/preferences"
        
        // 用户相关
        case .getAllUsers: return "/users"
        case .getUserById(let id): return "/users/\(id)"
        case .updateUser(let id, _): return "/users/\(id)"
        case .deleteUser(let id): return "/users/\(id)"
        case .getUserProfile: return "/users/profile"
        case .createUserProfile: return "/users/profile"
        case .updateUserProfile: return "/users/profile"
        case .deleteUserProfile: return "/users/profile"
        case .createUserPreferences: return "/users/preferences"
        case .updateUserPreferences: return "/users/preferences"
        
        // 新增的用户相关端点
        case .updateProfile: return "/users/profile"
        
        // 新增的营养相关端点
        case .getNutritionInfo: return "/nutrition/info"
        case .getDailyTarget: return "/nutrition/target/daily"
        case .logFoodIntake: return "/nutrition/intake"
        
        // 新增的推荐相关端点
        case .getRecommendations: return "/recommendations"
        case .getWeeklyPlan: return "/meal-plans/weekly"
        case .getShoppingList: return "/shopping-lists/auto"
        
        // 食物相关
        case .getAllFoods: return "/foods"
        case .getFoodById(let id): return "/foods/\(id)"
        case .searchFoods: return "/foods/search"
        case .getFoodByBarcode: return "/foods/barcode"
        case .getFoodCategories: return "/foods/categories"
        
        // 食物记录相关
        case .getFoodLogs: return "/food-logs"
        case .createFoodLog: return "/food-logs"
        case .getFoodLogById(let id): return "/food-logs/\(id)"
        case .updateFoodLog(let id, _, _, _, _): return "/food-logs/\(id)"
        case .deleteFoodLog(let id): return "/food-logs/\(id)"
        case .getDailyFoodLogs: return "/food-logs/daily"
        
        // 营养分析相关
        case .getDailyNutrition: return "/nutrition/daily"
        case .getWeeklyNutrition: return "/nutrition/weekly"
        case .getMonthlyNutrition: return "/nutrition/monthly"
        case .getNutritionTrends: return "/nutrition/trends"
        case .getNutritionGoalsProgress: return "/nutrition/goals/progress"
        
        // 膳食计划相关
        case .getMealPlans: return "/meal-plans"
        case .createMealPlan: return "/meal-plans"
        case .getMealPlanById(let id): return "/meal-plans/\(id)"
        case .updateMealPlan(let id, _): return "/meal-plans/\(id)"
        case .deleteMealPlan(let id): return "/meal-plans/\(id)"
        
        // 食谱相关
        case .getRecipes: return "/recipes"
        case .createRecipe: return "/recipes"
        case .getRecipeById(let id): return "/recipes/\(id)"
        case .updateRecipe(let id, _): return "/recipes/\(id)"
        case .deleteRecipe(let id): return "/recipes/\(id)"
        
        // 推荐相关
        case .getFoodRecommendations: return "/recommendations/foods"
        case .getMealPlanRecommendations: return "/recommendations/meal-plans"
        case .submitRecommendationFeedback: return "/recommendations/feedback"
        
        // 购物清单相关
        case .getShoppingLists: return "/shopping-lists"
        case .createShoppingList: return "/shopping-lists"
        case .getShoppingListById(let id): return "/shopping-lists/\(id)"
        case .updateShoppingList(let id, _): return "/shopping-lists/\(id)"
        case .deleteShoppingList(let id): return "/shopping-lists/\(id)"
        case .generateShoppingListFromPlan(let planId): return "/shopping-lists/generate/\(planId)"
        case .toggleShoppingListItem(let listId, let foodId): return "/shopping-lists/\(listId)/items/\(foodId)/toggle"
        
        // 电商订单相关
        case .getOrders: return "/orders"
        case .createOrder: return "/orders"
        case .getOrderById(let id): return "/orders/\(id)"
        case .updateOrderStatus(let id, _): return "/orders/\(id)/status"
        case .cancelOrder(let id): return "/orders/\(id)/cancel"
        case .getEcommercePlatforms: return "/ecommerce/platforms"
        case .getDeliveryOptions: return "/ecommerce/delivery-options"
        
        // 系统相关
        case .getHealth: return "/health"
        case .getSystemInfo: return "/system/info"
        case .getApiInfo: return "/system/api-info"
        }
    }
    
    var method: Moya.Method {
        switch self {
        // POST 方法
        case .loginEmail, .loginPhone, .loginSMS,
             .registerEmail, .registerPhone,
             .refreshToken, .logout,
             .sendSMS, .verifySMS,
             .createOnboardingProfile,
             .createUserProfile, .createUserPreferences,
             .createFoodLog, .createMealPlan, .createRecipe,
             .createShoppingList, .createOrder,
             .submitRecommendationFeedback,
             .generateShoppingListFromPlan,
             .logFoodIntake:
            return .post
        
        // PUT 方法
        case .setUserPreferences,
             .updateUser, .updateUserProfile, .updateUserPreferences,
             .updateFoodLog, .updateMealPlan, .updateRecipe,
             .updateShoppingList, .updateOrderStatus,
             .updateProfile:
            return .put
        
        // DELETE 方法
        case .deleteUser, .deleteUserProfile,
             .deleteFoodLog, .deleteMealPlan, .deleteRecipe,
             .deleteShoppingList, .cancelOrder:
            return .delete
        
        // PATCH 方法
        case .toggleShoppingListItem:
            return .patch
        
        // GET 方法 (默认)
        default:
            return .get
        }
    }
    
    var task: Task {
        switch self {
        // 认证相关
        case .loginEmail(let identifier, let password, let deviceId, let rememberMe):
            var params: [String: Any] = [
                "identifier": identifier,
                "password": password
            ]
            if let deviceId = deviceId { params["deviceId"] = deviceId }
            if let rememberMe = rememberMe { params["rememberMe"] = rememberMe }
            return .requestParameters(parameters: params, encoding: JSONEncoding.default)
            
        case .loginPhone(let phone, let password, let deviceId, let rememberMe):
            var params: [String: Any] = [
                "phone": phone,
                "password": password
            ]
            if let deviceId = deviceId { params["deviceId"] = deviceId }
            if let rememberMe = rememberMe { params["rememberMe"] = rememberMe }
            return .requestParameters(parameters: params, encoding: JSONEncoding.default)
            
        case .loginSMS(let phone, let smsCode, let deviceId, let rememberMe):
            var params: [String: Any] = [
                "phone": phone,
                "smsCode": smsCode
            ]
            if let deviceId = deviceId { params["deviceId"] = deviceId }
            if let rememberMe = rememberMe { params["rememberMe"] = rememberMe }
            return .requestParameters(parameters: params, encoding: JSONEncoding.default)
            
        case .registerEmail(let request):
            return .requestJSONEncodable(request)
            
        case .registerPhone(let phone, let smsCode, let deviceId):
            var params: [String: Any] = [
                "phone": phone,
                "smsCode": smsCode
            ]
            if let deviceId = deviceId { params["deviceId"] = deviceId }
            return .requestParameters(parameters: params, encoding: JSONEncoding.default)
            
        case .refreshToken(let token):
            return .requestParameters(parameters: ["refreshToken": token], encoding: JSONEncoding.default)
            
        case .sendSMS(let phone, let purpose):
            return .requestParameters(parameters: ["phone": phone, "purpose": purpose], encoding: JSONEncoding.default)
            
        case .verifySMS(let phone, let code, let purpose):
            return .requestParameters(parameters: ["phone": phone, "code": code, "purpose": purpose], encoding: JSONEncoding.default)
        
        // Onboarding相关
        case .getProfileStatus, .getUserPreferences:
            return .requestPlain
            
        case .createOnboardingProfile(let request):
            return .requestJSONEncodable(request)
            
        case .setUserPreferences(let request):
            return .requestJSONEncodable(request)
        
        // 用户相关
        case .getAllUsers(let page, let limit, let sortBy, let order):
            var params: [String: Any] = [:]
            if let page = page { params["page"] = page }
            if let limit = limit { params["limit"] = limit }
            if let sortBy = sortBy { params["sortBy"] = sortBy }
            if let order = order { params["order"] = order }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .updateUser(_, let userData):
            return .requestParameters(parameters: userData, encoding: JSONEncoding.default)
            
        case .createUserProfile(let profile), .updateUserProfile(let profile):
            return .requestJSONEncodable(profile)
            
        case .createUserPreferences(let preferences), .updateUserPreferences(let preferences):
            return .requestParameters(parameters: preferences, encoding: JSONEncoding.default)
        
        // 新增的用户相关端点
        case .updateProfile(let profile):
            return .requestJSONEncodable(profile)
        
        // 新增的营养相关端点
        case .getNutritionInfo(let food):
            return .requestParameters(parameters: ["food": food], encoding: URLEncoding.queryString)
            
        case .logFoodIntake(let intake):
            return .requestJSONEncodable(intake)
        
        // 食物相关
        case .getAllFoods(let page, let limit):
            var params: [String: Any] = [:]
            if let page = page { params["page"] = page }
            if let limit = limit { params["limit"] = limit }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .searchFoods(let query, let category, let limit):
            var params: [String: Any] = ["query": query]
            if let category = category { params["category"] = category }
            if let limit = limit { params["limit"] = limit }
            return .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .getFoodByBarcode(let barcode):
            return .requestParameters(parameters: ["barcode": barcode], encoding: URLEncoding.queryString)
        
        // 食物记录相关
        case .getFoodLogs(let page, let limit):
            var params: [String: Any] = [:]
            if let page = page { params["page"] = page }
            if let limit = limit { params["limit"] = limit }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .createFoodLog(let foodId, let quantity, let unit, let mealType):
            return .requestParameters(parameters: [
                "foodId": foodId,
                "quantity": quantity,
                "unit": unit,
                "mealType": mealType
            ], encoding: JSONEncoding.default)
            
        case .updateFoodLog(_, let foodId, let quantity, let unit, let mealType):
            return .requestParameters(parameters: [
                "foodId": foodId,
                "quantity": quantity,
                "unit": unit,
                "mealType": mealType
            ], encoding: JSONEncoding.default)
            
        case .getDailyFoodLogs(let date):
            return .requestParameters(parameters: ["date": date], encoding: URLEncoding.queryString)
        
        // 营养分析相关
        case .getDailyNutrition(let date):
            return .requestParameters(parameters: ["date": date], encoding: URLEncoding.queryString)
            
        case .getWeeklyNutrition(let startDate):
            return .requestParameters(parameters: ["startDate": startDate], encoding: URLEncoding.queryString)
            
        case .getMonthlyNutrition(let year, let month):
            return .requestParameters(parameters: ["year": year, "month": month], encoding: URLEncoding.queryString)
            
        case .getNutritionTrends(let days, let startDate):
            var params: [String: Any] = [:]
            if let days = days { params["days"] = days }
            if let startDate = startDate { params["startDate"] = startDate }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        
        // 膳食计划相关
        case .getMealPlans(let page, let limit):
            var params: [String: Any] = [:]
            if let page = page { params["page"] = page }
            if let limit = limit { params["limit"] = limit }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .createMealPlan(let mealPlan), .updateMealPlan(_, let mealPlan):
            return .requestParameters(parameters: mealPlan, encoding: JSONEncoding.default)
        
        // 食谱相关
        case .getRecipes(let page, let limit):
            var params: [String: Any] = [:]
            if let page = page { params["page"] = page }
            if let limit = limit { params["limit"] = limit }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .createRecipe(let recipe), .updateRecipe(_, let recipe):
            return .requestParameters(parameters: recipe, encoding: JSONEncoding.default)
        
        // 推荐相关
        case .getFoodRecommendations(let limit, let preferences):
            var params: [String: Any] = [:]
            if let limit = limit { params["limit"] = limit }
            if let preferences = preferences { params["preferences"] = preferences }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .getMealPlanRecommendations(let limit, let dietType):
            var params: [String: Any] = [:]
            if let limit = limit { params["limit"] = limit }
            if let dietType = dietType { params["dietType"] = dietType }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .submitRecommendationFeedback(let feedback):
            return .requestParameters(parameters: feedback, encoding: JSONEncoding.default)
        
        // 购物清单相关
        case .getShoppingLists(let page, let limit):
            var params: [String: Any] = [:]
            if let page = page { params["page"] = page }
            if let limit = limit { params["limit"] = limit }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .createShoppingList(let shoppingList), .updateShoppingList(_, let shoppingList):
            return .requestParameters(parameters: shoppingList, encoding: JSONEncoding.default)
        
        // 电商订单相关
        case .getOrders(let page, let limit):
            var params: [String: Any] = [:]
            if let page = page { params["page"] = page }
            if let limit = limit { params["limit"] = limit }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
            
        case .createOrder(let order):
            return .requestParameters(parameters: order, encoding: JSONEncoding.default)
            
        case .updateOrderStatus(_, let status):
            return .requestParameters(parameters: ["status": status], encoding: JSONEncoding.default)
            
        case .getDeliveryOptions(let platformId, let address):
            return .requestParameters(parameters: [
                "platformId": platformId,
                "address": address
            ], encoding: URLEncoding.queryString)
        
        // 系统相关
        case .getApiInfo(let format, let section):
            var params: [String: Any] = [:]
            if let format = format { params["format"] = format }
            if let section = section { params["section"] = section }
            return params.isEmpty ? .requestPlain : .requestParameters(parameters: params, encoding: URLEncoding.queryString)
        
        // 默认情况
        default:
            return .requestPlain
        }
    }
    
    var headers: [String : String]? {
        return DIContainer.shared.forceResolve(NetworkConfigurable.self).headers
    }
    
    var validationType: ValidationType {
        return .successCodes
    }
    
    var sampleData: Data {
        return Data()
    }
}