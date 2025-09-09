//
//  OnboardingModels.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import Foundation

// MARK: - Onboarding请求模型

/// 用户资料创建请求模型 - 匹配后端CreateUserProfileDto
struct CreateUserProfileRequest: Codable {
    let gender: String
    let age: Int
    let height: Double // cm
    let weight: Double // kg
    let activityLevel: ActivityLevel
    let mainGoal: HealthGoal
    let targetWeight: Double?
    let goalTimeline: Int? // weeks
    let healthConditions: [HealthCondition]?
    let allergies: [String]?
    let sleepSchedule: SleepSchedule?
}

/// 用户偏好设置请求模型 - 匹配后端CreateUserPreferencesDto
struct CreateUserPreferencesRequest: Codable {
    let selectedDietaryGuidelineId: String?
    let tastePreferences: [TastePreference]?
    let regionalHabits: [RegionalCuisine]?
    let dietaryRestrictions: [DietaryRestriction]?
    let cookingTimePreference: Int? // minutes
    let cookingSkill: CookingSkill?
    let budgetPerMeal: BudgetLevel?
    let dislikedIngredients: [String]?
    let favoriteIngredients: [String]?
    let mealTiming: MealTiming?
    let nutritionFocus: NutritionFocus?
}

// MARK: - Onboarding响应模型

/// 用户资料响应模型 - 匹配后端UserProfileResponseDto
struct UserProfileResponse: Codable, Identifiable {
    let id: String
    let userId: String
    let gender: String
    let age: Int
    let height: Double
    let weight: Double
    let activityLevel: String
    let mainGoal: String
    let targetWeight: Double?
    let goalTimeline: Int?
    let healthConditions: [String]?
    let allergies: [String]?
    let sleepSchedule: SleepSchedule?
    let bmi: Double
    let bmiCategory: String
    let bmr: Int
    let tdee: Int
    let dailyCalories: Int
    let macros: MacronutrientRecommendations
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId, gender, age, height, weight, activityLevel, mainGoal
        case targetWeight, goalTimeline, healthConditions, allergies, sleepSchedule
        case bmi, bmiCategory, bmr, tdee, dailyCalories, macros
        case createdAt, updatedAt
    }
}

/// 用户偏好响应模型 - 匹配后端UserPreferencesResponseDto
struct UserPreferencesResponse: Codable, Identifiable {
    let id: String
    let userId: String
    let selectedDietaryGuidelineId: String?
    let tastePreferences: [String]?
    let regionalHabits: [String]?
    let dietaryRestrictions: [String]?
    let cookingTimePreference: Int?
    let cookingSkill: String?
    let budgetPerMeal: String?
    let dislikedIngredients: [String]?
    let favoriteIngredients: [String]?
    let mealTiming: MealTiming?
    let nutritionFocus: NutritionFocus?
    let createdAt: String
    let updatedAt: String
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case userId, selectedDietaryGuidelineId, tastePreferences, regionalHabits
        case dietaryRestrictions, cookingTimePreference, cookingSkill, budgetPerMeal
        case dislikedIngredients, favoriteIngredients, mealTiming, nutritionFocus
        case createdAt, updatedAt
    }
}

/// 资料状态响应模型
struct ProfileStatusResponse: Codable {
    let hasProfile: Bool
}

/// 营养素推荐模型
struct MacronutrientRecommendations: Codable {
    let protein: Int // grams
    let carbohydrates: Int // grams
    let fat: Int // grams
}

// MARK: - 子模型

/// 睡眠时间表模型
struct SleepSchedule: Codable {
    let bedtime: String // "HH:mm"
    let wakeTime: String // "HH:mm"
    let averageHours: Double // 4-12
}

/// 用餐时间模型
struct MealTiming: Codable {
    let breakfast: String // "HH:mm"
    let lunch: String // "HH:mm"
    let dinner: String // "HH:mm"
    let snacks: [String]? // ["HH:mm"]
}

/// 营养重点模型
struct NutritionFocus: Codable {
    let prioritizeProtein: Bool
    let limitSodium: Bool
    let increaseFiber: Bool
    let limitSugar: Bool
    let focusOnVitamins: [String]?
}

// MARK: - 枚举定义

/// 活动水平枚举 - 匹配后端ActivityLevel
enum ActivityLevel: String, CaseIterable, Codable {
    case sedentary = "sedentary"
    case lightlyActive = "lightly_active"
    case moderatelyActive = "moderately_active"
    case veryActive = "very_active"
    case extremelyActive = "extremely_active"
    
    var localizedName: String {
        switch self {
        case .sedentary: return "久坐不动"
        case .lightlyActive: return "轻度活动"
        case .moderatelyActive: return "中度活动"
        case .veryActive: return "高度活动"
        case .extremelyActive: return "极度活动"
        }
    }
    
    var description: String {
        switch self {
        case .sedentary: return "办公室工作，很少运动"
        case .lightlyActive: return "轻度运动，每周1-3次"
        case .moderatelyActive: return "中度运动，每周3-5次"
        case .veryActive: return "高强度运动，每周6-7次"
        case .extremelyActive: return "专业运动员或体力劳动者"
        }
    }
    
    var multiplier: Double {
        switch self {
        case .sedentary: return 1.2
        case .lightlyActive: return 1.375
        case .moderatelyActive: return 1.55
        case .veryActive: return 1.725
        case .extremelyActive: return 1.9
        }
    }
}

/// 健康目标枚举 - 匹配后端HealthGoal
enum HealthGoal: String, CaseIterable, Codable {
    case weightLoss = "weight_loss"
    case weightGain = "weight_gain"
    case weightMaintain = "weight_maintain"
    case muscleGain = "muscle_gain"
    case improveHealth = "improve_health"
    case manageCondition = "manage_condition"
    
    var localizedName: String {
        switch self {
        case .weightLoss: return "减重"
        case .weightGain: return "增重"
        case .weightMaintain: return "维持体重"
        case .muscleGain: return "增肌"
        case .improveHealth: return "改善健康"
        case .manageCondition: return "疾病管理"
        }
    }
    
    var description: String {
        switch self {
        case .weightLoss: return "通过合理饮食和运动减轻体重"
        case .weightGain: return "健康地增加体重和肌肉量"
        case .weightMaintain: return "保持当前健康的体重"
        case .muscleGain: return "增加肌肉量，提升体型"
        case .improveHealth: return "改善整体健康状况"
        case .manageCondition: return "管理特定健康状况"
        }
    }
}

/// 健康状况枚举 - 匹配后端HealthCondition
enum HealthCondition: String, CaseIterable, Codable {
    case none = "none"
    case diabetes = "diabetes"
    case hypertension = "hypertension"
    case heartDisease = "heart_disease"
    case cholesterol = "high_cholesterol"
    
    var localizedName: String {
        switch self {
        case .none: return "无"
        case .diabetes: return "糖尿病"
        case .hypertension: return "高血压"
        case .heartDisease: return "心脏病"
        case .cholesterol: return "高胆固醇"
        }
    }
}

/// 口味偏好枚举 - 匹配后端TastePreference
enum TastePreference: String, CaseIterable, Codable {
    case sweet = "sweet"
    case sour = "sour"
    case bitter = "bitter"
    case spicy = "spicy"
    case umami = "umami"
    case salty = "salty"
    
    var localizedName: String {
        switch self {
        case .sweet: return "甜味"
        case .sour: return "酸味"
        case .bitter: return "苦味"
        case .spicy: return "辣味"
        case .umami: return "鲜味"
        case .salty: return "咸味"
        }
    }
}

/// 地方菜系枚举 - 匹配后端RegionalCuisine
enum RegionalCuisine: String, CaseIterable, Codable {
    case sichuan = "sichuan"
    case cantonese = "cantonese"
    case shandong = "shandong"
    case jiangsu = "jiangsu"
    case zhejiang = "zhejiang"
    case fujian = "fujian"
    case hunan = "hunan"
    case anhui = "anhui"
    
    var localizedName: String {
        switch self {
        case .sichuan: return "川菜"
        case .cantonese: return "粤菜"
        case .shandong: return "鲁菜"
        case .jiangsu: return "苏菜"
        case .zhejiang: return "浙菜"
        case .fujian: return "闽菜"
        case .hunan: return "湘菜"
        case .anhui: return "徽菜"
        }
    }
}

/// 饮食限制枚举 - 匹配后端DietaryRestriction
enum DietaryRestriction: String, CaseIterable, Codable {
    case vegetarian = "vegetarian"
    case vegan = "vegan"
    case pescatarian = "pescatarian"
    case halal = "halal"
    case kosher = "kosher"
    case glutenFree = "gluten_free"
    case dairyFree = "dairy_free"
    case lowCarb = "low_carb"
    case keto = "keto"
    case paleo = "paleo"
    case noPork = "no_pork"
    case noBeef = "no_beef"
    case noSeafood = "no_seafood"
    
    var localizedName: String {
        switch self {
        case .vegetarian: return "素食主义"
        case .vegan: return "纯素食主义"
        case .pescatarian: return "鱼素主义"
        case .halal: return "清真饮食"
        case .kosher: return "犹太洁食"
        case .glutenFree: return "无麸质"
        case .dairyFree: return "无乳制品"
        case .lowCarb: return "低碳水"
        case .keto: return "生酮饮食"
        case .paleo: return "原始饮食"
        case .noPork: return "不吃猪肉"
        case .noBeef: return "不吃牛肉"
        case .noSeafood: return "不吃海鲜"
        }
    }
}

/// 烹饪技能枚举 - 匹配后端CookingSkill
enum CookingSkill: String, CaseIterable, Codable {
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
    case expert = "expert"
    
    var localizedName: String {
        switch self {
        case .beginner: return "初学者"
        case .intermediate: return "中级"
        case .advanced: return "高级"
        case .expert: return "专家级"
        }
    }
    
    var description: String {
        switch self {
        case .beginner: return "简单的煮、蒸、炒"
        case .intermediate: return "能做家常菜"
        case .advanced: return "能做复杂料理"
        case .expert: return "专业厨师水平"
        }
    }
}

/// 预算水平枚举 - 匹配后端BudgetLevel
enum BudgetLevel: String, CaseIterable, Codable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case unlimited = "unlimited"
    
    var localizedName: String {
        switch self {
        case .low: return "经济型"
        case .medium: return "中等"
        case .high: return "高端"
        case .unlimited: return "不限预算"
        }
    }
    
    var priceRange: String {
        switch self {
        case .low: return "每餐 ¥10-20"
        case .medium: return "每餐 ¥20-50"
        case .high: return "每餐 ¥50-100"
        case .unlimited: return "不限制"
        }
    }
}

// MARK: - Onboarding状态模型

/// Onboarding流程状态
enum OnboardingStep: Int, CaseIterable {
    case welcome = 0
    case basicInfo = 1
    case activityLevel = 2
    case healthGoals = 3
    case preferences = 4
    case completed = 5
    
    var title: String {
        switch self {
        case .welcome: return "欢迎"
        case .basicInfo: return "基本信息"
        case .activityLevel: return "活动水平"
        case .healthGoals: return "健康目标"
        case .preferences: return "饮食偏好"
        case .completed: return "完成"
        }
    }
    
    var subtitle: String {
        switch self {
        case .welcome: return "让我们开始你的健康之旅"
        case .basicInfo: return "告诉我们一些基本信息"
        case .activityLevel: return "你的日常活动水平如何？"
        case .healthGoals: return "你的健康目标是什么？"
        case .preferences: return "设置你的饮食偏好"
        case .completed: return "设置完成！"
        }
    }
    
    var progress: Double {
        return Double(rawValue) / Double(OnboardingStep.allCases.count - 1)
    }
    
    var isLast: Bool {
        return self == .completed
    }
    
    var next: OnboardingStep? {
        return OnboardingStep(rawValue: rawValue + 1)
    }
    
    var previous: OnboardingStep? {
        return OnboardingStep(rawValue: rawValue - 1)
    }
}

/// Onboarding数据容器
class OnboardingData: ObservableObject {
    // 基本信息
    @Published var gender: String = ""
    @Published var age: Int = 25
    @Published var height: Int = 170
    @Published var weight: Int = 65
    
    // 活动水平
    @Published var activityLevel: ActivityLevel = .sedentary
    
    // 健康目标
    @Published var mainGoal: HealthGoal = .improveHealth
    @Published var targetWeight: String = ""
    @Published var goalTimeline: String = ""
    @Published var healthConditions: [HealthCondition] = []
    @Published var allergies: [String] = []
    
    // 睡眠时间表
    @Published var bedtime: Date = Calendar.current.date(from: DateComponents(hour: 23, minute: 0)) ?? Date()
    @Published var wakeTime: Date = Calendar.current.date(from: DateComponents(hour: 7, minute: 0)) ?? Date()
    @Published var averageHours: Double = 8.0
    
    // 饮食偏好
    @Published var tastePreferences: [TastePreference] = []
    @Published var regionalHabits: [RegionalCuisine] = []
    @Published var dietaryRestrictions: [DietaryRestriction] = []
    @Published var cookingTimePreference: Int = 30
    @Published var cookingSkill: CookingSkill = .beginner
    @Published var budgetPerMeal: BudgetLevel = .medium
    @Published var dislikedIngredients: [String] = []
    @Published var favoriteIngredients: [String] = []
    
    // 用餐时间
    @Published var breakfastTime: Date = Calendar.current.date(from: DateComponents(hour: 8, minute: 0)) ?? Date()
    @Published var lunchTime: Date = Calendar.current.date(from: DateComponents(hour: 12, minute: 0)) ?? Date()
    @Published var dinnerTime: Date = Calendar.current.date(from: DateComponents(hour: 18, minute: 0)) ?? Date()
    @Published var snackTimes: [Date] = []
    
    // 营养重点
    @Published var prioritizeProtein: Bool = false
    @Published var limitSodium: Bool = false
    @Published var increaseFiber: Bool = false
    @Published var limitSugar: Bool = false
    @Published var focusOnVitamins: [String] = []
    
    /// 生成创建用户资料的请求
    func createProfileRequest() -> CreateUserProfileRequest {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        let sleepSchedule = SleepSchedule(
            bedtime: formatter.string(from: bedtime),
            wakeTime: formatter.string(from: wakeTime),
            averageHours: averageHours
        )
        
        return CreateUserProfileRequest(
            gender: gender,
            age: age,
            height: Double(height),
            weight: Double(weight),
            activityLevel: activityLevel,
            mainGoal: mainGoal,
            targetWeight: targetWeight.isEmpty ? nil : Double(targetWeight),
            goalTimeline: goalTimeline.isEmpty ? nil : Int(goalTimeline),
            healthConditions: healthConditions.isEmpty ? nil : healthConditions,
            allergies: allergies.isEmpty ? nil : allergies,
            sleepSchedule: sleepSchedule
        )
    }
    
    /// 生成创建用户偏好的请求
    func createPreferencesRequest() -> CreateUserPreferencesRequest {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        let mealTiming = MealTiming(
            breakfast: formatter.string(from: breakfastTime),
            lunch: formatter.string(from: lunchTime),
            dinner: formatter.string(from: dinnerTime),
            snacks: snackTimes.isEmpty ? nil : snackTimes.map { formatter.string(from: $0) }
        )
        
        let nutritionFocus = NutritionFocus(
            prioritizeProtein: prioritizeProtein,
            limitSodium: limitSodium,
            increaseFiber: increaseFiber,
            limitSugar: limitSugar,
            focusOnVitamins: focusOnVitamins.isEmpty ? nil : focusOnVitamins
        )
        
        return CreateUserPreferencesRequest(
            selectedDietaryGuidelineId: nil,
            tastePreferences: tastePreferences.isEmpty ? nil : tastePreferences,
            regionalHabits: regionalHabits.isEmpty ? nil : regionalHabits,
            dietaryRestrictions: dietaryRestrictions.isEmpty ? nil : dietaryRestrictions,
            cookingTimePreference: cookingTimePreference,
            cookingSkill: cookingSkill,
            budgetPerMeal: budgetPerMeal,
            dislikedIngredients: dislikedIngredients.isEmpty ? nil : dislikedIngredients,
            favoriteIngredients: favoriteIngredients.isEmpty ? nil : favoriteIngredients,
            mealTiming: mealTiming,
            nutritionFocus: nutritionFocus
        )
    }
    
    /// 验证基本信息是否完整
    func validateBasicInfo() -> Bool {
        return !gender.isEmpty &&
               age >= 10 && age <= 120 &&
               height >= 100 && height <= 250 &&
               weight >= 30 && weight <= 300
    }
    
    /// 重置所有数据
    func reset() {
        gender = ""
        age = 25
        height = 170
        weight = 65
        activityLevel = .sedentary
        mainGoal = .improveHealth
        targetWeight = ""
        goalTimeline = ""
        healthConditions = []
        allergies = []
        tastePreferences = []
        regionalHabits = []
        dietaryRestrictions = []
        cookingTimePreference = 30
        cookingSkill = .beginner
        budgetPerMeal = .medium
        dislikedIngredients = []
        favoriteIngredients = []
        prioritizeProtein = false
        limitSodium = false
        increaseFiber = false
        limitSugar = false
        focusOnVitamins = []
    }
}
