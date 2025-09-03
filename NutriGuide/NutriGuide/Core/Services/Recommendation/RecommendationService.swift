//
//  RecommendationService.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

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