//
//  RecipeModels.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 食谱相关模型

/// 食材模型
struct Ingredient: Codable, Identifiable {
    let id: String
    let name: String
    let quantity: Double
    let unit: String
    let category: IngredientCategory
    let nutrition: NutritionInfo
    
    enum IngredientCategory: String, Codable, CaseIterable {
        case vegetables = "vegetables"
        case fruits = "fruits"
        case grains = "grains"
        case proteins = "proteins"
        case dairy = "dairy"
        case fats = "fats"
        case spices = "spices"
        
        var localizedName: String {
            switch self {
            case .vegetables: return "蔬菜"
            case .fruits: return "水果"
            case .grains: return "谷物"
            case .proteins: return "蛋白质"
            case .dairy: return "乳制品"
            case .fats: return "油脂"
            case .spices: return "调料"
            }
        }
    }
}

/// 食谱模型
struct Recipe: Codable, Identifiable {
    let id: String
    let name: String
    let description: String
    let imageURL: String?
    let ingredients: [Ingredient]
    let instructions: [String]
    let cookingTime: Int // minutes
    let difficulty: Difficulty
    let servings: Int
    let tags: [String]
    let nutrition: NutritionInfo
    let rating: Double
    let reviewCount: Int
    
    enum Difficulty: String, Codable, CaseIterable {
        case easy = "easy"
        case medium = "medium"
        case hard = "hard"
        
        var localizedName: String {
            switch self {
            case .easy: return "简单"
            case .medium: return "中等"
            case .hard: return "困难"
            }
        }
    }
}

/// 每周膳食计划模型
struct WeeklyMealPlan: Codable, Identifiable {
    let id: String
    let startDate: Date
    let endDate: Date
    let dailyPlans: [DailyMealPlan]
    let totalNutrition: NutritionInfo
    let estimatedCost: Double
}

/// 每日膳食计划模型
struct DailyMealPlan: Codable, Identifiable {
    let id: String
    let date: Date
    let breakfast: Recipe?
    let lunch: Recipe?
    let dinner: Recipe?
    let snacks: [Recipe]
    let dailyNutrition: NutritionInfo
}