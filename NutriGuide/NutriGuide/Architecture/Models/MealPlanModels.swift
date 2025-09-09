//
//  MealPlanModels.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import SwiftUI

// MARK: - MealPlan Models

struct MealPlan: Identifiable, Codable {
    let id: String
    let mealType: MealType
    let scheduledTime: Date
    let foods: [Food]
    var isCompleted: Bool
    
    var timeString: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "zh_CN")
        return formatter.string(from: scheduledTime)
    }
    
    var totalCalories: Double {
        foods.reduce(0) { $0 + $1.calories }
    }
    
    var totalProtein: Double {
        foods.reduce(0) { $0 + $1.protein }
    }
    
    var totalCarbs: Double {
        foods.reduce(0) { $0 + $1.carbs }
    }
    
    var totalFat: Double {
        foods.reduce(0) { $0 + $1.fat }
    }
    
    static func sampleMeal(for date: Date) -> MealPlan {
        let calendar = Calendar.current
        let mealTime = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date
        
        return MealPlan(
            id: UUID().uuidString,
            mealType: .lunch,
            scheduledTime: mealTime,
            foods: [
                Food(id: UUID().uuidString, name: "示例食物", calories: 200, protein: 15.0, carbs: 25.0, fat: 8.0)
            ],
            isCompleted: false
        )
    }
}

enum MealType: String, CaseIterable, Codable {
    case breakfast = "breakfast"
    case lunch = "lunch"
    case dinner = "dinner"
    case snack = "snack"
    
    var displayName: String {
        switch self {
        case .breakfast:
            return "早餐"
        case .lunch:
            return "午餐"
        case .dinner:
            return "晚餐"
        case .snack:
            return "加餐"
        }
    }
    
    var icon: String {
        switch self {
        case .breakfast:
            return "sun.rise"
        case .lunch:
            return "sun.max"
        case .dinner:
            return "moon"
        case .snack:
            return "leaf"
        }
    }
    
    var color: Color {
        switch self {
        case .breakfast:
            return .orange
        case .lunch:
            return .blue
        case .dinner:
            return .purple
        case .snack:
            return .green
        }
    }
}

struct Food: Identifiable, Codable {
    let id: String
    let name: String
    let calories: Double
    let protein: Double
    let carbs: Double
    let fat: Double
    
    init(id: String, name: String, calories: Double, protein: Double, carbs: Double, fat: Double) {
        self.id = id
        self.name = name
        self.calories = calories
        self.protein = protein
        self.carbs = carbs
        self.fat = fat
    }
}
