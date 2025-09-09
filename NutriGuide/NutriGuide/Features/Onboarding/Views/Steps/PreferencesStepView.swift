//
//  PreferencesStepView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/9.
//

import SwiftUI

struct PreferencesStepView: View {
    @ObservedObject var onboardingData: OnboardingData
    @State private var showingAddIngredient = false
    @State private var newIngredient = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // 标题区域
                VStack(spacing: 16) {
                    Text("饮食偏好")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text("设置你的饮食偏好，我们将为你推荐更合适的食谱和营养方案")
                        .font(.system(size: 16))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .padding(.horizontal, 20)
                }
                .padding(.top, 20)
                
                // 口味偏好
                PreferenceSection(
                    title: "口味偏好",
                    subtitle: "选择你喜欢的口味（可多选）"
                ) {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 8) {
                        ForEach(TastePreference.allCases, id: \.self) { taste in
                            PreferenceTag(
                                title: taste.localizedName,
                                isSelected: onboardingData.tastePreferences.contains(taste)
                            ) {
                                toggleTastePreference(taste)
                            }
                        }
                    }
                }
                
                // 地方菜系
                PreferenceSection(
                    title: "地方菜系",
                    subtitle: "选择你偏爱的菜系（可多选）"
                ) {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 8) {
                        ForEach(RegionalCuisine.allCases, id: \.self) { cuisine in
                            PreferenceTag(
                                title: cuisine.localizedName,
                                isSelected: onboardingData.regionalHabits.contains(cuisine)
                            ) {
                                toggleRegionalCuisine(cuisine)
                            }
                        }
                    }
                }
                
                // 饮食限制
                PreferenceSection(
                    title: "饮食限制",
                    subtitle: "选择你的饮食限制或特殊要求（可多选）"
                ) {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 8) {
                        ForEach(DietaryRestriction.allCases, id: \.self) { restriction in
                            PreferenceTag(
                                title: restriction.localizedName,
                                isSelected: onboardingData.dietaryRestrictions.contains(restriction)
                            ) {
                                toggleDietaryRestriction(restriction)
                            }
                        }
                    }
                }
                
                // 烹饪技能和时间
                VStack(spacing: 16) {
                    HStack {
                        // 烹饪技能
                        VStack(alignment: .leading, spacing: 8) {
                            Text("烹饪技能")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            Menu {
                                ForEach(CookingSkill.allCases, id: \.self) { skill in
                                    Button(skill.localizedName) {
                                        onboardingData.cookingSkill = skill
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(onboardingData.cookingSkill.localizedName)
                                        .font(.system(size: 14))
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(8)
                            }
                        }
                        
                        Spacer()
                        
                        // 预算水平
                        VStack(alignment: .leading, spacing: 8) {
                            Text("预算水平")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.primary)
                            
                            Menu {
                                ForEach(BudgetLevel.allCases, id: \.self) { budget in
                                    Button(budget.localizedName) {
                                        onboardingData.budgetPerMeal = budget
                                    }
                                }
                            } label: {
                                HStack {
                                    Text(onboardingData.budgetPerMeal.localizedName)
                                        .font(.system(size: 14))
                                        .foregroundColor(.primary)
                                    
                                    Spacer()
                                    
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 12))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color(.secondarySystemBackground))
                                .cornerRadius(8)
                            }
                        }
                    }
                    
                    // 烹饪时间偏好
                    VStack(alignment: .leading, spacing: 8) {
                        Text("单次烹饪时间偏好")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        HStack {
                            Slider(
                                value: Binding(
                                    get: { Double(onboardingData.cookingTimePreference) },
                                    set: { onboardingData.cookingTimePreference = Int($0) }
                                ),
                                in: 10...120,
                                step: 10
                            )
                            .accentColor(.blue)
                            
                            Text("\(onboardingData.cookingTimePreference)分钟")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.primary)
                                .frame(width: 60)
                        }
                    }
                }
                .padding(.horizontal, 20)
                
                // 食材偏好
                VStack(alignment: .leading, spacing: 16) {
                    Text("食材偏好")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.primary)
                        .padding(.horizontal, 20)
                    
                    // 不喜欢的食材
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("不喜欢的食材")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            Button("添加") {
                                showingAddIngredient = true
                            }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.blue)
                        }
                        .padding(.horizontal, 20)
                        
                        if !onboardingData.dislikedIngredients.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 8) {
                                    ForEach(onboardingData.dislikedIngredients, id: \.self) { ingredient in
                                        IngredientTag(
                                            title: ingredient,
                                            canRemove: true
                                        ) {
                                            removeDislikedIngredient(ingredient)
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                    
                    // 喜欢的食材
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("喜欢的食材")
                                .font(.system(size: 16, weight: .medium))
                                .foregroundColor(.primary)
                            
                            Spacer()
                            
                            Button("添加") {
                                showingAddIngredient = true
                            }
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.blue)
                        }
                        .padding(.horizontal, 20)
                        
                        if !onboardingData.favoriteIngredients.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                LazyHStack(spacing: 8) {
                                    ForEach(onboardingData.favoriteIngredients, id: \.self) { ingredient in
                                        IngredientTag(
                                            title: ingredient,
                                            canRemove: true,
                                            isPositive: true
                                        ) {
                                            removeFavoriteIngredient(ingredient)
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                    }
                }
                
                Spacer(minLength: 50)
            }
        }
        .sheet(isPresented: $showingAddIngredient) {
            AddIngredientSheet(
                onAddToFavorites: { ingredient in
                    if !onboardingData.favoriteIngredients.contains(ingredient) {
                        onboardingData.favoriteIngredients.append(ingredient)
                    }
                },
                onAddToDisliked: { ingredient in
                    if !onboardingData.dislikedIngredients.contains(ingredient) {
                        onboardingData.dislikedIngredients.append(ingredient)
                    }
                }
            )
        }
    }
    
    // MARK: - Helper Methods
    
    private func toggleTastePreference(_ taste: TastePreference) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if onboardingData.tastePreferences.contains(taste) {
                onboardingData.tastePreferences.removeAll { $0 == taste }
            } else {
                onboardingData.tastePreferences.append(taste)
            }
        }
    }
    
    private func toggleRegionalCuisine(_ cuisine: RegionalCuisine) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if onboardingData.regionalHabits.contains(cuisine) {
                onboardingData.regionalHabits.removeAll { $0 == cuisine }
            } else {
                onboardingData.regionalHabits.append(cuisine)
            }
        }
    }
    
    private func toggleDietaryRestriction(_ restriction: DietaryRestriction) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if onboardingData.dietaryRestrictions.contains(restriction) {
                onboardingData.dietaryRestrictions.removeAll { $0 == restriction }
            } else {
                onboardingData.dietaryRestrictions.append(restriction)
            }
        }
    }
    
    private func removeDislikedIngredient(_ ingredient: String) {
        withAnimation(.easeInOut(duration: 0.2)) {
            onboardingData.dislikedIngredients.removeAll { $0 == ingredient }
        }
    }
    
    private func removeFavoriteIngredient(_ ingredient: String) {
        withAnimation(.easeInOut(duration: 0.2)) {
            onboardingData.favoriteIngredients.removeAll { $0 == ingredient }
        }
    }
}

// MARK: - Preference Section

struct PreferenceSection<Content: View>: View {
    let title: String
    let subtitle: String
    let content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            
            content()
                .padding(.horizontal, 20)
        }
    }
}

// MARK: - Preference Tag

struct PreferenceTag: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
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
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(isSelected ? Color.clear : Color(.separator), lineWidth: 1)
                )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Ingredient Tag

struct IngredientTag: View {
    let title: String
    let canRemove: Bool
    let isPositive: Bool
    let action: () -> Void
    
    init(title: String, canRemove: Bool = false, isPositive: Bool = false, action: @escaping () -> Void = {}) {
        self.title = title
        self.canRemove = canRemove
        self.isPositive = isPositive
        self.action = action
    }
    
    var body: some View {
        HStack(spacing: 6) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isPositive ? .green : .red)
            
            if canRemove {
                Button(action: action) {
                    Image(systemName: "xmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundColor(isPositive ? .green : .red)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(isPositive ? Color.green.opacity(0.1) : Color.red.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isPositive ? Color.green.opacity(0.3) : Color.red.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Add Ingredient Sheet

struct AddIngredientSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var ingredientName = ""
    @State private var selectedCategory: IngredientCategory = .favorite
    
    let onAddToFavorites: (String) -> Void
    let onAddToDisliked: (String) -> Void
    
    enum IngredientCategory: String, CaseIterable {
        case favorite = "喜欢的"
        case disliked = "不喜欢的"
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // 分类选择
                Picker("选择类别", selection: $selectedCategory) {
                    ForEach(IngredientCategory.allCases, id: \.self) { category in
                        Text(category.rawValue).tag(category)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal, 20)
                
                // 输入框
                VStack(alignment: .leading, spacing: 8) {
                    Text("食材名称")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    TextField("请输入食材名称", text: $ingredientName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .font(.system(size: 16))
                }
                .padding(.horizontal, 20)
                
                Spacer()
            }
            .padding(.top, 20)
            .navigationTitle("添加食材")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                leading: Button("取消") { dismiss() },
                trailing: Button("添加") {
                    let trimmed = ingredientName.trimmingCharacters(in: .whitespacesAndNewlines)
                    if !trimmed.isEmpty {
                        switch selectedCategory {
                        case .favorite:
                            onAddToFavorites(trimmed)
                        case .disliked:
                            onAddToDisliked(trimmed)
                        }
                        dismiss()
                    }
                }
                .disabled(ingredientName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            )
        }
    }
}

#Preview {
    PreferencesStepView(onboardingData: OnboardingData())
        .padding()
}
