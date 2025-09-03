//
//  NutritionServiceProtocol.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

// MARK: - 营养服务协议

/// 营养服务协议
protocol NutritionServiceProtocol {
    func getNutritionInfo(for food: String) -> AnyPublisher<NutritionInfo, NetworkError>
    func analyzeRecipe(_ recipe: Recipe) -> AnyPublisher<NutritionAnalysis, NetworkError>
    func getDailyNutritionTarget(for user: User) -> AnyPublisher<NutritionTarget, NetworkError>
    func logFoodIntake(_ intake: FoodIntake) -> AnyPublisher<Bool, NetworkError>
}