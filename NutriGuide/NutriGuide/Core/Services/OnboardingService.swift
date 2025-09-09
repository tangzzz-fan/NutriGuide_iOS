//
//  OnboardingService.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import Foundation
import Combine
import Moya

// MARK: - Onboarding API Endpoints
// Note: Onboarding API endpoints are already defined in APIEndpoint.swift

// MARK: - Onboarding Service Protocol

protocol OnboardingServiceProtocol {
    func getProfileStatus() -> AnyPublisher<ProfileStatusResponse, Error>
    func createProfile(_ request: CreateUserProfileRequest) -> AnyPublisher<UserProfileResponse, Error>
    func setPreferences(_ request: CreateUserPreferencesRequest) -> AnyPublisher<UserPreferencesResponse, Error>
    func getPreferences() -> AnyPublisher<UserPreferencesResponse, Error>
}

// MARK: - Onboarding Service Implementation

final class OnboardingService: OnboardingServiceProtocol {
    private let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol) {
        self.networkService = networkService
    }
    
    func getProfileStatus() -> AnyPublisher<ProfileStatusResponse, Error> {
        return networkService.request(.getProfileStatus)
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func createProfile(_ request: CreateUserProfileRequest) -> AnyPublisher<UserProfileResponse, Error> {
        return networkService.request(.createOnboardingProfile(request))
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func setPreferences(_ request: CreateUserPreferencesRequest) -> AnyPublisher<UserPreferencesResponse, Error> {
        return networkService.request(.setUserPreferences(request))
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
    
    func getPreferences() -> AnyPublisher<UserPreferencesResponse, Error> {
        return networkService.request(.getUserPreferences)
            .mapError { $0 as Error }
            .eraseToAnyPublisher()
    }
}

// MARK: - Mock Onboarding Service (for testing)

final class MockOnboardingService: OnboardingServiceProtocol {
    private var hasProfile: Bool = false
    private var userProfile: UserProfileResponse?
    private var userPreferences: UserPreferencesResponse?
    
    func getProfileStatus() -> AnyPublisher<ProfileStatusResponse, Error> {
        return Just(ProfileStatusResponse(hasProfile: hasProfile))
            .setFailureType(to: Error.self)
            .delay(for: .seconds(0.5), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func createProfile(_ request: CreateUserProfileRequest) -> AnyPublisher<UserProfileResponse, Error> {
        // Simulate profile creation
        let profile = UserProfileResponse(
            id: UUID().uuidString,
            userId: UUID().uuidString,
            gender: request.gender,
            age: request.age,
            height: request.height,
            weight: request.weight,
            activityLevel: request.activityLevel.rawValue,
            mainGoal: request.mainGoal.rawValue,
            targetWeight: request.targetWeight,
            goalTimeline: request.goalTimeline,
            healthConditions: request.healthConditions?.map { $0.rawValue },
            allergies: request.allergies,
            sleepSchedule: request.sleepSchedule,
            bmi: calculateBMI(height: request.height, weight: request.weight),
            bmiCategory: getBMICategory(bmi: calculateBMI(height: request.height, weight: request.weight)),
            bmr: calculateBMR(gender: request.gender, age: request.age, height: request.height, weight: request.weight),
            tdee: calculateTDEE(bmr: calculateBMR(gender: request.gender, age: request.age, height: request.height, weight: request.weight), activityLevel: request.activityLevel),
            dailyCalories: calculateDailyCalories(tdee: calculateTDEE(bmr: calculateBMR(gender: request.gender, age: request.age, height: request.height, weight: request.weight), activityLevel: request.activityLevel), goal: request.mainGoal),
            macros: calculateMacros(calories: calculateDailyCalories(tdee: calculateTDEE(bmr: calculateBMR(gender: request.gender, age: request.age, height: request.height, weight: request.weight), activityLevel: request.activityLevel), goal: request.mainGoal)),
            createdAt: ISO8601DateFormatter().string(from: Date()),
            updatedAt: ISO8601DateFormatter().string(from: Date())
        )
        
        self.userProfile = profile
        self.hasProfile = true
        
        return Just(profile)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(1), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func setPreferences(_ request: CreateUserPreferencesRequest) -> AnyPublisher<UserPreferencesResponse, Error> {
        // Simulate preferences creation
        let preferences = UserPreferencesResponse(
            id: UUID().uuidString,
            userId: userProfile?.userId ?? UUID().uuidString,
            selectedDietaryGuidelineId: request.selectedDietaryGuidelineId,
            tastePreferences: request.tastePreferences?.map { $0.rawValue },
            regionalHabits: request.regionalHabits?.map { $0.rawValue },
            dietaryRestrictions: request.dietaryRestrictions?.map { $0.rawValue },
            cookingTimePreference: request.cookingTimePreference,
            cookingSkill: request.cookingSkill?.rawValue,
            budgetPerMeal: request.budgetPerMeal?.rawValue,
            dislikedIngredients: request.dislikedIngredients,
            favoriteIngredients: request.favoriteIngredients,
            mealTiming: request.mealTiming,
            nutritionFocus: request.nutritionFocus,
            createdAt: ISO8601DateFormatter().string(from: Date()),
            updatedAt: ISO8601DateFormatter().string(from: Date())
        )
        
        self.userPreferences = preferences
        
        return Just(preferences)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(0.8), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    func getPreferences() -> AnyPublisher<UserPreferencesResponse, Error> {
        guard let preferences = userPreferences else {
            return Fail(error: NetworkError.notFound)
                .delay(for: .seconds(0.5), scheduler: DispatchQueue.main)
                .eraseToAnyPublisher()
        }
        
        return Just(preferences)
            .setFailureType(to: Error.self)
            .delay(for: .seconds(0.5), scheduler: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
    
    // MARK: - Helper Calculation Methods
    
    private func calculateBMI(height: Double, weight: Double) -> Double {
        let heightInMeters = height / 100
        return weight / (heightInMeters * heightInMeters)
    }
    
    private func getBMICategory(bmi: Double) -> String {
        switch bmi {
        case ..<18.5: return "underweight"
        case 18.5..<25: return "normal"
        case 25..<30: return "overweight"
        default: return "obese"
        }
    }
    
    private func calculateBMR(gender: String, age: Int, height: Double, weight: Double) -> Int {
        // Harris-Benedict Equation
        let bmr: Double
        if gender == "male" {
            bmr = 88.362 + (13.397 * weight) + (4.799 * height) - (5.677 * Double(age))
        } else {
            bmr = 447.593 + (9.247 * weight) + (3.098 * height) - (4.330 * Double(age))
        }
        return Int(bmr.rounded())
    }
    
    private func calculateTDEE(bmr: Int, activityLevel: ActivityLevel) -> Int {
        return Int(Double(bmr) * activityLevel.multiplier)
    }
    
    private func calculateDailyCalories(tdee: Int, goal: HealthGoal) -> Int {
        switch goal {
        case .weightLoss:
            return tdee - 500 // 减重每周1磅
        case .weightGain:
            return tdee + 300 // 增重
        case .muscleGain:
            return tdee + 200 // 增肌
        default:
            return tdee // 维持体重
        }
    }
    
    private func calculateMacros(calories: Int) -> MacronutrientRecommendations {
        // 标准宏量营养素分配：蛋白质30%，碳水化合物45%，脂肪25%
        let proteinCalories = Double(calories) * 0.30
        let carbCalories = Double(calories) * 0.45
        let fatCalories = Double(calories) * 0.25
        
        return MacronutrientRecommendations(
            protein: Int(proteinCalories / 4), // 1g蛋白质 = 4卡路里
            carbohydrates: Int(carbCalories / 4), // 1g碳水化合物 = 4卡路里
            fat: Int(fatCalories / 9) // 1g脂肪 = 9卡路里
        )
    }
}

// MARK: - Dependency Injection Extension

extension DIContainer {
    func registerOnboardingService() {
        // Register real service
        register(OnboardingServiceProtocol.self) { resolver in
            guard let networkService = resolver.resolve(NetworkServiceProtocol.self) else {
                fatalError("NetworkService not registered")
            }
            return OnboardingService(networkService: networkService)
        }
        
        // For testing/development, you can switch to mock service
        #if DEBUG
        // Uncomment to use mock service in debug builds
        // register(OnboardingServiceProtocol.self) { _ in
        //     MockOnboardingService()
        // }
        #endif
    }
}
