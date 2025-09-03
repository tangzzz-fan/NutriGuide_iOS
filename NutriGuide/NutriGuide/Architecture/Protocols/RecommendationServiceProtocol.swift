//
//  RecommendationServiceProtocol.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

// MARK: - 推荐服务协议

/// 推荐服务协议
protocol RecommendationServiceProtocol {
    func getPersonalizedRecipes(for user: User) -> AnyPublisher<[Recipe], NetworkError>
    func getWeeklyMealPlan(for user: User) -> AnyPublisher<WeeklyMealPlan, NetworkError>
    func getShoppingList(for plan: WeeklyMealPlan) -> AnyPublisher<ShoppingList, NetworkError>
    func getAlternativeIngredients(for ingredient: Ingredient) -> AnyPublisher<[Ingredient], NetworkError>
}