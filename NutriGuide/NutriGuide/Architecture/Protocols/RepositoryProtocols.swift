//
//  RepositoryProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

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