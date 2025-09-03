//
//  ShoppingModels.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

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