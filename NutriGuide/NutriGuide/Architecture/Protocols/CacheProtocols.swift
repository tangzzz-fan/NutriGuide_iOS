//
//  CacheProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 缓存协议

/// 缓存协议
protocol Cacheable {
    associatedtype CacheKey: Hashable
    associatedtype CacheValue
    
    func cache(_ value: CacheValue, for key: CacheKey)
    func getCachedValue(for key: CacheKey) -> CacheValue?
    func removeCachedValue(for key: CacheKey)
    func clearCache()
}