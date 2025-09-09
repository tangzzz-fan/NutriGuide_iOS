//
//  NetworkError.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

/// 网络错误枚举
enum NetworkError: Error {
    case invalidURL
    case noData
    case invalidResponse
    case decodingError(Error)
    case encodingError(Error)
    case networkError(Error)
    case serverError(Int, String?)
    case unauthorized
    case forbidden
    case notFound
    case timeout
    case connectionLost
    case networkUnavailable
    case unknown(Error)
    
    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "无效的URL地址"
        case .noData:
            return "未收到数据"
        case .invalidResponse:
            return "无效的响应数据"
        case .decodingError(let error):
            return "数据解析失败: \(error.localizedDescription)"
        case .encodingError(let error):
            return "数据编码失败: \(error.localizedDescription)"
        case .networkError(let error):
            return "网络错误: \(error.localizedDescription)"
        case .serverError(let code, let message):
            return "服务器错误 (\(code)): \(message ?? "未知错误")"
        case .unauthorized:
            return "未授权访问，请重新登录"
        case .forbidden:
            return "访问被禁止"
        case .notFound:
            return "请求的资源不存在"
        case .timeout:
            return "请求超时，请检查网络连接"
        case .connectionLost:
            return "网络连接已断开"
        case .unknown(let error):
            return "未知错误: \(error.localizedDescription)"
        case .networkUnavailable:
            return "未知错误"
        }
    }
    
    var errorCode: Int {
        switch self {
        case .invalidURL: return -1001
        case .noData: return -1002
        case .invalidResponse: return -1003
        case .decodingError: return -1004
        case .encodingError: return -1005
        case .networkError: return -1006
        case .serverError(let code, _): return code
        case .unauthorized: return 401
        case .forbidden: return 403
        case .notFound: return 404
        case .timeout: return -1001
        case .connectionLost: return -1009
        case .unknown: return -1
        case .networkUnavailable: return -1001
        }
    }
    
    var isRetryable: Bool {
        switch self {
        case .networkError, .timeout, .connectionLost:
            return true
        case .serverError(let code, _):
            return code >= 500
        default:
            return false
        }
    }
}
