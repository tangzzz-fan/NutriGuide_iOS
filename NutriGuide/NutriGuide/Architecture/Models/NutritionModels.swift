//
//  NutritionModels.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 营养相关模型

/// 营养信息模型
struct NutritionInfo: Codable {
    let calories: Double
    let protein: Double // g
    let carbohydrates: Double // g
    let fat: Double // g
    let fiber: Double // g
    let sugar: Double // g
    let sodium: Double // mg
    let vitamins: [String: Double]
    let minerals: [String: Double]
}

/// 营养目标模型
struct NutritionTarget: Codable {
    let dailyCalories: Double
    let protein: Double
    let carbohydrates: Double
    let fat: Double
    let fiber: Double
    let sodium: Double
    let water: Double // ml
}

/// 营养分析模型
struct NutritionAnalysis: Codable {
    let totalNutrition: NutritionInfo
    let servingSize: Double
    let servingUnit: String
    let healthScore: Double // 0-100
    let recommendations: [String]
}

/// 营养进度模型
struct NutritionProgress: Codable {
    let target: NutritionTarget
    let consumed: NutritionInfo
    let date: Date
    
    var caloriesProgress: Double {
        consumed.calories / target.dailyCalories
    }
    
    var proteinProgress: Double {
        consumed.protein / target.protein
    }
    
    var carbsProgress: Double {
        consumed.carbohydrates / target.carbohydrates
    }
    
    var fatProgress: Double {
        consumed.fat / target.fat
    }
}

/// 食物摄入记录模型
struct FoodIntake: Codable, Identifiable {
    let id: String
    let foodName: String
    let quantity: Double
    let unit: String
    let nutrition: NutritionInfo
    let mealType: MealType
    let timestamp: Date
    
    enum MealType: String, Codable, CaseIterable {
        case breakfast = "breakfast"
        case lunch = "lunch"
        case dinner = "dinner"
        case snack = "snack"
        
        var localizedName: String {
            switch self {
            case .breakfast: return "早餐"
            case .lunch: return "午餐"
            case .dinner: return "晚餐"
            case .snack: return "加餐"
            }
        }
    }
}