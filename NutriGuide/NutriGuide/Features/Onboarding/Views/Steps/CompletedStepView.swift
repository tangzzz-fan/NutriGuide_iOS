//
//  CompletedStepView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct CompletedStepView: View {
    @State private var showConfetti = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // 成功动画和图标
            VStack(spacing: 32) {
                ZStack {
                    // 背景圆圈动画
                    Circle()
                        .fill(
                            LinearGradient(
                                gradient: Gradient(colors: [.green.opacity(0.2), .blue.opacity(0.2)]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 120, height: 120)
                        .scaleEffect(showConfetti ? 1.2 : 1.0)
                        .opacity(showConfetti ? 0.3 : 0.6)
                        .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: showConfetti)
                    
                    // 成功图标
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                gradient: Gradient(colors: [.green, .blue]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .scaleEffect(showConfetti ? 1.1 : 1.0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.8), value: showConfetti)
                }
                
                VStack(spacing: 16) {
                    Text("设置完成！")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                    
                    Text("恭喜你完成了个人设置，我们将根据你的信息为你提供最适合的营养建议")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .padding(.horizontal, 30)
                }
            }
            
            Spacer()
            
            // 功能预览卡片
            VStack(spacing: 20) {
                Text("即将为你开启")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                
                VStack(spacing: 16) {
                    CompletedFeatureCard(
                        icon: "chart.pie.fill",
                        title: "个性化营养分析",
                        description: "基于你的数据生成专属营养报告",
                        color: .blue
                    )
                    
                    CompletedFeatureCard(
                        icon: "fork.knife",
                        title: "智能食谱推荐",
                        description: "根据你的偏好推荐合适的健康食谱",
                        color: .green
                    )
                    
                    CompletedFeatureCard(
                        icon: "calendar",
                        title: "每周膳食计划",
                        description: "科学制定你的一周营养膳食安排",
                        color: .orange
                    )
                }
            }
            .padding(.horizontal, 20)
            
            Spacer()
            
            // 开始使用提示
            VStack(spacing: 12) {
                Text("一切准备就绪")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text("点击下方按钮开始你的健康营养之旅")
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8).delay(0.3)) {
                showConfetti = true
            }
        }
    }
}

// MARK: - Completed Feature Card

struct CompletedFeatureCard: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 16) {
            // 图标
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
            }
            
            // 文本内容
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(description)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.leading)
                    .lineLimit(2)
            }
            
            Spacer()
            
            // 箭头指示器
            Image(systemName: "arrow.right")
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.secondary)
        }
        .padding(20)
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .shadow(color: color.opacity(0.1), radius: 5, x: 0, y: 2)
    }
}

#Preview {
    CompletedStepView()
        .padding()
}
