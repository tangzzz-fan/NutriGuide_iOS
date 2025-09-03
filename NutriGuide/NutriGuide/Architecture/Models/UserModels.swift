//
//  UserModels.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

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