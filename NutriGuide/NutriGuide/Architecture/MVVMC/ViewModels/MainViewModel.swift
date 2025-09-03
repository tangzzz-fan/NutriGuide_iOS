//
//  MainViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import Foundation
import Combine

final class MainViewModel: ObservableObject, StandardViewModel, MainViewModelProtocol {
    typealias Input = Void
    typealias Output = Void
    
    @Published var todayRecommendations: [Recipe] = []
    @Published var nutritionProgress = NutritionProgress(
        target: NutritionTarget(
            dailyCalories: 2000,
            protein: 100,
            carbohydrates: 250,
            fat: 67,
            fiber: 25,
            sodium: 2300,
            water: 2000
        ),
        consumed: NutritionInfo(
            calories: 1200,
            protein: 60,
            carbohydrates: 150,
            fat: 40,
            fiber: 15,
            sugar: 30,
            sodium: 1200,
            vitamins: [:],
            minerals: [:]
        ),
        date: Date()
    )
    
    // StandardViewModel required properties
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    var cancellables = Set<AnyCancellable>()
    
    private let nutritionService: NutritionServiceProtocol
    private let recommendationService: RecommendationServiceProtocol
    
    init(nutritionService: NutritionServiceProtocol, recommendationService: RecommendationServiceProtocol) {
        self.nutritionService = nutritionService
        self.recommendationService = recommendationService
    }
    
    func transform(input: Input) -> Output {
        // 这个方法在当前上下文中不需要具体实现
        return ()
    }
    
    func showErrorMessage(_ message: String) {
        DispatchQueue.main.async {
            self.errorMessage = message
        }
    }
    
    // MARK: - Protocol Methods
    
    func onDestroy() {
        cancellables.removeAll()
    }
    
    func startLoading() {
        isLoading = true
    }
    
    func stopLoading() {
        isLoading = false
    }
    
    var hasError: Bool {
        return errorMessage != nil
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    func handleError(_ error: Error) {
        stopLoading()
        if let networkError = error as? NetworkError {
            showErrorMessage(networkError.localizedDescription)
        } else {
            showErrorMessage(error.localizedDescription)
        }
    }
    
    func onDisappear() {
        // 页面消失时的逻辑
    }
    
    func onAppear() {
        loadTodayData()
    }
    
    func loadTodayData() {
        refreshRecommendations()
        // 加载营养进度等其他数据
    }
    
    func refreshRecommendations() {
        // 模拟加载推荐数据
        let mockRecipes = [
            Recipe(
                id: "1",
                name: "蒸蛋羹",
                description: "嫩滑香甜的蒸蛋羹",
                imageURL: nil,
                ingredients: [],
                instructions: ["将鸡蛋打散", "加入温水搅拌", "蒸制10分钟"],
                cookingTime: 15,
                difficulty: .easy,
                servings: 1,
                tags: ["高蛋白", "易消化"],
                nutrition: NutritionInfo(
                    calories: 150,
                    protein: 12,
                    carbohydrates: 2,
                    fat: 10,
                    fiber: 0,
                    sugar: 1,
                    sodium: 150,
                    vitamins: [:],
                    minerals: [:]
                ),
                rating: 4.5,
                reviewCount: 123
            )
        ]
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.todayRecommendations = mockRecipes
        }
    }
}