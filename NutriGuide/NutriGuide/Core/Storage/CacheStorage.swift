//
//  CacheStorage.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

/// NSCache 缓存存储实现
final class CacheStorage: CacheStorageProtocol {
    private let cache = NSCache<NSString, NSData>()
    
    init() {
        // 设置缓存限制
        cache.countLimit = 100 // 最多缓存100个对象
        cache.totalCostLimit = 1024 * 1024 * 50 // 最多50MB
    }
    
    func save<T: Codable>(_ object: T, for key: String) {
        do {
            let data = try JSONEncoder().encode(object)
            cache.setObject(data as NSData, forKey: key as NSString)
        } catch {
            print("Failed to cache object: \(error)")
        }
    }
    
    func load<T: Codable>(_ type: T.Type, for key: String) -> T? {
        guard let data = cache.object(forKey: key as NSString) as Data? else { return nil }
        do {
            return try JSONDecoder().decode(type, from: data)
        } catch {
            print("Failed to load cached object: \(error)")
            return nil
        }
    }
    
    func remove(for key: String) {
        cache.removeObject(forKey: key as NSString)
    }
    
    func clear() {
        cache.removeAllObjects()
    }
}

// MARK: - Repository Implementations (基于 UserDefaults + Keychain + NSCache)

final class UserRepository: UserRepositoryProtocol {
    private let userDefaultsStorage: UserDefaultsStorageProtocol
    private let keychainStorage: KeychainStorageProtocol
    
    init(userDefaultsStorage: UserDefaultsStorageProtocol, keychainStorage: KeychainStorageProtocol) {
        self.userDefaultsStorage = userDefaultsStorage
        self.keychainStorage = keychainStorage
    }
    
    func saveUser(_ user: User) -> AnyPublisher<Bool, Error> {
        userDefaultsStorage.save(user, for: Constants.StorageKeys.userProfile)
        return Just(true)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func getUser() -> AnyPublisher<User?, Error> {
        let user = userDefaultsStorage.load(User.self, for: Constants.StorageKeys.userProfile)
        return Just(user)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func deleteUser() -> AnyPublisher<Bool, Error> {
        userDefaultsStorage.remove(for: Constants.StorageKeys.userProfile)
        return Just(true)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}

final class NutritionRepository: NutritionRepositoryProtocol {
    private let userDefaultsStorage: UserDefaultsStorageProtocol
    private let cacheStorage: CacheStorageProtocol
    
    init(userDefaultsStorage: UserDefaultsStorageProtocol, cacheStorage: CacheStorageProtocol) {
        self.userDefaultsStorage = userDefaultsStorage
        self.cacheStorage = cacheStorage
    }
    
    func saveFoodIntake(_ intake: FoodIntake) -> AnyPublisher<Bool, Error> {
        let key = "food_intakes_\(intake.timestamp.formatted("yyyy-MM-dd"))"
        var intakes = userDefaultsStorage.load([FoodIntake].self, for: key) ?? []
        intakes.append(intake)
        userDefaultsStorage.save(intakes, for: key)
        return Just(true)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func getFoodIntakes(for date: Date) -> AnyPublisher<[FoodIntake], Error> {
        let key = "food_intakes_\(date.formatted("yyyy-MM-dd"))"
        let intakes = userDefaultsStorage.load([FoodIntake].self, for: key) ?? []
        return Just(intakes)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func saveNutritionTarget(_ target: NutritionTarget) -> AnyPublisher<Bool, Error> {
        userDefaultsStorage.save(target, for: "nutrition_target")
        return Just(true)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func getNutritionTarget() -> AnyPublisher<NutritionTarget?, Error> {
        let target = userDefaultsStorage.load(NutritionTarget.self, for: "nutrition_target")
        return Just(target)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}

final class RecipeRepository: RecipeRepositoryProtocol {
    private let userDefaultsStorage: UserDefaultsStorageProtocol
    private let cacheStorage: CacheStorageProtocol
    
    init(userDefaultsStorage: UserDefaultsStorageProtocol, cacheStorage: CacheStorageProtocol) {
        self.userDefaultsStorage = userDefaultsStorage
        self.cacheStorage = cacheStorage
    }
    
    func saveFavoriteRecipe(_ recipe: Recipe) -> AnyPublisher<Bool, Error> {
        var favorites = userDefaultsStorage.load([Recipe].self, for: "favorite_recipes") ?? []
        favorites.append(recipe)
        userDefaultsStorage.save(favorites, for: "favorite_recipes")
        return Just(true)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func getFavoriteRecipes() -> AnyPublisher<[Recipe], Error> {
        let favorites = userDefaultsStorage.load([Recipe].self, for: "favorite_recipes") ?? []
        return Just(favorites)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func removeFavoriteRecipe(_ recipeId: String) -> AnyPublisher<Bool, Error> {
        var favorites = userDefaultsStorage.load([Recipe].self, for: "favorite_recipes") ?? []
        favorites.removeAll { $0.id == recipeId }
        userDefaultsStorage.save(favorites, for: "favorite_recipes")
        return Just(true)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func saveRecipeHistory(_ recipe: Recipe) -> AnyPublisher<Bool, Error> {
        var history = userDefaultsStorage.load([Recipe].self, for: "recipe_history") ?? []
        // 保持历史记录不超过50条
        if history.count >= 50 {
            history.removeFirst()
        }
        history.append(recipe)
        userDefaultsStorage.save(history, for: "recipe_history")
        return Just(true)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
    
    func getRecipeHistory() -> AnyPublisher<[Recipe], Error> {
        let history = userDefaultsStorage.load([Recipe].self, for: "recipe_history") ?? []
        return Just(history)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}