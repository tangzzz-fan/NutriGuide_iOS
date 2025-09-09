//
//  ProfileEditView.swift
//  NutriGuide
//
//  Created by 小苹果 on 2025/9/2.
//

import SwiftUI

struct ProfileEditView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = ProfileEditViewModel()
    
    var body: some View {
        NavigationView {
            Form {
                Section("基本信息") {
                    HStack {
                        Text("性别")
                        Spacer()
                        Picker("性别", selection: $viewModel.gender) {
                            Text("男").tag("male")
                            Text("女").tag("female")
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .frame(width: 120)
                    }
                    
                    HStack {
                        Text("年龄")
                        Spacer()
                        Stepper("\(viewModel.age) 岁", value: $viewModel.age, in: 16...100)
                    }
                    
                    HStack {
                        Text("身高")
                        Spacer()
                        Stepper("\(viewModel.height) cm", value: $viewModel.height, in: 120...220)
                    }
                    
                    HStack {
                        Text("体重")
                        Spacer()
                        Stepper("\(viewModel.weight) kg", value: $viewModel.weight, in: 30...200)
                    }
                }
                
                Section("活动水平") {
                    Picker("活动水平", selection: $viewModel.activityLevel) {
                        Text("久坐").tag("sedentary")
                        Text("轻度活跃").tag("light")
                        Text("中等活跃").tag("moderate")
                        Text("高度活跃").tag("active")
                        Text("极度活跃").tag("very_active")
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section("健康目标") {
                    Picker("主要目标", selection: $viewModel.mainGoal) {
                        Text("减重").tag("lose_weight")
                        Text("增重").tag("gain_weight")
                        Text("保持体重").tag("maintain")
                        Text("增肌").tag("build_muscle")
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section("睡眠时间") {
                    HStack {
                        Text("入睡时间")
                        Spacer()
                        DatePicker("", selection: $viewModel.bedtime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                    
                    HStack {
                        Text("起床时间")
                        Spacer()
                        DatePicker("", selection: $viewModel.wakeTime, displayedComponents: .hourAndMinute)
                            .labelsHidden()
                    }
                }
            }
            .navigationTitle("编辑基本信息")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("取消") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("保存") {
                        viewModel.saveProfile()
                        dismiss()
                    }
                    .disabled(viewModel.isLoading)
                }
            }
        }
        .onAppear {
            viewModel.loadCurrentProfile()
        }
    }
}

#Preview {
    ProfileEditView()
}