//
//  ActivityLevelStepView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct ActivityLevelStepView: View {
    @ObservedObject var onboardingData: OnboardingData
    
    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                // 标题区域
                VStack(spacing: 16) {
                    Text("活动水平")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("选择最符合你日常活动情况的选项，这将帮助我们计算你的每日热量需求")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .padding(.horizontal, 20)
                }
                .padding(.top, 20)
                
                // 活动水平选项
                LazyVStack(spacing: 16) {
                    ForEach(ActivityLevel.allCases, id: \.self) { level in
                        ActivityLevelCard(
                            level: level,
                            isSelected: onboardingData.activityLevel == level
                        ) {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                onboardingData.activityLevel = level
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                Spacer(minLength: 50)
            }
        }
    }
}

// MARK: - Activity Level Card

struct ActivityLevelCard: View {
    let level: ActivityLevel
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(level.localizedName)
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(isSelected ? .white : .primary)
                        
                        Text("倍数: \(String(format: "%.1f", level.multiplier))x")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(isSelected ? .white.opacity(0.9) : .secondary)
                    }
                    
                    Spacer()
                    
                    // 选中状态指示器
                    ZStack {
                        Circle()
                            .fill(isSelected ? Color.white : Color(.systemGray4))
                            .frame(width: 24, height: 24)
                        
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.blue)
                        }
                    }
                }
                
                Text(level.description)
                    .font(.system(size: 15))
                    .foregroundColor(isSelected ? .white.opacity(0.9) : .secondary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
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
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.clear : Color(.separator), lineWidth: 1)
            )
            .scaleEffect(isSelected ? 1.02 : 1.0)
            .shadow(color: isSelected ? .blue.opacity(0.3) : .clear, radius: 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    ActivityLevelStepView(onboardingData: OnboardingData())
        .padding()
}
