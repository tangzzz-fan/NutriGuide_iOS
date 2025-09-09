//
//  OnboardingFlowView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct OnboardingFlowView: View {
    @StateObject private var viewModel = OnboardingViewModel()
    @State private var showingExitConfirmation = false
    
    var body: some View {
        NavigationView {
            ZStack {
                // 背景渐变
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(.systemBackground),
                        Color(.secondarySystemBackground)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // 进度条
                    if viewModel.currentStep != .welcome && viewModel.currentStep != .completed {
                        OnboardingProgressBar(progress: viewModel.progressPercentage)
                            .padding(.horizontal, 20)
                            .padding(.top, 10)
                    }
                    
                    // 主要内容区域
                    TabView(selection: $viewModel.currentStep) {
                        WelcomeStepView()
                            .tag(OnboardingStep.welcome)
                        
                        BasicInfoStepView(onboardingData: viewModel.onboardingData)
                            .tag(OnboardingStep.basicInfo)
                        
                        ActivityLevelStepView(onboardingData: viewModel.onboardingData)
                            .tag(OnboardingStep.activityLevel)
                        
                        HealthGoalsStepView(onboardingData: viewModel.onboardingData)
                            .tag(OnboardingStep.healthGoals)
                        
                        PreferencesStepView(onboardingData: viewModel.onboardingData)
                            .tag(OnboardingStep.preferences)
                        
                        CompletedStepView()
                            .tag(OnboardingStep.completed)
                    }
                    .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                    .animation(.easeInOut(duration: 0.3), value: viewModel.currentStep)
                    
                    // 底部导航按钮
                    if viewModel.currentStep != .completed {
                        OnboardingNavigationButtons(viewModel: viewModel)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 30)
                    }
                }
            }
            .navigationBarHidden(true)
            .overlay(
                // 关闭按钮
                Button(action: {
                    showingExitConfirmation = true
                }) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.secondary)
                        .frame(width: 32, height: 32)
                        .background(Color(.tertiarySystemBackground))
                        .clipShape(Circle())
                }
                .padding(.top, 10)
                .padding(.trailing, 20),
                alignment: .topTrailing
            )
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onAppear {
            viewModel.checkProfileStatus()
        }
        .overlay {
            // 加载状态覆盖层
            if viewModel.isLoading {
                LoadingOverlay()
            }
        }
        .alert("确认退出", isPresented: $showingExitConfirmation) {
            Button("继续设置", role: .cancel) { }
            Button("稍后设置", role: .destructive) {
                // 处理跳过逻辑 - 标记为已完成本地onboarding但不提交到服务器
                UserDefaults.standard.hasCompletedOnboarding = true
                NotificationCenter.default.post(name: .onboardingCompleted, object: nil)
            }
        } message: {
            Text("你可以稍后在个人中心完成详细设置")
        }
        .alert("错误", isPresented: $viewModel.showError) {
            Button("确定") {
                viewModel.dismissError()
            }
        } message: {
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
            }
        }
        .fullScreenCover(isPresented: $viewModel.isCompleted) {
            // 跳转到主应用 - 通过发送通知触发状态变化
            EmptyView()
                .onAppear {
                    NotificationCenter.default.post(name: .onboardingCompleted, object: nil)
                }
        }
    }
}

// MARK: - Progress Bar

struct OnboardingProgressBar: View {
    let progress: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("设置进度")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("\(Int(progress * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.systemGray5))
                        .frame(height: 4)
                        .cornerRadius(2)
                    
                    Rectangle()
                        .fill(LinearGradient(
                            gradient: Gradient(colors: [.blue, .purple]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ))
                        .frame(width: geometry.size.width * progress, height: 4)
                        .cornerRadius(2)
                        .animation(.easeInOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: 4)
        }
    }
}

// MARK: - Navigation Buttons

struct OnboardingNavigationButtons: View {
    @ObservedObject var viewModel: OnboardingViewModel
    
    var body: some View {
        HStack {
            // 上一步按钮
            if !viewModel.isFirstStep {
                Button(action: {
                    viewModel.previousStep()
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 14, weight: .medium))
                        Text("上一步")
                            .font(.system(size: 16, weight: .medium))
                    }
                    .foregroundColor(.primary)
                    .frame(height: 50)
                    .padding(.horizontal, 20)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(12)
                }
            }
            
            Spacer()
            
            // 下一步/完成按钮
            Button(action: {
                if viewModel.validateCurrentStep() {
                    viewModel.nextStep()
                } else {
                    // 显示验证错误
                    let errors = viewModel.getValidationErrors()
                    if !errors.isEmpty {
                        viewModel.errorMessage = errors.first
                        viewModel.showError = true
                    }
                }
            }) {
                HStack(spacing: 8) {
                    Text(viewModel.isLastStep ? "完成设置" : "下一步")
                        .font(.system(size: 16, weight: .medium))
                    
                    if !viewModel.isLastStep {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .medium))
                    }
                }
                .foregroundColor(.white)
                .frame(height: 50)
                .padding(.horizontal, 30)
                .background(
                    LinearGradient(
                        gradient: Gradient(colors: viewModel.canProceedToNext ? [.blue, .purple] : [.gray, .gray]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(12)
                .disabled(!viewModel.canProceedToNext)
            }
        }
    }
}

// MARK: - Loading Overlay

struct LoadingOverlay: View {
    var body: some View {
        ZStack {
            Color.black.opacity(0.3)
                .ignoresSafeArea()
            
            VStack(spacing: 20) {
                ProgressView()
                    .scaleEffect(1.5)
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                
                Text("正在保存设置...")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
            }
            .padding(30)
            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        }
    }
}

#Preview {
    OnboardingFlowView()
}
