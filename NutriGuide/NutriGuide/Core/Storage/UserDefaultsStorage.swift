//
//  UserDefaultsStorage.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation

final class UserDefaultsStorage: UserDefaultsStorageProtocol {
    private let userDefaults: UserDefaults
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    func save<T: Codable>(_ object: T, for key: String) {
        do {
            let data = try JSONEncoder().encode(object)
            userDefaults.set(data, forKey: key)
        } catch {
            print("Failed to save to UserDefaults: \(error)")
        }
    }
    
    func load<T: Codable>(_ type: T.Type, for key: String) -> T? {
        guard let data = userDefaults.data(forKey: key) else { return nil }
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            print("Failed to load from UserDefaults: \(error)")
            return nil
        }
    }
    
    func remove(for key: String) {
        userDefaults.removeObject(forKey: key)
    }
    
    func clear() {
        let domain = Bundle.main.bundleIdentifier!
        userDefaults.removePersistentDomain(forName: domain)
    }
}

