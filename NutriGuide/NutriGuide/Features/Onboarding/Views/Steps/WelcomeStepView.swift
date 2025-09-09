//
//  WelcomeStepView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct WelcomeStepView: View {
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // 应用图标和标题
            VStack(spacing: 24) {
                // 应用图标
                Image(systemName: "leaf.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            gradient: Gradient(colors: [.green, .blue]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .green.opacity(0.3), radius: 10)
                
                VStack(spacing: 16) {
                    Text("欢迎使用营养指南")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                    
                    Text("个性化营养建议，助你达成健康目标")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            // 功能特点
            VStack(spacing: 24) {
                FeatureRow(
                    icon: "person.crop.circle.badge.checkmark",
                    title: "个人化定制",
                    description: "根据你的身体状况和目标制定专属营养方案"
                )
                
                FeatureRow(
                    icon: "chart.line.uptrend.xyaxis",
                    title: "科学追踪",
                    description: "实时监测营养摄入，科学分析健康数据"
                )
                
                FeatureRow(
                    icon: "sparkles",
                    title: "智能推荐",
                    description: "AI驱动的食谱推荐，让健康饮食变得简单"
                )
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // 底部提示
            VStack(spacing: 12) {
                Text("只需几分钟完成设置")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.primary)
                
                Text("我们会根据你的信息提供最适合的营养建议")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .padding(.horizontal, 30)
            
            Spacer()
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Feature Row

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            // 图标
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundStyle(
                    LinearGradient(
                        gradient: Gradient(colors: [.blue, .purple]),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 40, height: 40)
            
            // 文本内容
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

#Preview {
    WelcomeStepView()
        .padding()
}
