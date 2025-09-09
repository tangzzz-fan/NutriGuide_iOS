//
//  HomeComponents.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import SwiftUI

// MARK: - Nutrition Progress Card

struct NutritionProgressCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日营养摄入")
                .font(.appHeadline)
                .fontWeight(.semibold)
            
            HStack(spacing: 20) {
                NutritionProgressItem(
                    title: "卡路里",
                    current: 1200,
                    target: 2000,
                    color: .caloriesColor
                )
                
                NutritionProgressItem(
                    title: "蛋白质",
                    current: 60,
                    target: 100,
                    color: .proteinColor
                )
                
                NutritionProgressItem(
                    title: "碳水",
                    current: 150,
                    target: 250,
                    color: .carbsColor
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(Constants.UI.cornerRadius)
        .cardShadow()
    }
}

struct NutritionProgressItem: View {
    let title: String
    let current: Double
    let target: Double
    let color: Color
    
    private var progress: Double {
        current / target
    }
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.appCaption)
                .foregroundColor(.secondary)
            
            ZStack {
                ProgressRing(
                    progress: progress,
                    color: color,
                    lineWidth: 6
                )
                .frame(width: 60, height: 60)
                
                Text("\(Int(current))")
                    .font(.appCaption)
                    .fontWeight(.medium)
            }
            
            Text("\(Int(target))g")
                .font(.appCaption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Today Recommendations Card

struct TodayRecommendationsCard: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("今日推荐")
                .font(.appHeadline)
                .fontWeight(.semibold)
            
            Text("基于您的健康目标和饮食偏好")
                .font(.appCaption)
                .foregroundColor(.secondary)
            
            // 推荐食谱列表（简化版）
            VStack(spacing: 8) {
                RecommendationItem(
                    title: "蒸蛋羹",
                    description: "高蛋白，易消化",
                    time: "15分钟"
                )
                
                RecommendationItem(
                    title: "番茄鸡蛋面",
                    description: "营养均衡，美味可口",
                    time: "20分钟"
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(Constants.UI.cornerRadius)
        .cardShadow()
    }
}

struct RecommendationItem: View {
    let title: String
    let description: String
    let time: String
    
    var body: some View {
        HStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.3))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: "fork.knife")
                        .foregroundColor(.gray)
                )
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.appBody)
                    .fontWeight(.medium)
                
                Text(description)
                    .font(.appCaption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(time)
                .font(.appCaption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Quick Actions Card

struct QuickActionsCard: View {
    let onFoodLogTap: () -> Void
    let onAnalysisTap: () -> Void
    let onShoppingListTap: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("快速操作")
                .font(.appHeadline)
                .fontWeight(.semibold)
            
            HStack(spacing: 16) {
                QuickActionButton(
                    icon: "plus.circle",
                    title: "记录饮食",
                    color: .accentOrange,
                    action: onFoodLogTap
                )
                
                QuickActionButton(
                    icon: "chart.bar",
                    title: "查看分析",
                    color: .blue,
                    action: onAnalysisTap
                )
                
                QuickActionButton(
                    icon: "cart",
                    title: "生成清单",
                    color: .green,
                    action: onShoppingListTap
                )
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(Constants.UI.cornerRadius)
        .cardShadow()
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                
                Text(title)
                    .font(.appCaption)
                    .foregroundColor(.primary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

#Preview {
    VStack(spacing: 20) {
        NutritionProgressCard()
        TodayRecommendationsCard()
        QuickActionsCard(
            onFoodLogTap: { print("Food Log") },
            onAnalysisTap: { print("Analysis") },
            onShoppingListTap: { print("Shopping") }
        )
    }
    .padding()
}