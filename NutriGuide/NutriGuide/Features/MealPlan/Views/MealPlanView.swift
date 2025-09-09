//
//  MealPlanView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI
import Foundation

struct MealPlanView: View {
    @StateObject private var viewModel = MealPlanViewModel()
    @State private var selectedDate = Date()
    @State private var showingMealDetail = false
    @State private var selectedMeal: MealPlan?
    @State private var showingAddMeal = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 日期选择器
                datePickerSection
                
                // 膳食计划列表
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(viewModel.mealPlans, id: \.id) { mealPlan in
                            MealPlanCard(
                                mealPlan: mealPlan,
                                onTap: {
                                    selectedMeal = mealPlan
                                    showingMealDetail = true
                                }
                            )
                        }
                        
                        if viewModel.mealPlans.isEmpty {
                            emptyStateView
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                }
            }
            .navigationTitle("膳食计划")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddMeal = true
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .medium))
                    }
                }
            }
            .refreshable {
                await viewModel.refreshMealPlans(for: selectedDate)
            }
        }
        .sheet(isPresented: $showingMealDetail) {
            if let meal = selectedMeal {
                MealDetailView(mealPlan: meal)
            }
        }
        .sheet(isPresented: $showingAddMeal) {
            AddMealView(selectedDate: selectedDate) { newMeal in
                viewModel.addMealPlan(newMeal)
            }
        }
        .onAppear {
            Task {
                await viewModel.refreshMealPlans(for: selectedDate)
            }
        }
        .onChange(of: selectedDate) { _, newDate in
            Task {
                await viewModel.refreshMealPlans(for: newDate)
            }
        }
    }
    
    private var datePickerSection: some View {
        VStack(spacing: 12) {
            // 周视图日期选择器
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.weekDates, id: \.self) { date in
                        DateButton(
                            date: date,
                            isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                            onTap: {
                                selectedDate = date
                            }
                        )
                    }
                }
                .padding(.horizontal, 16)
            }
            
            Divider()
        }
        .background(Color(.systemBackground))
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("暂无膳食计划")
                .font(.appTitle3)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Text("点击右上角的 + 按钮添加今日的膳食计划")
                .font(.appBody)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Button("添加膳食计划") {
                showingAddMeal = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.primaryGreen)
        }
        .padding(.top, 60)
    }
}

// MARK: - Date Button
struct DateButton: View {
    let date: Date
    let isSelected: Bool
    let onTap: () -> Void
    
    private var dayFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateFormat = "d"
        return formatter
    }
    
    private var weekdayFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "zh_CN")
        formatter.dateFormat = "E"
        return formatter
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(weekdayFormatter.string(from: date))
                    .font(.appCaption)
                    .foregroundColor(isSelected ? .white : .secondary)
                
                Text(dayFormatter.string(from: date))
                    .font(.appBody)
                    .fontWeight(.medium)
                    .foregroundColor(isSelected ? .white : .primary)
            }
            .frame(width: 50, height: 60)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.primaryGreen : Color.clear)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Meal Plan Card
struct MealPlanCard: View {
    let mealPlan: MealPlan
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 12) {
                // 餐次和时间
                HStack {
                    HStack(spacing: 8) {
                        Image(systemName: mealPlan.mealType.icon)
                            .font(.system(size: 16))
                            .foregroundColor(mealPlan.mealType.color)
                        
                        Text(mealPlan.mealType.displayName)
                            .font(.appHeadline)
                            .fontWeight(.semibold)
                    }
                    
                    Spacer()
                    
                    Text(mealPlan.timeString)
                        .font(.appCaption)
                        .foregroundColor(.secondary)
                }
                
                // 食物列表
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(mealPlan.foods.prefix(3), id: \.id) { food in
                        HStack {
                            Text(food.name)
                                .font(.appBody)
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            Text("\(food.calories, specifier: "%.0f") 卡")
                                .font(.appCaption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if mealPlan.foods.count > 3 {
                        Text("还有 \(mealPlan.foods.count - 3) 项...")
                            .font(.appCaption)
                            .foregroundColor(.secondary)
                    }
                }
                
                // 营养信息
                HStack {
                    NutritionBadge(title: "卡路里", value: "\(mealPlan.totalCalories)", color: .caloriesColor)
                    NutritionBadge(title: "蛋白质", value: "\(mealPlan.totalProtein)g", color: .proteinColor)
                    NutritionBadge(title: "碳水", value: "\(mealPlan.totalCarbs)g", color: .carbsColor)
                    
                    Spacer()
                }
            }
            .padding(16)
            .background(Color(.systemBackground))
            .cornerRadius(Constants.UI.cornerRadius)
            .cardShadow()
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Nutrition Badge
struct NutritionBadge: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.appCaption)
                .fontWeight(.medium)
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Placeholder Views
struct MealDetailView: View {
    let mealPlan: MealPlan
    
    var body: some View {
        NavigationView {
            VStack {
                Text("膳食详情")
                    .font(.appTitle2)
                    .fontWeight(.bold)
                Text("\(mealPlan.mealType.displayName) - \(mealPlan.timeString)")
                    .foregroundColor(.secondary)
                Text("功能开发中...")
                    .foregroundColor(.secondary)
                    .padding(.top)
            }
            .navigationTitle("膳食详情")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct AddMealView: View {
    let selectedDate: Date
    let onSave: (MealPlan) -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack {
                Text("添加膳食计划")
                    .font(.appTitle2)
                    .fontWeight(.bold)
                Text("功能开发中...")
                    .foregroundColor(.secondary)
            }
            .navigationTitle("添加膳食")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        // 创建示例膳食计划
                        let sampleMeal = MealPlan.sampleMeal(for: selectedDate)
                        onSave(sampleMeal)
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    MealPlanView()
}
