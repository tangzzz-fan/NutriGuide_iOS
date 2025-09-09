//
//  OnboardingViewModel.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import Foundation
import Combine
import SwiftUI

@MainActor
final class OnboardingViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var currentStep: OnboardingStep = .welcome
    @Published var onboardingData = OnboardingData()
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var showError = false
    @Published var isCompleted = false
    
    // MARK: - Private Properties
    
    private let onboardingService: OnboardingServiceProtocol
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Computed Properties
    
    var canProceedToNext: Bool {
        switch currentStep {
        case .welcome:
            return true
        case .basicInfo:
            return onboardingData.validateBasicInfo()
        case .activityLevel:
            return true // 活动水平有默认值
        case .healthGoals:
            return true // 健康目标有默认值
        case .preferences:
            return true // 偏好设置可以为空
        case .completed:
            return false
        }
    }
    
    var progressPercentage: Double {
        return currentStep.progress
    }
    
    var stepTitle: String {
        return currentStep.title
    }
    
    var stepSubtitle: String {
        return currentStep.subtitle
    }
    
    var isFirstStep: Bool {
        return currentStep == .welcome
    }
    
    var isLastStep: Bool {
        return currentStep == .preferences
    }
    
    // MARK: - Initialization
    
    init(onboardingService: OnboardingServiceProtocol? = nil) {
        if let service = onboardingService {
            self.onboardingService = service
        } else if let resolvedService = DIContainer.shared.resolve(OnboardingServiceProtocol.self) {
            self.onboardingService = resolvedService
        } else {
            // Fallback to mock service for development
            self.onboardingService = MockOnboardingService()
        }
        setupBindings()
    }
    
    // MARK: - Setup
    
    private func setupBindings() {
        // 监听数据变化，自动保存到本地
        onboardingData.objectWillChange
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .sink { [weak self] _ in
                self?.saveDataLocally()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Navigation Methods
    
    func nextStep() {
        guard canProceedToNext, let next = currentStep.next else { return }
        
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep = next
        }
        
        // 如果到了最后一步，开始提交数据
        if currentStep == .completed {
            submitOnboardingData()
        }
    }
    
    func previousStep() {
        guard let previous = currentStep.previous else { return }
        
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep = previous
        }
    }
    
    func goToStep(_ step: OnboardingStep) {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep = step
        }
    }
    
    func skipOnboarding() {
        withAnimation(.easeInOut(duration: 0.3)) {
            currentStep = .completed
            isCompleted = true
            
            // 标记本地已完成，但不提交到服务器
            // 这样用户稍后还可以在个人中心完成设置
            UserDefaults.standard.hasCompletedOnboarding = true
            
            // 发送通知，触发应用状态变化
            NotificationCenter.default.post(name: .onboardingCompleted, object: nil)
        }
    }
    
    // MARK: - Data Management
    
    private func saveDataLocally() {
        // 将Onboarding数据保存到UserDefaults作为草稿
        let encoder = JSONEncoder()
        
        do {
            // 保存基本信息
            let basicInfoData = try encoder.encode([
                "gender": onboardingData.gender,
                "age": String(onboardingData.age),
                "height": String(onboardingData.height),
                "weight": String(onboardingData.weight),
                "activityLevel": onboardingData.activityLevel.rawValue,
                "mainGoal": onboardingData.mainGoal.rawValue
            ])
            UserDefaults.standard.set(basicInfoData, forKey: "onboarding_draft_basic")
            
            // 保存偏好设置
            let preferencesData = try encoder.encode([
                "tastePreferences": onboardingData.tastePreferences.map { $0.rawValue },
                "regionalHabits": onboardingData.regionalHabits.map { $0.rawValue },
                "dietaryRestrictions": onboardingData.dietaryRestrictions.map { $0.rawValue },
                "cookingSkill": [onboardingData.cookingSkill.rawValue],
                "budgetPerMeal": [onboardingData.budgetPerMeal.rawValue]
            ])
            UserDefaults.standard.set(preferencesData, forKey: "onboarding_draft_preferences")
            
            UserDefaults.standard.set(currentStep.rawValue, forKey: "onboarding_current_step")
            
        } catch {
            print("保存Onboarding草稿失败: \(error)")
        }
    }
    
    func loadSavedData() {
        // 从UserDefaults恢复保存的数据
        if let stepRawValue = UserDefaults.standard.object(forKey: "onboarding_current_step") as? Int,
           let savedStep = OnboardingStep(rawValue: stepRawValue),
           savedStep != .completed {
            currentStep = savedStep
        }
        
        // 加载基本信息草稿
        if let basicInfoData = UserDefaults.standard.data(forKey: "onboarding_draft_basic") {
            do {
                let decoder = JSONDecoder()
                let basicInfo = try decoder.decode([String: String].self, from: basicInfoData)
                
                onboardingData.gender = basicInfo["gender"] ?? ""
                onboardingData.age = Int(basicInfo["age"] ?? "25") ?? 25
                onboardingData.height = Int(basicInfo["height"] ?? "170") ?? 170
                onboardingData.weight = Int(basicInfo["weight"] ?? "65") ?? 65
                
                if let activityLevel = basicInfo["activityLevel"],
                   let level = ActivityLevel(rawValue: activityLevel) {
                    onboardingData.activityLevel = level
                }
                
                if let mainGoal = basicInfo["mainGoal"],
                   let goal = HealthGoal(rawValue: mainGoal) {
                    onboardingData.mainGoal = goal
                }
            } catch {
                print("加载基本信息草稿失败: \(error)")
            }
        }
        
        // 加载偏好设置草稿
        if let preferencesData = UserDefaults.standard.data(forKey: "onboarding_draft_preferences") {
            do {
                let decoder = JSONDecoder()
                let preferences = try decoder.decode([String: [String]].self, from: preferencesData)
                
                if let tastePrefs = preferences["tastePreferences"] {
                    onboardingData.tastePreferences = tastePrefs.compactMap { TastePreference(rawValue: $0) }
                }
                
                if let regionalHabits = preferences["regionalHabits"] {
                    onboardingData.regionalHabits = regionalHabits.compactMap { RegionalCuisine(rawValue: $0) }
                }
                
                if let dietaryRestrictions = preferences["dietaryRestrictions"] {
                    onboardingData.dietaryRestrictions = dietaryRestrictions.compactMap { DietaryRestriction(rawValue: $0) }
                }
            } catch {
                print("加载偏好设置草稿失败: \(error)")
            }
        }
    }
    
    private func clearSavedData() {
        UserDefaults.standard.removeObject(forKey: "onboarding_draft_basic")
        UserDefaults.standard.removeObject(forKey: "onboarding_draft_preferences")
        UserDefaults.standard.removeObject(forKey: "onboarding_current_step")
    }
    
    // MARK: - API Methods
    
    func checkProfileStatus() {
        isLoading = true
        errorMessage = nil
        
        onboardingService.getProfileStatus()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        // 网络错误时，允许用户继续使用onboarding
                        self?.loadSavedData()
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] response in
                    if response.hasProfile {
                        // 用户已经有profile，可能是来编辑的，加载现有数据
                        self?.loadExistingProfileData()
                    } else {
                        // 用户还没有完成Onboarding，加载草稿数据
                        self?.loadSavedData()
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    private func loadExistingProfileData() {
        // 从服务器加载现有的profile数据
        onboardingService.getPreferences()
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(_) = completion {
                        // 如果无法加载现有数据，允许用户重新填写
                        self?.loadSavedData()
                    }
                },
                receiveValue: { [weak self] preferences in
                    // TODO: 将服务器数据映射到 onboardingData
                    // 这里需要根据实际的API响应结构来实现
                    self?.loadSavedData() // 暂时回退到加载本地数据
                }
            )
            .store(in: &cancellables)
    }
    
    private func submitOnboardingData() {
        isLoading = true
        errorMessage = nil
        
        let profileRequest = onboardingData.createProfileRequest()
        
        print("[OnboardingViewModel] 开始提交 onboarding 数据")
        print("[OnboardingViewModel] Profile 请求: \(profileRequest)")
        
        // 第一步：创建用户资料
        onboardingService.createProfile(profileRequest)
            .handleEvents(
                receiveSubscription: { _ in
                    print("[OnboardingViewModel] 开始创建用户 Profile")
                },
                receiveOutput: { profileResponse in
                    print("[OnboardingViewModel] Profile 创建成功: \(profileResponse.id)")
                },
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        print("[OnboardingViewModel] Profile 创建失败: \(error)")
                    }
                }
            )
            .flatMap { [weak self] profileResponse -> AnyPublisher<UserPreferencesResponse, Error> in
                guard let self = self else {
                    return Fail(error: NetworkError.noData).eraseToAnyPublisher()
                }
                
                print("[OnboardingViewModel] Profile 创建完成，开始设置用户偏好")
                
                // 第二步：设置用户偏好
                let preferencesRequest = self.onboardingData.createPreferencesRequest()
                print("[OnboardingViewModel] Preferences 请求: \(preferencesRequest)")
                
                return self.onboardingService.setPreferences(preferencesRequest)
                    .handleEvents(
                        receiveSubscription: { _ in
                            print("[OnboardingViewModel] 开始设置用户偏好")
                        },
                        receiveOutput: { preferencesResponse in
                            print("[OnboardingViewModel] 用户偏好设置成功: \(preferencesResponse.id)")
                        },
                        receiveCompletion: { completion in
                            if case .failure(let error) = completion {
                                print("[OnboardingViewModel] 用户偏好设置失败: \(error)")
                            }
                        }
                    )
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    
                    switch completion {
                    case .finished:
                        print("[OnboardingViewModel] 整个 onboarding 流程完成成功")
                        // 提交成功
                        self?.isCompleted = true
                        self?.clearSavedData()
                        
                        // 保存完成状态
                        UserDefaults.standard.hasCompletedOnboarding = true
                        
                        // 发送通知，告知其他模块Onboarding已完成
                        NotificationCenter.default.post(name: .onboardingCompleted, object: nil)
                        
                    case .failure(let error):
                        print("[OnboardingViewModel] Onboarding 流程失败: \(error)")
                        self?.handleError(error)
                    }
                },
                receiveValue: { [weak self] preferencesResponse in
                    print("[OnboardingViewModel] Onboarding数据提交成功，用户偏好ID: \(preferencesResponse.id)")
                }
            )
            .store(in: &cancellables)
    }
    
    // MARK: - Error Handling
    
    private func handleError(_ error: Error) {
        if let networkError = error as? NetworkError {
            switch networkError {
            case .unauthorized:
                errorMessage = "登录已过期，请重新登录"
            case .notFound:
                errorMessage = "请求的资源不存在"
            case .serverError:
                errorMessage = "服务器错误，请稍后重试"
            case .networkUnavailable:
                errorMessage = "网络连接不可用，请检查网络设置"
            case .invalidResponse:
                errorMessage = "服务器返回的数据格式错误"
            case .timeout:
                errorMessage = "请求超时，请稍后重试"
            default:
                errorMessage = "发生未知错误，请稍后重试"
            }
        } else {
            errorMessage = error.localizedDescription
        }
        
        showError = true
    }
    
    func dismissError() {
        errorMessage = nil
        showError = false
    }
    
    // MARK: - Validation Methods
    
    func validateCurrentStep() -> Bool {
        return canProceedToNext
    }
    
    func getValidationErrors() -> [String] {
        switch currentStep {
        case .basicInfo:
            var errors: [String] = []
            
            if onboardingData.gender.isEmpty {
                errors.append("请选择性别")
            }
            
            if onboardingData.age < 10 || onboardingData.age > 120 {
                errors.append("年龄必须在10-120岁之间")
            }
            
            if onboardingData.height < 100 || onboardingData.height > 250 {
                errors.append("身高必须在100-250cm之间")
            }
            
            if onboardingData.weight < 30 || onboardingData.weight > 300 {
                errors.append("体重必须在30-300kg之间")
            }
            
            return errors
            
        default:
            return []
        }
    }
    
    // MARK: - Utility Methods
    
    func resetOnboarding() {
        onboardingData.reset()
        currentStep = .welcome
        isCompleted = false
        clearSavedData()
    }
}
