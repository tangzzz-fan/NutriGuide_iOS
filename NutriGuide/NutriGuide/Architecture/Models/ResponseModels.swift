//
//  ResponseModels.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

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