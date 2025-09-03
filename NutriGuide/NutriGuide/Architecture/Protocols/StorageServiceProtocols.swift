//
//  StorageServiceProtocols.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

// MARK: - 存储服务协议

/// UserDefaults存储协议
protocol UserDefaultsStorageProtocol {
    func save<T: Codable>(_ object: T, for key: String)
    func load<T: Codable>(_ type: T.Type, for key: String) -> T?
    func remove(for key: String)
    func clear()
}

/// Keychain存储协议
protocol KeychainStorageProtocol {
    func save(_ data: Data, for key: String) -> Bool
    func load(for key: String) -> Data?
    func remove(for key: String) -> Bool
    func clear() -> Bool
}

/// NSCache存储协议
protocol CacheStorageProtocol {
    func save<T: Codable>(_ object: T, for key: String)
    func load<T: Codable>(_ type: T.Type, for key: String) -> T?
    func remove(for key: String)
    func clear()
}