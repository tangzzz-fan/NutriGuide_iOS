//
//  NutritionService.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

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