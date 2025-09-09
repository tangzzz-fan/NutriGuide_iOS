//
//  PreferencesEditView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import SwiftUI

struct PreferencesEditView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = PreferencesEditViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section("口味偏好") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 10) {
                        ForEach(viewModel.tasteOptions, id: \.self) { taste in
                            TastePreferenceButton(
                                taste: taste,
                                isSelected: viewModel.selectedTastes.contains(taste),
                                action: { viewModel.toggleTaste(taste) }
                            )
                        }
                    }
                }
                
                Section("饮食限制") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 10) {
                        ForEach(viewModel.dietaryOptions, id: \.self) { diet in
                            DietaryRestrictionButton(
                                diet: diet,
                                isSelected: viewModel.selectedDiets.contains(diet),
                                action: { viewModel.toggleDiet(diet) }
                            )
                        }
                    }
                }
                
                Section("烹饪偏好") {
                    HStack {
                        Text("烹饪技能")
                        Spacer()
                        Picker("技能水平", selection: $viewModel.cookingSkill) {
                            Text("初学者").tag("beginner")
                            Text("中级").tag("intermediate")
                            Text("高级").tag("advanced")
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                    
                    HStack {
                        Text("烹饪时间")
                        Spacer()
                        Stepper("\(viewModel.cookingTime) 分钟", value: $viewModel.cookingTime, in: 5...120, step: 5)
                    }
                    
                    HStack {
                        Text("预算水平")
                        Spacer()
                        Picker("预算", selection: $viewModel.budgetLevel) {
                            Text("经济").tag("low")
                            Text("中等").tag("medium")
                            Text("高端").tag("high")
                        }
                        .pickerStyle(MenuPickerStyle())
                    }
                }
                
                Section("用餐时间") {
                    HStack {
                        Text("早餐时间")
                        Spacer()
                        DatePicker("", selection: $viewModel.breakfastTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    
                    HStack {
                        Text("午餐时间")
                        Spacer()
                        DatePicker("", selection: $viewModel.lunchTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    
                    HStack {
                        Text("晚餐时间")
                        Spacer()
                        DatePicker("", selection: $viewModel.dinnerTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                }
            }
            .navigationTitle("编辑饮食偏好")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        viewModel.savePreferences()
                        dismiss()
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        }
        .onAppear {
            viewModel.loadCurrentPreferences()
        }
    }
}

#Preview {
    PreferencesEditView()
}