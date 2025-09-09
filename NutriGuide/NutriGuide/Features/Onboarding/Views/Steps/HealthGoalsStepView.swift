//
//  HealthGoalsStepView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct HealthGoalsStepView: View {
    @ObservedObject var onboardingData: OnboardingData
    @State private var showTargetWeightInput = false
    @State private var showGoalTimelineInput = false
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // 标题区域
                VStack(spacing: 16) {
                    Text("健康目标")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("选择你的主要健康目标，我们将据此制定合适的营养计划")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .padding(.horizontal, 20)
                }
                .padding(.top, 20)
                
                // 主要目标选择
                VStack(alignment: .leading, spacing: 16) {
                    Text("主要目标")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                    
                    LazyVStack(spacing: 12) {
                        ForEach(HealthGoal.allCases, id: \.self) { goal in
                            HealthGoalCard(
                                goal: goal,
                                isSelected: onboardingData.mainGoal == goal
                            ) {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    onboardingData.mainGoal = goal
                                    
                                    // 根据目标显示相关输入字段
                                    showTargetWeightInput = [.weightLoss, .weightGain].contains(goal)
                                    showGoalTimelineInput = goal != .improveHealth && goal != .manageCondition
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                // 目标体重输入（条件显示）
                if showTargetWeightInput {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("目标体重")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        HStack(spacing: 12) {
                            TextField("请输入目标体重", text: $onboardingData.targetWeight)
                                .keyboardType(.decimalPad)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.system(size: 16))
                            
                            Text("kg")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                                .frame(width: 30)
                        }
                        
                        Text("建议目标体重范围：\(calculateRecommendedWeightRange())")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 20)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
                
                // 目标时间线输入（条件显示）
                if showGoalTimelineInput {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("期望达成时间")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        HStack(spacing: 12) {
                            TextField("请输入时间", text: $onboardingData.goalTimeline)
                                .keyboardType(.numberPad)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .font(.system(size: 16))
                            
                            Text("周")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.secondary)
                                .frame(width: 30)
                        }
                        
                        Text("建议：健康的体重变化速度为每周0.5-1kg")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 20)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
                
                // 健康状况选择
                VStack(alignment: .leading, spacing: 16) {
                    Text("健康状况")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                    
                    Text("选择你目前的健康状况（可多选）")
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 20)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(HealthCondition.allCases, id: \.self) { condition in
                            HealthConditionTag(
                                condition: condition,
                                isSelected: onboardingData.healthConditions.contains(condition)
                            ) {
                                toggleHealthCondition(condition)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer(minLength: 50)
            }
        }
        .onAppear {
            // 初始化时根据当前目标设置显示状态
            showTargetWeightInput = [.weightLoss, .weightGain].contains(onboardingData.mainGoal)
            showGoalTimelineInput = onboardingData.mainGoal != .improveHealth && onboardingData.mainGoal != .manageCondition
        }
    }
    
    private func toggleHealthCondition(_ condition: HealthCondition) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if condition == .none {
                // 如果选择"无"，清除其他所有选择
                onboardingData.healthConditions = [.none]
            } else {
                // 如果选择其他选项，先移除"无"
                onboardingData.healthConditions.removeAll { $0 == .none }
                
                if onboardingData.healthConditions.contains(condition) {
                    onboardingData.healthConditions.removeAll { $0 == condition }
                } else {
                    onboardingData.healthConditions.append(condition)
                }
                
                // 如果没有选择任何选项，默认选择"无"
                if onboardingData.healthConditions.isEmpty {
                    onboardingData.healthConditions = [.none]
                }
            }
        }
    }
    
    private func calculateRecommendedWeightRange() -> String {
        guard onboardingData.height > 0 else {
            return "请先输入身高"
        }
        
        let heightInM = Double(onboardingData.height) / 100
        let minWeight = 18.5 * heightInM * heightInM
        let maxWeight = 24.9 * heightInM * heightInM
        
        return String(format: "%.1f-%.1f kg", minWeight, maxWeight)
    }
}

// MARK: - Health Goal Card

struct HealthGoalCard: View {
    let goal: HealthGoal
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(goal.localizedName)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(isSelected ? .white : .primary)
                    
                    Text(goal.description)
                        .font(.system(size: 13))
                        .foregroundColor(isSelected ? .white.opacity(0.9) : .secondary)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                }
                
                Spacer()
                
                // 选中状态指示器
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.white : Color(.systemGray4))
                        .frame(width: 20, height: 20)
                    
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.blue)
                    }
                }
            }
            .padding(16)
            .background(
                isSelected ?
                LinearGradient(
                    gradient: Gradient(colors: [.blue, .purple]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ) :
                LinearGradient(
                    gradient: Gradient(colors: [Color(.secondarySystemBackground)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.clear : Color(.separator), lineWidth: 1)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Health Condition Tag

struct HealthConditionTag: View {
    let condition: HealthCondition
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(condition.localizedName)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(
                    isSelected ?
                    LinearGradient(
                        gradient: Gradient(colors: [.blue, .purple]),
                        startPoint: .leading,
                        endPoint: .trailing
                    ) :
                    LinearGradient(
                        gradient: Gradient(colors: [Color(.secondarySystemBackground)]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .cornerRadius(20)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(isSelected ? Color.clear : Color(.separator), lineWidth: 1)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    HealthGoalsStepView(onboardingData: OnboardingData())
        .padding()
}
