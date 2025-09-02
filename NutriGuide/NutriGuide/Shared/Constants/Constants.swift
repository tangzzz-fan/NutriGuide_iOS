//
//  Constants.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import SwiftUI

// MARK: - App 常量

struct Constants {
    
    // MARK: - App Info
    struct App {
        static let name = "膳食指南家"
        static let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        static let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        static let bundleId = Bundle.main.bundleIdentifier ?? "com.azir.NutriGuide"
    }
    
    // MARK: - API
    struct API {
        static let baseURL = "https://api.nutriguide.com"
        static let apiVersion = "v1"
        static let timeout: TimeInterval = 30.0
        
        struct Endpoints {
            static let auth = "/auth"
            static let users = "/users"
            static let nutrition = "/nutrition"
            static let recipes = "/recipes"
            static let recommendations = "/recommendations"
            static let shopping = "/shopping"
        }
    }
    
    // MARK: - UI Constants
    struct UI {
        static let cornerRadius: CGFloat = 12
        static let shadowRadius: CGFloat = 8
        static let shadowOpacity: Float = 0.1
        static let shadowOffset = CGSize(width: 0, height: 2)
        static let borderWidth: CGFloat = 1
        static let animationDuration: Double = 0.3
        
        struct Spacing {
            static let tiny: CGFloat = 4
            static let small: CGFloat = 8
            static let medium: CGFloat = 16
            static let large: CGFloat = 24
            static let extraLarge: CGFloat = 32
        }
        
        struct IconSize {
            static let small: CGFloat = 16
            static let medium: CGFloat = 24
            static let large: CGFloat = 32
            static let extraLarge: CGFloat = 48
        }
    }
    
    // MARK: - System Images
    struct SystemImages {
        static let home = "house.fill"
        static let meal = "fork.knife"
        static let shopping = "cart.fill"
        static let profile = "person.fill"
        static let add = "plus.circle.fill"
        static let search = "magnifyingglass"
        static let favorite = "heart.fill"
        static let settings = "gearshape.fill"
        static let back = "chevron.left"
        static let close = "xmark"
        static let edit = "pencil"
        static let delete = "trash"
        static let share = "square.and.arrow.up"
        static let camera = "camera.fill"
        static let photo = "photo.fill"
        static let calendar = "calendar"
        static let clock = "clock.fill"
        static let star = "star.fill"
        static let check = "checkmark.circle.fill"
        static let error = "exclamationmark.triangle.fill"
        static let info = "info.circle.fill"
        static let warning = "exclamationmark.circle.fill"
    }
    
    // MARK: - 数据限制
    struct Limits {
        static let maxUsernameLength = 20
        static let minPasswordLength = 6
        static let maxPasswordLength = 128
        static let maxBioLength = 200
        static let maxRecipeNameLength = 50
        static let maxInstructionLength = 500
        static let maxIngredients = 20
        static let maxInstructions = 20
        static let maxPhotosPerRecipe = 5
    }
    
    // MARK: - 缓存键
    struct CacheKeys {
        static let userProfile = "user_profile"
        static let recentRecipes = "recent_recipes"
        static let favoriteRecipes = "favorite_recipes"
        static let nutritionTarget = "nutrition_target"
        static let dailyIntake = "daily_intake"
        static let appSettings = "app_settings"
        static let onboardingCompleted = "onboarding_completed"
        static let lastSyncDate = "last_sync_date"
    }
    
    // MARK: - 存储键
    struct StorageKeys {
        static let userProfile = "user_profile"
        static let authToken = "auth_token" // 新的完整Token存储
        static let accessToken = "access_token" // 保留兼容性
        static let refreshToken = "refresh_token" // 保留兼容性
        static let nutritionTarget = "nutrition_target"
        static let dailyIntake = "daily_intake"
        static let appSettings = "app_settings"
        static let lastSyncDate = "last_sync_date"
    }
    
    // MARK: - 通知名称
    struct NotificationNames {
        static let userDidLogin = Notification.Name("UserDidLogin")
        static let userDidLogout = Notification.Name("UserDidLogout")
        static let profileDidUpdate = Notification.Name("ProfileDidUpdate")
        static let nutritionTargetDidUpdate = Notification.Name("NutritionTargetDidUpdate")
        static let mealPlanDidUpdate = Notification.Name("MealPlanDidUpdate")
        static let shoppingListDidUpdate = Notification.Name("ShoppingListDidUpdate")
    }
    
    // MARK: - 错误消息
    struct ErrorMessages {
        static let networkError = "网络连接失败，请检查网络设置"
        static let serverError = "服务器错误，请稍后重试"
        static let authenticationError = "认证失败，请重新登录"
        static let validationError = "输入信息有误，请检查后重试"
        static let unknownError = "未知错误，请稍后重试"
        static let permissionDenied = "权限不足，无法执行此操作"
        static let dataNotFound = "未找到相关数据"
        static let operationCancelled = "操作已取消"
        static let requestTimeout = "请求超时，请重试"
    }
    
    // MARK: - 成功消息
    struct SuccessMessages {
        static let loginSuccess = "登录成功"
        static let registerSuccess = "注册成功"
        static let profileUpdateSuccess = "个人信息更新成功"
        static let passwordChangeSuccess = "密码修改成功"
        static let dataSyncSuccess = "数据同步成功"
        static let recipeAddedToFavorites = "已添加到收藏"
        static let recipeRemovedFromFavorites = "已从收藏中移除"
        static let mealPlanGenerated = "膳食计划生成成功"
        static let shoppingListGenerated = "购物清单生成成功"
    }
    
    // MARK: - 占位符文本
    struct Placeholders {
        static let email = "请输入邮箱地址"
        static let password = "请输入密码"
        static let confirmPassword = "请确认密码"
        static let nickname = "请输入昵称"
        static let searchRecipes = "搜索食谱..."
        static let searchIngredients = "搜索食材..."
        static let searchProducts = "搜索商品..."
        static let recipeName = "请输入食谱名称"
        static let recipeDescription = "请输入食谱描述"
        static let instruction = "请输入制作步骤"
        static let comment = "写下你的评价..."
    }
    
    // MARK: - 环境配置
    struct Environment {
        #if DEBUG
        static let isDebug = true
        #else
        static let isDebug = false
        #endif
        
        static let analyticsEnabled = !isDebug
        static let crashReportingEnabled = !isDebug
        static let performanceMonitoringEnabled = !isDebug
    }
}

// MARK: - 扩展常量

extension Constants {
    
    /// 格式化器
    struct Formatters {
        static let dateFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .none
            return formatter
        }()
        
        static let timeFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateStyle = .none
            formatter.timeStyle = .short
            return formatter
        }()
        
        static let shortDateFormatter: DateFormatter = {
            let formatter = DateFormatter()
            formatter.dateFormat = "MM/dd"
            return formatter
        }()
        
        static let numberFormatter: NumberFormatter = {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.maximumFractionDigits = 1
            return formatter
        }()
        
        static let percentFormatter: NumberFormatter = {
            let formatter = NumberFormatter()
            formatter.numberStyle = .percent
            formatter.maximumFractionDigits = 0
            return formatter
        }()
        
        static let currencyFormatter: NumberFormatter = {
            let formatter = NumberFormatter()
            formatter.numberStyle = .currency
            formatter.currencyCode = "CNY"
            return formatter
        }()
    }
    
    /// 动画配置
    struct Animations {
        static let spring = Animation.spring(response: 0.5, dampingFraction: 0.8)
        static let easeInOut = Animation.easeInOut(duration: 0.3)
        static let quick = Animation.easeInOut(duration: 0.2)
        static let slow = Animation.easeInOut(duration: 0.5)
    }
    
    /// 触觉反馈
    struct Haptics {
        static let light = UIImpactFeedbackGenerator(style: .light)
        static let medium = UIImpactFeedbackGenerator(style: .medium)
        static let heavy = UIImpactFeedbackGenerator(style: .heavy)
        static let success = UINotificationFeedbackGenerator()
        static let error = UINotificationFeedbackGenerator()
        static let warning = UINotificationFeedbackGenerator()
    }
}