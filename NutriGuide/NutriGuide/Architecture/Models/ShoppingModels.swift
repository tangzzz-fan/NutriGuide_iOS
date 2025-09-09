//
//  ShoppingModels.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import SwiftUI

// MARK: - 购物相关模型

/// 购物分类枚举
enum ShoppingCategory: String, CaseIterable, Codable {
    case vegetables = "vegetables"
    case fruits = "fruits"
    case meat = "meat"
    case dairy = "dairy"
    case grains = "grains"
    case spices = "spices"
    case beverages = "beverages"
    case snacks = "snacks"
    case other = "other"
    
    var displayName: String {
        switch self {
        case .vegetables: return "蔬菜"
        case .fruits: return "水果"
        case .meat: return "肉类"
        case .dairy: return "乳制品"
        case .grains: return "谷物"
        case .spices: return "调料"
        case .beverages: return "饮品"
        case .snacks: return "零食"
        case .other: return "其他"
        }
    }
    
    var icon: String {
        switch self {
        case .vegetables: return "leaf.fill"
        case .fruits: return "apple.logo"
        case .meat: return "fish.fill"
        case .dairy: return "drop.fill"
        case .grains: return "grain.fill"
        case .spices: return "sparkles"
        case .beverages: return "cup.and.saucer.fill"
        case .snacks: return "cookie.fill"
        case .other: return "bag.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .vegetables: return .green
        case .fruits: return .orange
        case .meat: return .red
        case .dairy: return .blue
        case .grains: return .brown
        case .spices: return .purple
        case .beverages: return .cyan
        case .snacks: return .yellow
        case .other: return .gray
        }
    }
}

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
    let name: String
    let category: ShoppingCategory
    let quantity: Int?
    let note: String?
    var isCompleted: Bool
    let createdAt: Date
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
    let id: String
    var items: [CartItem]
    var total: Double
    
    var totalItems: Int {
        items.reduce(0) { $0 + $1.quantity }
    }
    
    var totalPrice: Double {
        return total
    }
    
    let estimatedDeliveryTime: Date?
    
    init(id: String, items: [CartItem], total: Double, estimatedDeliveryTime: Date? = nil) {
        self.id = id
        self.items = items
        self.total = total
        self.estimatedDeliveryTime = estimatedDeliveryTime
    }
}

/// 购物车商品模型
struct CartItem: Codable, Identifiable {
    let id: String
    let product: Product
    let quantity: Int
    let subtotal: Double
    
    var price: Double {
        return product.price
    }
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