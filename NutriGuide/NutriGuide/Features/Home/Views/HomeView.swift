//
//  HomeView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var showingFoodLog = false
    @State private var showingAnalysis = false
    @State private var showingShoppingList = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 20) {
                    // 问候语和日期
                    headerSection
                    
                    // 营养进度卡片
                    NutritionProgressCard()
                    
                    // 今日推荐卡片
                    TodayRecommendationsCard()
                    
                    // 快速操作卡片
                    QuickActionsCard(
                        onFoodLogTap: { showingFoodLog = true },
                        onAnalysisTap: { showingAnalysis = true },
                        onShoppingListTap: { showingShoppingList = true }
                    )
                    
                    // 健康小贴士
                    healthTipsSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .navigationTitle("")
            .navigationBarHidden(true)
            .refreshable {
                await viewModel.refreshData()
            }
        }
        .sheet(isPresented: $showingFoodLog) {
            FoodLogView()
        }
        .sheet(isPresented: $showingAnalysis) {
            NutritionAnalysisView()
        }
        .sheet(isPresented: $showingShoppingList) {
            ShoppingView()
        }
        .onAppear {
            viewModel.loadData()
        }
    }
    
    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.greetingText)
                    .font(.appTitle2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(viewModel.currentDateText)
                    .font(.appBody)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // 通知按钮
            Button(action: {
                // 通知功能
            }) {
                Image(systemName: "bell")
                    .font(.system(size: 20))
                    .foregroundColor(.primary)
                    .frame(width: 44, height: 44)
                    .background(Color(.systemGray6))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 4)
    }
    
    private var healthTipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("健康小贴士")
                .font(.appHeadline)
                .fontWeight(.semibold)
                .padding(.horizontal, 4)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.healthTips, id: \.id) { tip in
                        HealthTipCard(tip: tip)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }
}

// MARK: - Health Tip Card
struct HealthTipCard: View {
    let tip: HealthTip
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: tip.icon)
                .font(.system(size: 24))
                .foregroundColor(tip.color)
            
            Text(tip.title)
                .font(.appBody)
                .fontWeight(.medium)
                .multilineTextAlignment(.leading)
            
            Text(tip.description)
                .font(.appCaption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.leading)
        }
        .padding(16)
        .frame(width: 200, alignment: .leading)
        .background(Color(.systemBackground))
        .cornerRadius(Constants.UI.cornerRadius)
        .cardShadow()
    }
}

// MARK: - Placeholder Views
struct FoodLogView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("饮食记录")
                    .font(.appTitle2)
                    .fontWeight(.bold)
                Text("功能开发中...")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("饮食记录")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct NutritionAnalysisView: View {
    var body: some View {
        NavigationView {
            VStack {
                Text("营养分析")
                    .font(.appTitle2)
                    .fontWeight(.bold)
                Text("功能开发中...")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("营养分析")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    HomeView()
}
