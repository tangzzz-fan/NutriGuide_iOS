//
//  BaseModels.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 基础模型协议

/// 可标识模型协议
protocol Identifiable {
    associatedtype ID: Hashable
    var id: ID { get }
}

/// 可比较模型协议
protocol Comparable {
    func isEqual(to other: Self) -> Bool
}

/// 可验证模型协议
protocol ValidatableModel {
    func validate() -> ValidationResult
}

// MARK: - 基础响应模型

/// API响应基础模型 - 匹配后端ResponseDto格式
struct APIResponse<T: Decodable>: Decodable {
    let statusCode: Int
    let message: String?
    let data: T?
    
    enum CodingKeys: String, CodingKey {
        case statusCode
        case message
        case data
    }
    
    // 兼容性属性，用于判断请求是否成功
    var success: Bool {
        return (200...299).contains(statusCode)
    }
}

/// 分页响应模型
struct PaginatedResponse<T: Codable>: Codable {
    let items: [T]
    let totalCount: Int
    let page: Int
    let pageSize: Int
    let hasMore: Bool
    
    enum CodingKeys: String, CodingKey {
        case items
        case totalCount = "total_count"
        case page
        case pageSize = "page_size"
        case hasMore = "has_more"
    }
}

// MARK: - 用户相关模型

/// 用户模型 - 匹配后端AuthUserResponseDto格式
struct User: Codable, Identifiable {
    let id: String
    let username: String
    let email: String
    let firstName: String
    let lastName: String
    let fullName: String
    let phone: String?
    let isEmailVerified: Bool
    let isActive: Bool
    let lastLoginAt: Date?
    let createdAt: Date
    
    // 可选的用户资料信息 - 只有在特定接口才会返回
    let profile: UserProfile?
    
    enum CodingKeys: String, CodingKey {
        case id
        case username
        case email
        case firstName
        case lastName
        case fullName
        case phone
        case isEmailVerified
        case isActive
        case lastLoginAt
        case createdAt
        case profile
    }
    
    // 自定义初始化器，处理缺失的可选字段和提供更好的错误信息
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        #if DEBUG
        print("[User] 开始解析用户数据")
        #endif
        
        do {
            id = try container.decode(String.self, forKey: .id)
            username = try container.decode(String.self, forKey: .username)
            email = try container.decode(String.self, forKey: .email)
            firstName = try container.decode(String.self, forKey: .firstName)
            lastName = try container.decode(String.self, forKey: .lastName)
            fullName = try container.decode(String.self, forKey: .fullName)
            phone = try container.decodeIfPresent(String.self, forKey: .phone)
            isEmailVerified = try container.decode(Bool.self, forKey: .isEmailVerified)
            isActive = try container.decode(Bool.self, forKey: .isActive)
            
            // 处理可能为null或缺失的日期字段
            lastLoginAt = try container.decodeIfPresent(Date.self, forKey: .lastLoginAt)
            createdAt = try container.decode(Date.self, forKey: .createdAt)
            
            // profile 字段可能不存在，默认为 nil
            profile = try container.decodeIfPresent(UserProfile.self, forKey: .profile)
            
            #if DEBUG
            print("[User] 用户数据解析成功: id=\(id), username=\(username), email=\(email)")
            print("[User] 日期字段: createdAt=\(createdAt), lastLoginAt=\(lastLoginAt?.description ?? "nil")")
            print("[User] profile字段: \(profile != nil ? "存在" : "不存在")")
            #endif
            
        } catch {
            #if DEBUG
            print("[User] 用户数据解析失败: \(error)")
            
            // 输出详细的解析错误信息
            if let decodingError = error as? DecodingError {
                switch decodingError {
                case .keyNotFound(let key, let context):
                    print("[User] 缺少必需字段: \(key.stringValue) at \(context.codingPath)")
                case .typeMismatch(let type, let context):
                    print("[User] 类型不匹配: 期望 \(type) at \(context.codingPath)")
                case .valueNotFound(let type, let context):
                    print("[User] 值不存在: \(type) at \(context.codingPath)")
                case .dataCorrupted(let context):
                    print("[User] 数据损坏: \(context.debugDescription) at \(context.codingPath)")
                @unknown default:
                    print("[User] 未知解析错误: \(decodingError)")
                }
            }
            #endif
            throw error
        }
    }
    
    // 计算属性，用于向后兼容
    var nickname: String? {
        return username
    }
    
    var avatar: String? {
        return nil // 暂时不支持头像
    }
    
    var updatedAt: Date {
        return createdAt // 暂时使用创建时间
    }
}

/// 用户资料模型
struct UserProfile: Codable {
    let gender: Gender
    let age: Int
    let height: Double // cm
    let weight: Double // kg
    let activityLevel: ActivityLevel
    let healthGoals: [HealthGoal]
    let dietaryRestrictions: [DietaryRestriction]
    let allergies: [String]
    
    enum Gender: String, Codable, CaseIterable {
        case male = "male"
        case female = "female"
        case other = "other"
        
        var localizedName: String {
            switch self {
            case .male: return "男性"
            case .female: return "女性"
            case .other: return "其他"
            }
        }
    }
    
    enum ActivityLevel: String, Codable, CaseIterable {
        case sedentary = "sedentary"
        case lightlyActive = "lightly_active"
        case moderatelyActive = "moderately_active"
        case veryActive = "very_active"
        case extraActive = "extra_active"
        
        var localizedName: String {
            switch self {
            case .sedentary: return "久坐不动"
            case .lightlyActive: return "轻度活动"
            case .moderatelyActive: return "中度活动"
            case .veryActive: return "高度活动"
            case .extraActive: return "极度活动"
            }
        }
        
        var multiplier: Double {
            switch self {
            case .sedentary: return 1.2
            case .lightlyActive: return 1.375
            case .moderatelyActive: return 1.55
            case .veryActive: return 1.725
            case .extraActive: return 1.9
            }
        }
    }
    
    enum HealthGoal: String, Codable, CaseIterable {
        case maintainWeight = "maintain_weight"
        case loseWeight = "lose_weight"
        case gainWeight = "gain_weight"
        case buildMuscle = "build_muscle"
        case improveHealth = "improve_health"
        
        var localizedName: String {
            switch self {
            case .maintainWeight: return "维持体重"
            case .loseWeight: return "减肥"
            case .gainWeight: return "增重"
            case .buildMuscle: return "增肌"
            case .improveHealth: return "改善健康"
            }
        }
    }
    
    enum DietaryRestriction: String, Codable, CaseIterable {
        case vegetarian = "vegetarian"
        case vegan = "vegan"
        case glutenFree = "gluten_free"
        case dairyFree = "dairy_free"
        case lowCarb = "low_carb"
        case lowFat = "low_fat"
        case lowSodium = "low_sodium"
        
        var localizedName: String {
            switch self {
            case .vegetarian: return "素食主义"
            case .vegan: return "纯素食主义"
            case .glutenFree: return "无麸质"
            case .dairyFree: return "无乳制品"
            case .lowCarb: return "低碳水"
            case .lowFat: return "低脂"
            case .lowSodium: return "低钠"
            }
        }
    }
}

/// 注册请求模型
struct RegisterRequest: Codable, ValidatableModel {
    let email: String
    let password: String
    let confirmPassword: String
    let nickname: String?
    
    func validate() -> ValidationResult {
        var errors: [String] = []
        
        // 邮箱验证
        if email.isEmpty {
            errors.append("邮箱不能为空")
        } else if !isValidEmail(email) {
            errors.append("邮箱格式不正确")
        }
        
        // 密码验证
        if password.isEmpty {
            errors.append("密码不能为空")
        } else if password.count < 6 {
            errors.append("密码长度至少6位")
        }
        
        // 确认密码验证
        if password != confirmPassword {
            errors.append("两次输入的密码不一致")
        }
        
        return errors.isEmpty ? .valid : .invalid(errors: errors)
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegex = #"^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$"#
        return NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email)
    }
}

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

// MARK: - 购物相关模型

/// 购物清单模型
struct ShoppingList: Codable, Identifiable {
    let id: String
    let name: String
    let items: [ShoppingItem]
    let estimatedTotal: Double
    let createdAt: Date
}

/// 购物项模型
struct ShoppingItem: Codable, Identifiable {
    let id: String
    let ingredient: Ingredient
    let quantity: Double
    let unit: String
    let estimatedPrice: Double
    let isCompleted: Bool
}

/// 商品模型
struct Product: Codable, Identifiable {
    let id: String
    let name: String
    let brand: String?
    let price: Double
    let unit: String
    let imageURL: String?
    let description: String?
    let category: String
    let rating: Double
    let reviewCount: Int
}

/// 商品详情模型
struct ProductDetail: Codable {
    let product: Product
    let nutritionInfo: NutritionInfo?
    let images: [String]
    let specifications: [String: String]
    let reviews: [ProductReview]
}

/// 商品评价模型
struct ProductReview: Codable, Identifiable {
    let id: String
    let userId: String
    let userName: String
    let rating: Double
    let comment: String
    let createdAt: Date
}

/// 购物车模型
struct Cart: Codable {
    let items: [CartItem]
    let totalItems: Int
    let totalPrice: Double
    let estimatedDeliveryTime: Date?
}

/// 购物车项模型
struct CartItem: Codable, Identifiable {
    let id: String
    let product: Product
    let quantity: Int
    let subtotal: Double
}

/// 订单模型
struct Order: Codable, Identifiable {
    let id: String
    let items: [CartItem]
    let totalAmount: Double
    let status: OrderStatus
    let deliveryAddress: Address
    let estimatedDeliveryTime: Date
    let createdAt: Date
    
    enum OrderStatus: String, Codable {
        case pending = "pending"
        case confirmed = "confirmed"
        case preparing = "preparing"
        case shipping = "shipping"
        case delivered = "delivered"
        case cancelled = "cancelled"
        
        var localizedName: String {
            switch self {
            case .pending: return "待确认"
            case .confirmed: return "已确认"
            case .preparing: return "备货中"
            case .shipping: return "配送中"
            case .delivered: return "已送达"
            case .cancelled: return "已取消"
            }
        }
    }
}

/// 地址模型
struct Address: Codable, Identifiable {
    let id: String
    let name: String
    let phone: String
    let province: String
    let city: String
    let district: String
    let street: String
    let detail: String
    let isDefault: Bool
    
    var fullAddress: String {
        return "\(province)\(city)\(district)\(street)\(detail)"
    }
}