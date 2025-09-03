//
//  ViewModelSpecificProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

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