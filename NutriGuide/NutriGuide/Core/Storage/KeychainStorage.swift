//
//  KeychainStorage.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Security

/// Keychain安全存储实现
final class KeychainStorage: KeychainStorageProtocol {
    private let service: String
    
    init(service: String = Constants.App.bundleId) {
        self.service = service
    }
    
    @discardableResult
    func save(_ data: Data, for key: String) -> Bool {
        // 删除现有的项目
        delete(key: key)
        
        // 创建查询字典
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecValueData as String: data
        ]
        
        // 添加项目到Keychain
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    func load(for key: String) -> Data? {
        // 创建查询字典
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess else {
            return nil
        }
        
        return result as? Data
    }
    
    @discardableResult
    func remove(for key: String) -> Bool {
        return delete(key: key)
    }
    
    @discardableResult
    func clear() -> Bool {
        // 删除所有与此服务相关的项目
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
    
    // MARK: - Private Methods
    
    @discardableResult
    private func delete(key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}

// MARK: - Convenience Methods

extension KeychainStorage {
    
    /// 保存字符串到Keychain
    @discardableResult
    func save(_ string: String, for key: String) -> Bool {
        guard let data = string.data(using: .utf8) else { return false }
        return save(data, for: key)
    }
    
    /// 从Keychain加载字符串
    func loadString(for key: String) -> String? {
        guard let data = load(for: key) else { return nil }
        return String(data: data, encoding: .utf8)
    }
    
    /// 保存Codable对象到Keychain
    @discardableResult
    func save<T: Codable>(_ object: T, for key: String) -> Bool {
        do {
            let data = try JSONEncoder().encode(object)
            return save(data, for: key)
        } catch {
            print("Failed to encode object for Keychain: \(error)")
            return false
        }
    }
    
    /// 从Keychain加载Codable对象
    func load<T: Codable>(_ type: T.Type, for key: String) -> T? {
        guard let data = load(for: key) else { return nil }
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            print("Failed to decode object from Keychain: \(error)")
            return nil
        }
    }
}

// MARK: - Keychain Error Handling

extension KeychainStorage {
    
    /// 检查Keychain错误状态
    private func handleKeychainError(_ status: OSStatus) -> String? {
        switch status {
        case errSecSuccess:
            return nil
        case errSecItemNotFound:
            return "Item not found in Keychain"
        case errSecDuplicateItem:
            return "Duplicate item in Keychain"
        case errSecAuthFailed:
            return "Authentication failed"
        case errSecUserCanceled:
            return "User canceled"
        case errSecNotAvailable:
            return "Keychain not available"
        default:
            return "Unknown Keychain error: \(status)"
        }
    }
    
    /// 是否有可用的Keychain访问权限
    var isKeychainAvailable: Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: "availability_test",
            kSecReturnData as String: false
        ]
        
        let status = SecItemCopyMatching(query as CFDictionary, nil)
        return status != errSecNotAvailable
    }
}
