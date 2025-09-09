//
//  SplashView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct SplashView: View {
    @State private var isAnimating = false
    @State private var logoScale: CGFloat = 0.8
    @State private var logoOpacity: Double = 0.5
    
    var body: some View {
        ZStack {
            // 背景渐变
            LinearGradient(
                gradient: Gradient(colors: [.primaryGreen, .accentOrange]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                // Logo区域
                VStack(spacing: 16) {
                    // App图标
                    Image(systemName: "leaf.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.white)
                        .scaleEffect(logoScale)
                        .opacity(logoOpacity)
                        .animation(
                            .easeInOut(duration: 1.5)
                            .repeatForever(autoreverses: true),
                            value: isAnimating
                        )
                    
                    // App名称
                    Text("NutriGuide")
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .opacity(logoOpacity)
                        .animation(
                            .easeInOut(duration: 1.5).delay(0.3),
                            value: isAnimating
                        )
                    
                    // 副标题
                    Text("智能营养指导")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.9))
                        .opacity(logoOpacity)
                        .animation(
                            .easeInOut(duration: 1.5).delay(0.6),
                            value: isAnimating
                        )
                }
                
                Spacer()
                
                // 加载指示器
                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.2)
                    
                    Text("正在加载...")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                }
                .opacity(logoOpacity)
                .animation(
                    .easeInOut(duration: 1.0).delay(1.0),
                    value: isAnimating
                )
                
                Spacer()
                
                // 底部版权信息
                Text("© 2024 NutriGuide Team")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
                    .opacity(logoOpacity)
                    .animation(
                        .easeInOut(duration: 1.0).delay(1.2),
                        value: isAnimating
                    )
            }
            .padding(.vertical, 60)
        }
        .onAppear {
            startAnimations()
        }
    }
    
    private func startAnimations() {
        withAnimation(.easeInOut(duration: 1.0)) {
            logoScale = 1.0
            logoOpacity = 1.0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            isAnimating = true
        }
    }
}

#Preview {
    SplashView()
}
